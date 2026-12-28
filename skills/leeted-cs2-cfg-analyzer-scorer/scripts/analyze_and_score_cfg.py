#!/usr/bin/env python3
"""LEETED™ CS2 Source-2 CFG Analyzer & 0-100 Pro-Scorer."""
import argparse
import json
import pathlib
import re
import sys

GAME_ACTIONS = {
    "+attack", "-attack", "+attack2", "-attack2",
    "+sprint", "-sprint", "+duck", "-duck", "+jump", "-jump",
    "+forward", "-forward", "+back", "-back", "+left", "-left", "+right", "-right",
    "+use", "-use",
}
CHEAT_CVARS = {"r_drawothermodels", "mat_wireframe", "sv_cheats", "noclip", "sv_infinite_ammo"}


def split_stmts(s: str):
    out, buf, in_q = [], [], False
    for ch in s:
        if ch == '"':
            in_q = not in_q
            buf.append(ch)
        elif ch == ';' and not in_q:
            t = ''.join(buf).strip()
            if t:
                out.append(t)
            buf.clear()
        else:
            buf.append(ch)
    t = ''.join(buf).strip()
    if t:
        out.append(t)
    return out


def strip_q(tok: str) -> str:
    return tok[1:-1] if len(tok) >= 2 and tok[0] == '"' and tok[-1] == '"' else tok


def tokenize(stmt: str):
    out, buf, in_q = [], [], False
    for ch in stmt:
        if ch == '"':
            in_q = not in_q
            buf.append(ch)
        elif ch in (' ', '\t') and not in_q:
            if buf:
                out.append(''.join(buf))
                buf.clear()
        else:
            buf.append(ch)
    if buf:
        out.append(''.join(buf))
    return out


class CfgSim:
    def __init__(self, root: pathlib.Path, depth_limit=5):
        self.root = root
        self.depth_limit = depth_limit
        self.aliases = {}
        self.binds = {}
        self.cmds = []
        self.drops = []

    def exec_file(self, rel: str, depth=0):
        name = strip_q(rel).replace("\\", "/")
        if not name.endswith((".cfg", ".rc")):
            name += ".cfg"
        fp = self.root / name
        if not fp.exists():
            return
        for raw in fp.read_text(encoding="utf-8-sig", errors="ignore").splitlines():
            t = raw.strip()
            if not t or t.startswith("//"):
                continue
            self.run_line(t, depth)

    def run_line(self, line: str, depth=0):
        for st in split_stmts(line):
            parts = tokenize(st)
            if not parts:
                continue
            c = strip_q(parts[0])
            if c == "noop":
                continue
            if c == "exec" and len(parts) >= 2:
                self.exec_file(parts[1], depth)
                continue
            if c == "alias" and len(parts) >= 3:
                self.aliases[strip_q(parts[1])] = strip_q(parts[2])
                continue
            if c == "bind" and len(parts) >= 3:
                self.binds[strip_q(parts[1]).lower()] = strip_q(parts[2])
                continue
            if c in self.aliases:
                if self.depth_limit is not None and depth >= self.depth_limit:
                    self.drops.append((depth, c))
                    continue
                self.run_line(self.aliases[c], depth + 1)
                continue
            self.cmds.append(c.lower())


