"""
DEVKiTZ(TM) x LEETED(TM) R14 PRO v1.33.7.008[beta] — Parallel Read-Only Audit Workflow.

Executed via Antigravity `run_workflow` (provides `phase`, `parallel`, `agent`, `log`,
and top-level `await` via PyCF_ALLOW_TOP_LEVEL_AWAIT).

Read-only verification across 4 domains:
  1. CS2 R14 CFG Depth-5 & v1.33.7.008 Pointer-Switch Rules
  2. LEETED Desktop Suite (GridStack/daisyUI) & LEETERM_WEB_TM (TuiCss) UI Compliance
  3. Game-Feeling Backup Vault (Documents\\LEETED_BACKUPS) & PowerShell 5.1 BOM/AST Gate
  4. Offline Master Vault (Documents\\ltdd) Structure & SHA-256 Integrity
"""

import json

DEFAULT_TARGETS = {
    "staging_root": r"C:\DEVKiTZ\01_PROJECTS\LEETED_R14_STAGING",
    "leeterm_root": r"C:\DEVKiTZ\01_PROJECTS\LEETERM_WEB_TM",
    "backup_root": r"C:\Users\BAZE²\Documents\LEETED_BACKUPS",
    "ltdd_root": r"C:\Users\BAZE²\Documents\ltdd",
    "restore_ps1": r"C:\DEVKiTZ\04_SYSTEM\startup\dkz-cs2-pro-restore.ps1",
}

AUDIT_RESULT_SCHEMA = {
    "type": "object",
    "properties": {
        "domain": {"type": "string"},
        "passed": {"type": "boolean"},
        "checks_run": {"type": "array", "items": {"type": "string"}},
        "metrics": {"type": "object"},
        "blockers": {"type": "array", "items": {"type": "string"}},
        "summary": {"type": "string"},
    },
    "required": ["domain", "passed", "checks_run", "blockers", "summary"],
}


