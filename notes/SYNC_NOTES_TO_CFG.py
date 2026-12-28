"""
LEETED(TM) R14 PRO v1.33.7.007[beta] — 4-Ordner Gamer Notes <-> CS2 F2 CFG Mirror
Single Source of Truth:
  notes/01_AKTIV/P-LEETED-GAMER-NOTES.md (+ notes/00_INBOX/*.md)
    -> Parses: #ch-note, @crosshair[1..5], #ts3, #dc, #strat-note
    -> Decodes CSGO-xxxxx-xxxxx-xxxxx-xxxxx-xxxxx (18-byte base-57) & CS... (46-char CS2 cs2-v1)
    -> Emits R14-compliant cfg/user/user_notes_mirror.cfg (<=300 chars/line, 100% //#info, 0 runtime binds)
    -> Syncs to Staging, Live CS2 cfg (if present), and LEETED_R12_PRO_CFG mirror (if present).
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

BASE57_ALPHA = "ABCDEFGHJKLMNOPQRSTUVWXYZabcdefhijkmnopqrstuvwxyz23456789"
CHEAT_FORBIDDEN = {
    "cl_crosshair_screen_height",
    "fov_cs_debug",
    "weapon_accuracy_nospread",
    "cl_crosshair_dynamic_spread_limit",
}

STAGING_ROOT = Path(__file__).resolve().parent.parent
NOTES_DIR = STAGING_ROOT / "notes"
PRIMARY_NOTE = NOTES_DIR / "01_AKTIV" / "P-LEETED-GAMER-NOTES.md"
INBOX_DIR = NOTES_DIR / "00_INBOX"

TARGETS = [
    STAGING_ROOT / "cfg" / "user" / "user_notes_mirror.cfg",
    Path(r"C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\cfg\user\user_notes_mirror.cfg"),
    Path(r"C:\DEVKiTZ\01_PROJECTS\LEETED_R12_PRO_CFG\user\user_notes_mirror.cfg"),
]


def _sbyte(v: int) -> int:
    return v - 256 if v > 127 else v


def _fmt_num(x: float) -> str:
    if abs(x - round(x)) < 1e-6:
        return str(int(round(x)))
    return f"{x:.2f}".rstrip("0").rstrip(".")


def decode_csgo_sharecode(code: str) -> dict | None:
    s = code.strip()
    if not s.startswith("CSGO-"):
        return None
    parts = s[5:].split("-")
    if len(parts) != 5 or any(len(p) != 5 for p in parts):
        return None
    payload = "".join(parts)
    if len(payload) != 25 or not all(ch in BASE57_ALPHA for ch in payload):
        return None
    num = 0
    try:
        for ch in reversed(payload):
            num = num * 57 + BASE57_ALPHA.index(ch)
        raw = num.to_bytes(18, "big", signed=False)
    except (ValueError, OverflowError):
        return None
    if raw[0] != (sum(raw[1:]) & 0xFF):
        return None
    gap = _sbyte(raw[3]) / 10.0
    outline = raw[4] / 2.0
    r, g, b, a = raw[5], raw[6], raw[7], raw[8]
    thickness = raw[13] / 10.0
    flags = raw[14]
    dot = (flags >> 4) & 1
    use_alpha = (flags >> 5) & 1
    t_style = (flags >> 6) & 1
    draw_outline = (flags >> 7) & 1
    style = (flags >> 1) & 0x7
    recoil = (raw[16] >> 4) & 1 if len(raw) > 16 else 0
    length = raw[15] / 10.0
    return {
        "format": "CSGO-legacy-18B",
        "style": style,
        "gap": gap,
        "length": length,
        "thickness": thickness,
        "dot": dot,
        "t": t_style,
        "recoil": recoil,
        "drawoutline": 1 if draw_outline or outline > 0 else 0,
        "r": r,
        "g": g,
        "b": b,
        "a": a if use_alpha else 255,
    }


def decode_cs2_sharecode(code: str) -> dict | None:
    s = code.strip()
    if not s.startswith("CS") or len(s) != 46:
        return None
    payload = s[2:]
    if not all(ch in BASE57_ALPHA for ch in payload):
        return None
    num = 0
    try:
        for ch in reversed(payload):
            num = num * 57 + BASE57_ALPHA.index(ch)
        raw = num.to_bytes(32, "big", signed=False)
    except (ValueError, OverflowError):
        return None
    if raw[1] != 1 or raw[0] != (sum(raw[1:]) & 0xFF):
        return None
    p = int.from_bytes(raw[18:22], "little")
    style = min(9, raw[4] & 31)
    recoil = int(bool(raw[4] & 32))
    dot = int(bool(raw[4] & 64))
    t_style = int(bool(raw[4] & 128))
    r, g, b, a = raw[5], raw[6], raw[7], raw[8]
    out_r, out_g, out_b, out_a = raw[9], raw[10], raw[11], raw[12]
    thickness = min(32, raw[13] & 63)
    draw_outline = min(2, (raw[13] >> 6) & 0x03)
    gap = max(-3840, min(3840, int.from_bytes(raw[14:16], "little", signed=True)))
    length = raw[16]
    return {
        "format": "cs2-v1-46C",
        "style": style,
        "gap": gap,
        "length": length,
        "thickness": thickness,
        "dot": dot,
        "t": t_style,
        "recoil": recoil,
        "drawoutline": draw_outline,
        "r": r,
        "g": g,
        "b": b,
        "a": a,
        "out_r": out_r,
        "out_g": out_g,
        "out_b": out_b,
        "out_a": out_a,
        "splitdist": p & 127,
    }


def sanitize_convars(raw_cmd: str) -> str:
    parts = [p.strip() for p in raw_cmd.split(";") if p.strip()]
    clean = []
    for p in parts:
        tok = p.split()[0].lower() if p.split() else ""
        if tok in CHEAT_FORBIDDEN:
            continue
        if re.match(r"^(bind|unbind|unbindall|alias)\b", tok):
            continue
        clean.append(p)
    if clean and clean[0] != "crosshair 1":
        clean.insert(0, "crosshair 1")
    return ";".join(clean) if clean else "crosshair 1;cl_crosshairstyle 4"


def decoded_to_convars(d: dict) -> str:
    cmds = [
        "crosshair 1",
        f"cl_crosshairstyle {d['style']}",
        f"cl_crosshair_recoil {d['recoil']}",
        f"cl_crosshairdot {d['dot']}",
        f"cl_crosshair_t {d['t']}",
        f"cl_crosshair_gap {_fmt_num(d['gap'])}",
        f"cl_crosshair_length {_fmt_num(d['length'])}",
        f"cl_crosshair_thickness {_fmt_num(d['thickness'])}",
        f"cl_crosshair_drawoutline {d['drawoutline']}",
        f"cl_crosshaircolor_r {d['r']}",
        f"cl_crosshaircolor_g {d['g']}",
        f"cl_crosshaircolor_b {d['b']}",
        f"cl_crosshaircolor_a {d['a']}",
    ]
    if "out_a" in d:
        cmds.extend([
            f"cl_crosshairoutline_r {d['out_r']}",
            f"cl_crosshairoutline_g {d['out_g']}",
            f"cl_crosshairoutline_b {d['out_b']}",
            f"cl_crosshairoutline_a {d['out_a']}",
        ])
    return ";".join(cmds)


def _ascii_safe(text: str) -> str:
    rep = {
        "ä": "ae", "ö": "oe", "ü": "ue", "ß": "ss",
        "Ä": "Ae", "Ö": "Oe", "Ü": "Ue", "·": "|",
        "—": "-", "–": "-", "→": "->", "↔": "<->",
    }
    out = text
    for k, v in rep.items():
        out = out.replace(k, v)
    out = out.replace('"', "'")
    return "".join(ch if 32 <= ord(ch) <= 126 else " " for ch in out).strip()


def parse_notes() -> dict:
    texts = []
    if PRIMARY_NOTE.exists():
        texts.append(PRIMARY_NOTE.read_text(encoding="utf-8"))
    if INBOX_DIR.exists():
        for md in sorted(INBOX_DIR.glob("*.md")):
            if md.name.upper() == "INBOX_TEMPLATE.MD":
                continue
            texts.append(md.read_text(encoding="utf-8"))

    crosshairs: dict[int, dict] = {}
    ts3_list: list[str] = []
    dc_list: list[str] = []
    strat_notes: list[str] = []
    warnings: list[str] = []

    auto_slot = 1
    for line in "\n".join(texts).splitlines():
        s = line.strip()
        if not s:
            continue
        if s.lower().startswith("#ch-note") or re.match(r"^@crosshair[1-5]\b", s, re.I):
            m_at = re.match(r"^@crosshair([1-5])\s+(.+)$", s, re.I)
            if m_at:
                slot = int(m_at.group(1))
                rest = m_at.group(2).strip()
                if "|" in rest:
                    label, payload = [x.strip() for x in rest.split("|", 1)]
                else:
                    label, payload = f"Notiz CH {slot}", rest
            else:
                body = s[len("#ch-note"):].strip()
                segs = [x.strip() for x in body.split("|")]
                if len(segs) >= 3 and segs[0].isdigit() and 1 <= int(segs[0]) <= 5:
                    slot = int(segs[0])
                    label, payload = segs[1], "|".join(segs[2:]).strip()
                elif len(segs) >= 2:
                    while auto_slot in crosshairs and auto_slot <= 5:
                        auto_slot += 1
                    slot = min(auto_slot, 5)
                    label, payload = segs[0], "|".join(segs[1:]).strip()
                    auto_slot += 1
                else:
                    continue

            dec = decode_csgo_sharecode(payload) or decode_cs2_sharecode(payload)
            if dec:
                convars = decoded_to_convars(dec)
                fmt = dec["format"]
            elif "cl_crosshair" in payload:
                convars = sanitize_convars(payload)
                fmt = "ConVars"
            else:
                warnings.append(f"Slot {slot} ({label}): Sharecode-Checksum/Format ungueltig -> Fallback")
                convars = "crosshair 1;cl_crosshairstyle 4;cl_crosshairdot 0;cl_crosshair_gap 1"
                fmt = "Fallback"

            crosshairs[slot] = {
                "slot": slot,
                "label": _ascii_safe(label)[:56],
                "raw": payload,
                "format": fmt,
                "convars": convars,
            }
        elif s.lower().startswith("#ts3 "):
            ts3_list.append(_ascii_safe(s[5:])[:90])
        elif s.lower().startswith("#dc "):
            dc_list.append(_ascii_safe(s[4:])[:90])
        elif s.lower().startswith("#strat-note "):
            strat_notes.append(_ascii_safe(s[12:])[:92])

    return {
        "crosshairs": crosshairs,
        "ts3": ts3_list or ["ts3.leeted-clan.gg:9987 | LEETED Scrim TS3"],
        "dc": dc_list or ["discord.gg/leeted-cs2 | 777#1337"],
        "strats": strat_notes,
        "warnings": warnings,
    }


def _split_cfg_chunks(convars: str, max_body: int = 190) -> list[str]:
    stmts = [x.strip() for x in convars.split(";") if x.strip()]
    chunks = []
    cur = ""
    for st in stmts:
        cand = f"{cur};{st}" if cur else st
        if len(cand) <= max_body:
            cur = cand
        else:
            if cur:
                chunks.append(cur)
            cur = st
    if cur:
        chunks.append(cur)
    return chunks or ["crosshair 1"]


def build_cfg_text(parsed: dict) -> str:
    lines = [
        "// =============================================================================",
        "// LΞΞ7ΞÐ™ R14 PRO v1.33.7.007[beta] — USER NOTES & F2 CFG-MIRROR",
        "// GENERIERT AUS: notes/01_AKTIV/P-LEETED-GAMER-NOTES.md (NICHT MANUELL EDITIEREN)",
        "// F2 = Konsole mit Notizen/Crosshairs/TS3/Discord | ALT+F2 = Live-Reload",
        "// =============================================================================",
        "",
    ]

    def add(info: str, stmt: str):
        if len(stmt) > 300:
            raise ValueError(f"Line > 300 chars ({len(stmt)}): {stmt}")
        lines.append(f"//#info ({info})")
        lines.append(stmt)

    # Crosshair Slots 1..5
    ch_board_aliases = []
    for slot in range(1, 6):
        entry = parsed["crosshairs"].get(
            slot,
            {"label": f"Frei (Slot {slot})", "format": "Default", "convars": "crosshair 1;cl_crosshairstyle 4"},
        )
        chunks = _split_cfg_chunks(entry["convars"])
        part_names = []
        for idx, ch in enumerate(chunks, 1):
            pname = f"notes_ch{slot}_p{idx}"
            add(f"notes_ch{slot} Teil {idx} | {entry['label']}", f'alias "{pname}" "{ch}"')
            part_names.append(pname)
        msg = f"echo >>> [NOTES CH{slot}: {entry['label']} ({entry['format']})] <<<"
        msg_alias = f"notes_ch{slot}_msg"
        add(f"notes_ch{slot}_msg | Statusausgabe", f'alias "{msg_alias}" "{msg}"')
        call_chain = ";".join(part_names + [msg_alias])
        add(f"notes_ch{slot} | Aktiviert Notiz-Crosshair {slot}", f'alias "notes_ch{slot}" "{call_chain}"')
        b_alias = f"notes_b_ch{slot}"
        add(f"F2 Board CH{slot}", f'alias "{b_alias}" "echo   * notes_ch{slot} : {entry["label"]}"')
        ch_board_aliases.append(b_alias)

    lines.append("")
    # TS3 & Discord
    ts_line = parsed["ts3"][0]
    dc_line = parsed["dc"][0]
    add("notes_ts | Zeigt TS3 Server-Adresse", f'alias "notes_ts" "echo   * TS3 : {ts_line}"')
    add("notes_dc | Zeigt Discord Info", f'alias "notes_dc" "echo   * DC  : {dc_line}"')

    # Strat notes (up to 6 clean echo lines)
    strat_aliases = []
    for idx, st in enumerate(parsed["strats"][:6], 1):
        sa = f"notes_b_st{idx}"
        add(f"F2 Board Strat {idx}", f'alias "{sa}" "echo   * [{idx}] {st}"')
        strat_aliases.append(sa)

    add("notes_hdr | Trennlinie F2 Board", 'alias "notes_hdr" "echo ================================================================================"')
    add("notes_title | F2 Board Titel", 'alias "notes_title" "echo   LΞΞ7ΞÐ™ NOTES & F2 CFG-MIRROR (v1.33.7.007[beta] | ALT+F2 = RELOAD)"')
    add("notes_cmd_tip | Konsolen-Hinweise", 'alias "notes_cmd_tip" "echo   Befehle: notes_ch1..5 | notes_ts | notes_dc | notes_reload | F1=CS2 Default"')

    p1_items = ["notes_hdr", "notes_title", "notes_hdr"] + ch_board_aliases + ["notes_ts", "notes_dc", "notes_hdr"]
    add("notes_board_p1 | Crosshairs + Voice Teil 1", f'alias "notes_board_p1" "{";".join(p1_items)}"')
    p2_items = strat_aliases + ["notes_cmd_tip", "notes_hdr"]
    add("notes_board_p2 | Strat-Notizen Teil 2", f'alias "notes_board_p2" "{";".join(p2_items)}"')
    add("notes | Zeigt 4-Ordner Notes Board in Konsole", 'alias "notes" "log_flags General -donotecho;clear;notes_board_p1;notes_board_p2;showconsole"')
    add("notes_board | Alias fuer notes", 'alias "notes_board" "notes"')

    lines.append("")
    add("notes_reload | Laedt user_notes_mirror.cfg neu (ALT+F2)", 'alias "notes_reload" "log_flags InputService +donotecho;exec user/user_notes_mirror.cfg;echo >>> [ALT+F2: USER NOTES-MIRROR NEU GELADEN!] <<<"')
    add("r14_f2_notes | F2 Basis-Aktion: Notes Board + Konsole", 'alias "r14_f2_notes" "notes"')
    add("r14_f2_cur | Dynamischer Zeiger fuer F2 [Standard Notes, ALT=Reload]", 'alias "r14_f2_cur" "r14_f2_notes"')
    add("r14_f2_alt_on | +cmalt Hook: F2 schaltet auf Live Reload", 'alias "r14_f2_alt_on" "alias r14_f2_cur notes_reload"')
    add("r14_f2_alt_off | -cmalt Hook: F2 schaltet zurueck auf Notes Board", 'alias "r14_f2_alt_off" "alias r14_f2_cur r14_f2_notes"')
    add("Boot-Echo user_notes_mirror.cfg", 'echo >>> [USER/USER_NOTES_MIRROR.CFG GELADEN: F2 = NOTES-BOARD | ALT+F2 = RELOAD] <<<')
    return "\n".join(lines) + "\n"


def main():
    parsed = parse_notes()
    cfg_text = build_cfg_text(parsed)
    written = []
    for t in TARGETS:
        if t.parent.exists():
            t.write_bytes(cfg_text.encode("utf-8"))
            written.append(str(t))
    out = {
        "crosshair_slots": {k: {"label": v["label"], "format": v["format"]} for k, v in parsed["crosshairs"].items()},
        "ts3_count": len(parsed["ts3"]),
        "dc_count": len(parsed["dc"]),
        "strat_count": len(parsed["strats"]),
        "warnings": parsed["warnings"],
        "written": written,
    }
    print(json.dumps(out, indent=2, ensure_ascii=False))
    if parsed["warnings"]:
        sys.exit(2)


if __name__ == "__main__":
    main()
