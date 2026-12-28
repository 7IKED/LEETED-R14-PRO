#!/usr/bin/env python3
"""Verify LEETED_R14_PRO_REPO integrity: 0 secrets, 0 private VDF/REG files, 0 banned doc labels, CFG & key folders present."""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent

FORBIDDEN_SUBS = ("steam_session_auth", "03_steam_userdata_and_cloud", "node_modules/", ".venv/", "userdata/52645", "userdata\\52645")
SECRET_RX = re.compile(r"(ghp_[A-Za-z0-9]{20,}|gho_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|AIza[0-9A-Za-z\-_]{20,}|sk-[A-Za-z0-9]{20,}|BEGIN (?:RSA |OPENSSH |EC )?PRIVATE KEY)")
BANNED_DOC_RX = re.compile(r"\b(?:chatgpt|gpt|claude|gridstack)\b", re.I)

def main():
    required = [
        "README.md",
        "00_START_HIER_WEITERGABE.md",
        "UPLOAD_UND_RELEASE_ANLEITUNG.md",
        "STRESS_TEST_R14_CFG.ps1",
        "cfg/valve.rc",
        "cfg/user/user_alt_crosshairs.cfg",
        "desktop-app/main.js",
        "desktop-app/renderer/index.html",
        "desktop-app/renderer/gamemode.html",
        "tablet-companion/index.html",
        "tablet-companion/gamemode.html",
        "skills",
        "docs/LEETED_R14_MASTER_PRESENTATION_v1.33.7.013.html",
        "docs/LEETED_R14_MASTER_PRESENTATION_v1.33.7.013.pdf",
        "docs/LEETED_R14_MASTER_PRESENTATION_v1.33.7.013_HELL.pdf",
    ]
    missing = [r for r in required if not (ROOT / r).exists()]
    forbidden, secrets, banned_docs, large_files = [], [], [], []
    cfg_count = 0

    for p in sorted(ROOT.rglob("*")):
        if not p.is_file():
            continue
        rel = p.relative_to(ROOT).as_posix()
        if rel.startswith(".git/"):
            continue
        if p.suffix.lower() == ".cfg":
            cfg_count += 1
        sz = p.stat().st_size
        if sz > 95 * 1024 * 1024:
            large_files.append(f"{rel} ({sz/1e6:.1f} MB)")
        low = rel.lower()
        if any(f in low for f in FORBIDDEN_SUBS) or p.suffix.lower() in (".reg", ".vdf", ".ssfn"):
            forbidden.append(rel)
        if p.suffix.lower() in (".md", ".txt", ".json", ".ps1", ".js", ".cfg", ".py", ".html", ".bat"):
            txt = p.read_text(encoding="utf-8", errors="ignore")
            if p.name != "VERIFY_REPO_INTEGRITY.py" and SECRET_RX.search(txt):
                secrets.append(rel)
            if p.suffix.lower() in (".md", ".txt") and rel.startswith(("docs/", "00_", "README", "UPLOAD_")):
                m = BANNED_DOC_RX.findall(txt)
                if m:
                    banned_docs.append(f"{rel}:{sorted(set(x.lower() for x in m))}")

    print(f"CFG_FILES={cfg_count} | MISSING={missing}")
    print(f"FORBIDDEN={forbidden} | SECRETS={secrets} | LARGE_GT95MB={large_files}")
    print(f"BANNED_DOCS={banned_docs}")
    ok = not (missing or forbidden or secrets or large_files or banned_docs)
    print("REPO_INTEGRITY_PASS" if ok else "REPO_INTEGRITY_FAIL")
    sys.exit(0 if ok else 1)

if __name__ == "__main__":
    main()