def build_audit_tasks(cfg: dict) -> list[dict]:
    staging = cfg["staging_root"]
    leeterm = cfg["leeterm_root"]
    backup = cfg["backup_root"]
    ltdd = cfg["ltdd_root"]
    restore_ps1 = cfg["restore_ps1"]

    return [
        {
            "domain": "cfg-depth5",
            "role": "CFG Depth-5 Auditor",
            "prompt": (
                f"Perform a STRICT READ-ONLY audit of the CS2 R14 PRO v1.33.7.008[beta] CFG in `{staging}`.\n"
                "Do NOT modify any files. Run:\n"
                f"1) `powershell -NoProfile -ExecutionPolicy Bypass -File \"{staging}\\STRESS_TEST_R14_CFG.ps1\"`\n"
                f"2) `powershell -NoProfile -ExecutionPolicy Bypass -File \"{staging}\\AUDIT_R14_CFG.ps1\"`\n"
                f"3) Validate `{staging}\\app\\renderer\\feature-map.json` with `python -m json.tool`.\n"
                f"4) Inspect `{staging}\\cfg\\user\\user_options.cfg` for `opt_extra_tick_1`, `opt_ragdolls_kills_1`, "
                "`opt_attax_chain_1`, `opt_postshot_cross_1`, `opt_space_sens_0405_1`, `opt_knife_attax_021_1`, "
                "`opt_e_flash_decoy_1`, `opt_preset_v008_new`, and `opt_preset_v007_old`.\n"
                "Verify `Depth <= 5`, `bomFiles == 0`, `runtimeBinds == 0`, `missingInfo == 0`, `orphanPlus == 0`."
            ),
        },
        {
            "domain": "ui-suite-tui",
            "role": "Suite & TuiCss UI Auditor",
            "prompt": (
                f"Perform a STRICT READ-ONLY UI & code compliance audit for Suite (`{staging}\\app\\renderer`) "
                f"and LEETERM_WEB_TM (`{leeterm}`).\n"
                "Do NOT modify any files. Verify:\n"
                f"1) Offline assets exist: `{staging}\\app\\renderer\\vendor\\gridstack\\dkz-gridstack.css`, "
                "`dkz-gridstack.js`, `vendor\\daisyui\\daisyui-leeted.css`, `dkz-feature-toggles.js`, "
                f"and `{leeterm}\\vendor\\tuicss\\tuicss-leeted.css`.\n"
                "2) Zero external CDN URLs, zero React/Vue/Angular/jQuery, zero raw `console.log`, and `esc()` usage before `innerHTML`.\n"
                "3) All 3 themes (`dark`, `light`, `matrix`) and responsive `scrollWidth <= innerWidth` at `1280x960` and `1920x1080`.\n"
                "4) `LEETERM_WEB_TM` contains NO GridStack references (pure TuiCss)."
            ),
        },
        {
            "domain": "backup-vault",
            "role": "Backup & PS5.1 BOM Auditor",
            "prompt": (
                f"Perform a STRICT READ-ONLY audit of the Backup Vault (`{backup}`) and PowerShell 5.1 scripts.\n"
                "NEVER run `reg import`, `RESTORE_ALL.bat`, or `shutdown`.\n"
                "Verify:\n"
                f"1) `{backup}\\GameFeeling_Backup_Restore.bat` and `{staging}\\startup\\GameFeeling_Backup_Restore.bat` exist and match.\n"
                f"2) Vault folders (`Snapshots`, `LATEST`, `RESTORE\\RESTORE_ALL.bat`, `MouseFix_*`) exist.\n"
                f"3) Check `{staging}\\app\\scripts\\LEETED_Backup.ps1`, `{staging}\\app\\scripts\\LEETED_Engine.ps1`, "
                f"and `{restore_ps1}` for UTF-8 BOM (`0xEF 0xBB 0xBF`) == True and `Parser::ParseFile` errors == 0.\n"
                f"4) Run read-only `LEETED_Backup.ps1 -Mode list` and `LEETED_Engine.ps1 -Mode sysinfo`."
            ),
        },
        {
            "domain": "ltdd-integrity",
            "role": "ltdd Integrity Auditor",
            "prompt": (
                f"Perform a STRICT READ-ONLY integrity check of `{ltdd}`.\n"
                "Do NOT modify or delete any files. Verify:\n"
                f"1) Core directories `01_LIVE_CS2_CFG` through `09_ESPORT_ORG_AND_BRAND_KIT` and `00_README_MASTER_INDEX.md` exist.\n"
                f"2) `{ltdd}\\07_INTEGRITY\\SHA256_MANIFEST.json` parses cleanly via `python -m json.tool` and "
                f"`{ltdd}\\07_INTEGRITY\\SHA256_CHECKSUMS.txt` is non-empty.\n"
                "3) Spot-check SHA-256 hashes of key manifest entries against disk files and report any drift."
            ),
        },
    ]


phase("Discover & Inventory")
cfg = {**DEFAULT_TARGETS, **(args if "args" in globals() and isinstance(args, dict) else {})}
tasks = build_audit_tasks(cfg)
log(f"Starting LEETED v1.33.7.008[beta] parallel read-only audit across {len(tasks)} domains.")

phase("Parallel Read-Only Verification")
results = await parallel(
    tasks,
    lambda t: agent(
        t["prompt"],
        schema=AUDIT_RESULT_SCHEMA,
        role=t["role"],
        workspace="inherit",
    ),
)

phase("Aggregate Audit Gate")
passed_all = all(bool(r.get("passed")) for r in results)
total_blockers = sum(len(r.get("blockers") or []) for r in results)
summary_report = {
    "workflow": "leeted_v008_audit_workflow",
    "release": "v1.33.7.008[beta]",
    "passed_all": passed_all,
    "total_blockers": total_blockers,
    "results": results,
}
log(f"Audit complete | passed_all={passed_all} | total_blockers={total_blockers}")
print(json.dumps(summary_report, indent=2, ensure_ascii=False))