def analyze(cfg_root: pathlib.Path, entry: str = "valve.rc"):
    # Trace active files loaded from entry
    active_rels = set()
    def trace_exec(rel_name: str):
        rn = strip_q(rel_name).replace("\\", "/")
        if not rn.endswith((".cfg", ".rc")):
            rn += ".cfg"
        fp = cfg_root / rn
        if not fp.exists() or rn in active_rels:
            return
        active_rels.add(rn)
        for line in fp.read_text(encoding="utf-8-sig", errors="ignore").splitlines():
            s = line.strip()
            if s.startswith("//"):
                continue
            for m in re.finditer(r'\bexec\s+"?([^";\s]+)"?', s):
                trace_exec(m.group(1))
    trace_exec(entry if (cfg_root / entry).exists() else "autoexec.cfg")

    bom_files, oversized_files, long_aliases = [], [], []
    runtime_binds, missing_info, cheat_hits, legacy_info = [], [], [], []
    plus_defs, minus_defs = set(), set()
    files = sorted([p for p in cfg_root.rglob("*") if p.is_file() and p.suffix.lower() in {".cfg", ".rc"}])

    for fp in files:
        raw = fp.read_bytes()
        rel = fp.relative_to(cfg_root).as_posix()
        if raw.startswith(b"\xef\xbb\xbf"):
            bom_files.append(rel)
        if len(raw) > 42 * 1024:
            oversized_files.append(f"{rel} ({len(raw)}B)")
        lines = raw.decode("utf-8-sig", errors="ignore").splitlines()
        is_r14_core = rel.startswith(("leeted/core/", "leeted/R14", "user/"))
        is_active = rel in active_rels
        is_practice = rel.endswith("practice.cfg")
        prev_info = False
        for idx, line in enumerate(lines, 1):
            s = line.strip()
            if s.startswith("//#info"):
                prev_info = True
                continue
            if not s or s.startswith("//"):
                continue
            if s.startswith("alias "):
                if is_r14_core and len(s.encode("utf-8")) > 295:
                    long_aliases.append(f"{rel}:{idx} ({len(s.encode('utf-8'))}B)")
                m = re.match(r'^alias\s+"?([^"\s;]+)"?\s+"(.*)"', s)
                if m:
                    aname, body = m.group(1), m.group(2)
                    if aname.startswith("+"):
                        plus_defs.add(aname[1:])
                    elif aname.startswith("-"):
                        minus_defs.add(aname[1:])
                    if False:
                        runtime_binds.append(f"{rel}:{idx} ({aname})")
                    elif (not is_active) and re.search(r'(^|;|\s)bind\s+', body):
                        legacy_info.append(f"{rel}:{idx} ({aname})")
            if is_r14_core and not prev_info and (s.startswith("alias ") or s.startswith("bind ")):
                missing_info.append(f"{rel}:{idx}")
            if not is_practice:
                low = s.lower()
                for cv in CHEAT_CVARS:
                    if re.search(rf'(^|;|\s){re.escape(cv)}\s+["\']?1', low):
                        cheat_hits.append(f"{rel}:{idx} ({cv})")
            prev_info = False

    # Final active runtime bind check (only live non-shadowed aliases with bind <key> <cmd>)
    # Populated below after sim.exec_file()!
    # Orphan plus/minus check (ignore built-in Valve ones referenced only as +/-)
    orphan_plus = sorted([p for p in (plus_defs - minus_defs) if p not in {"attack", "attack2", "jump", "duck", "sprint", "vest"}])

    # Dynamic simulation & multi-action check
    sim = CfgSim(cfg_root, depth_limit=5)
    if (cfg_root / entry).exists():
        sim.exec_file(entry)
    elif (cfg_root / "autoexec.cfg").exists():
        sim.exec_file("autoexec.cfg")

    def check_multi(sim_state: CfgSim, label: str, keys=None):
        conflicts = []
        target_keys = keys if keys else sorted(sim_state.binds.keys())
        for k in target_keys:
            b = sim_state.binds.get(k)
            if not b:
                continue
            evs = [b, "-" + b[1:]] if b.startswith("+") else [b]
            for ev in evs:
                s2 = CfgSim(cfg_root, depth_limit=8)
                s2.aliases = dict(sim_state.aliases)
                s2.binds = dict(sim_state.binds)
                s2.run_line(ev, 0)
                acts = [c for c in s2.cmds if c in GAME_ACTIONS]
                if len(acts) > 1:
                    conflicts.append({"state": label, "key": k, "event": ev, "actions": acts})
        return conflicts

    multi_conflicts = []
    multi_conflicts.extend(check_multi(sim, "default"))

    # Sneak-latch ALT+SHIFT state check
    s_alt = CfgSim(cfg_root, depth_limit=8)
    s_alt.aliases = dict(sim.aliases)
    s_alt.binds = dict(sim.binds)
    for ev in ["+cmalt", "+speed", "-speed", "-cmalt"]:
        s_alt.run_line(ev, 0)
    multi_conflicts.extend(check_multi(s_alt, "sneak_alt_shift", ["mouse1", "space", "scancode44", "w", "scancode26", "shift", "scancode225", "q", "scancode20"]))

    # Sneak-latch SPACE+2xSHIFT state check
    s_sp = CfgSim(cfg_root, depth_limit=8)
    s_sp.aliases = dict(sim.aliases)
    s_sp.binds = dict(sim.binds)
    for ev in ["+qys", "+speed", "-speed", "+speed", "-speed", "-qys"]:
        s_sp.run_line(ev, 0)
    multi_conflicts.extend(check_multi(s_sp, "sneak_sp_2xshift", ["mouse1", "space", "scancode44", "w", "scancode26", "shift", "scancode225", "q", "scancode20"]))

    # Check +cmf shoots cleanly in BOTH sneak-latch states
    sneak_shoot_ok = True
    for lbl, st_sim in [("alt_shift", s_alt), ("sp_2xshift", s_sp)]:
        t_sim = CfgSim(cfg_root, depth_limit=5)
        t_sim.aliases = dict(st_sim.aliases)
        t_sim.binds = dict(st_sim.binds)
        t_sim.run_line("+cmf", 0)
        if "+attack" not in t_sim.cmds or "-sprint" in t_sim.cmds:
            sneak_shoot_ok = False

    # Check Schleichen+SPACE bomb-info & radarzoom
    s_info = CfgSim(cfg_root, depth_limit=5)
    s_info.aliases = dict(sim.aliases)
    s_info.binds = dict(sim.binds)
    s_info.run_line("+speed", 0)
    s_info.cmds.clear()
    s_info.run_line("+qys", 0)
    info_on_ok = "gameinstructor_enable" in s_info.cmds and ("+radarzoom" in s_info.cmds or "cl_radar_scale" in s_info.cmds)
    s_info.cmds.clear()
    s_info.run_line("-qys", 0)
    info_off_ok = "gameinstructor_enable" in s_info.cmds and ("-radarzoom" in s_info.cmds or "cl_radar_scale" in s_info.cmds or "cl_hud_radar_scale" in s_info.cmds)

    # Only flag runtime `bind` reachable from live key bindings (BFS over sim.aliases)
    reachable = set()
    queue = []
    for k, v in sim.binds.items():
        for st in split_stmts(v):
            toks = tokenize(st)
            if toks:
                nm = strip_q(toks[0])
                queue.append(nm)
                if nm.startswith("+"):
                    queue.append("-" + nm[1:])
    while queue:
        cur = queue.pop()
        if cur in reachable or cur not in sim.aliases:
            continue
        reachable.add(cur)
        for st in split_stmts(sim.aliases[cur]):
            toks = tokenize(st)
            if not toks:
                continue
            head = strip_q(toks[0])
            if len(toks) >= 3 and head.lower() == "bind":
                runtime_binds.append(f"REACHABLE:{cur} -> {st}")
            elif head == "alias" and len(toks) >= 3:
                for st2 in split_stmts(strip_q(toks[2])):
                    t2 = tokenize(st2)
                    if t2 and strip_q(t2[0]) in sim.aliases:
                        queue.append(strip_q(t2[0]))
            elif head in sim.aliases:
                queue.append(head)
    # Scoring (0-100)
    score_enc = max(0, 20 - 5 * len(bom_files) - 5 * len(oversized_files) - 2 * len(long_aliases))
    score_multi = max(0, 25 - 10 * len(multi_conflicts) - (0 if sneak_shoot_ok else 15))
    score_depth = 20 if (sneak_shoot_ok and info_on_ok and info_off_ok and len(multi_conflicts) == 0) else 5
    score_sdl = max(0, 15 - 5 * len(runtime_binds))
    score_hyg = max(0, 20 - min(10, len(missing_info)) - 5 * len(orphan_plus) - 5 * len(cheat_hits))
    total = score_enc + score_multi + score_depth + score_sdl + score_hyg

    return {
        "cfgRoot": str(cfg_root),
        "filesChecked": len(files),
        "binds": len(sim.binds),
        "aliases": len(sim.aliases),
        "score": total,
        "breakdown": {
            "encoding_cbuf": score_enc,
            "multi_input_safety": score_multi,
            "depth5_safety": score_depth,
            "zero_sdl": score_sdl,
            "hygiene_info": score_hyg,
        },
        "bomFiles": bom_files,
        "oversizedFiles": oversized_files,
        "longAliases": long_aliases,
        "runtimeBinds": runtime_binds,
        "missingInfo": missing_info,
        "orphanPlus": orphan_plus,
        "cheatHits": cheat_hits,
        "bootDepthDrops": len(sim.drops),
        "multiActionConflicts": multi_conflicts,
        "sneakShootOk": sneak_shoot_ok,
        "sneakSpaceBombInfoOnOk": info_on_ok,
        "sneakSpaceBombInfoOffOk": info_off_ok,
        "passed": (
            len(bom_files) == 0
            and len(oversized_files) == 0
            and len(multi_conflicts) == 0
            and sneak_shoot_ok
            and info_on_ok
            and info_off_ok
        ),
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("cfg_root", help="Path to CS2 cfg directory")
    ap.add_argument("--entry", default="valve.rc")
    ap.add_argument("--json", action="store_true")
    args = ap.parse_args()
    res = analyze(pathlib.Path(args.cfg_root), args.entry)
    if args.json:
        print(json.dumps(res, indent=2, ensure_ascii=False))
    else:
        print(f"LEETED™ CFG Pro-Score: {res['score']}/100 | PASS={res['passed']}")
        print(f"  Files={res['filesChecked']} Aliases={res['aliases']} Binds={res['binds']}")
        print(f"  BOM={len(res['bomFiles'])} Oversized={len(res['oversizedFiles'])} LongAlias={len(res['longAliases'])}")
        print(f"  MultiActionConflicts={len(res['multiActionConflicts'])} SneakShootOK={res['sneakShootOk']}")
        print(f"  Sneak+SPACE BombInfo ON={res['sneakSpaceBombInfoOnOk']} OFF={res['sneakSpaceBombInfoOffOk']}")
    sys.exit(0 if res["passed"] else 1)


if __name__ == "__main__":
    main()
