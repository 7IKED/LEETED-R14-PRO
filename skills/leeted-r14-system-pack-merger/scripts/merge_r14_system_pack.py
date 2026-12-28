#!/usr/bin/env python3
"""LEETED™ R14 System-Pack Merger — creates a hardware-adapted R14 PRO CFG + profile bundle."""
import argparse
import json
import pathlib
import shutil
import subprocess
import sys


def compute_system_profile(res: str, hz: int, threads: int, net: str, dpi: int, sens: float):
    w, h = [int(x) for x in res.lower().split("x")]
    aspect = w / h
    y_scale = 1.5 if aspect < 1.5 else 1.0
    net_map = {
        "lan": {"tick": 1, "rate": 786432, "afd": 524288, "mtu": 1460, "throttling": "0xFFFFFFFF", "preset": "ULTRA"},
        "wlan": {"tick": 1, "rate": 393216, "afd": 131072, "mtu": 1420, "throttling": "10", "preset": "MID"},
        "lte": {"tick": 2, "rate": 196608, "afd": 131072, "mtu": 1420, "throttling": "10", "preset": "LTE"},
    }
    np = net_map.get(net.lower(), net_map["wlan"])
    return {
        "resolution": res,
        "yScale": y_scale,
        "hz": hz,
        "threads": threads,
        "dpi": dpi,
        "baseSens": sens,
        "edpi": round(dpi * sens, 1),
        "network": net.lower(),
        "recommendedTick": np["tick"],
        "recommendedRate": np["rate"],
        "recommendedAfdBytes": np["afd"],
        "recommendedMtu": np["mtu"],
        "recommendedThrottling": np["throttling"],
        "launchOptions": f"-high -threads {threads} -novid -freq {hz} +fps_max {hz} +exec valve.rc",
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--r14-src", required=True)
    ap.add_argument("--user-cfg", default=None, help="Optional legacy/foreign user cfg to extract safe convars from")
    ap.add_argument("--out-dir", required=True)
    ap.add_argument("--res", default="1280x960")
    ap.add_argument("--hz", type=int, default=999)
    ap.add_argument("--threads", type=int, default=12)
    ap.add_argument("--net", choices=["lan", "wlan", "lte"], default="lan")
    ap.add_argument("--dpi", type=int, default=800)
    ap.add_argument("--sens", type=float, default=0.33)
    args = ap.parse_args()

    src = pathlib.Path(args.r14_src)
    out = pathlib.Path(args.out_dir)
    if out.exists():
        shutil.rmtree(out)
    out.mkdir(parents=True, exist_ok=True)
    cfg_dst = out / "cfg"
    shutil.copytree(src, cfg_dst)

    prof = compute_system_profile(args.res, args.hz, args.threads, args.net, args.dpi, args.sens)

    # Write adapted user_options override block preserving UTF-8 no-BOM & //#info
    uo = cfg_dst / "user" / "user_options.cfg"
    if uo.exists():
        txt = uo.read_text(encoding="utf-8-sig")
        txt = txt.replace("opt_extra_tick_0", f"opt_extra_tick_{prof['recommendedTick']}")
        txt = txt.replace("opt_extra_tick_1", f"opt_extra_tick_{prof['recommendedTick']}")
        txt = txt.replace("opt_extra_tick_2", f"opt_extra_tick_{prof['recommendedTick']}")
        uo.write_bytes(txt.encode("utf-8"))

    # Write merged custom profile note if --user-cfg provided
    imported_convars = []
    if args.user_cfg and pathlib.Path(args.user_cfg).exists():
        ucfg_txt = pathlib.Path(args.user_cfg).read_text(encoding="utf-8-sig", errors="ignore")
        safe_prefixes = ("viewmodel_", "cl_crosshair", "cl_radar_", "snd_", "volume", "zoom_sensitivity_ratio")
        for line in ucfg_txt.splitlines():
            s = line.strip()
            if s.startswith("//") or not s:
                continue
            tok = s.split()[0].strip('"').lower()
            if tok.startswith(safe_prefixes):
                imported_convars.append(s)
        merged_file = cfg_dst / "user" / "user_merged_imports.cfg"
        hdr = [
            "// LΞΞ7ΞÐ™ R14 SYSTEM-PACK MERGER — SICHERE IMPORTIERTE CONVARS",
            "//#info (user/user_merged_imports.cfg | Automatisch aus User-CFG extrahierte sichere ConVars)",
        ]
        merged_file.write_bytes(("\n".join(hdr + imported_convars) + "\n").encode("utf-8"))

    (out / "SYSTEM_PACK_PROFILE.json").write_text(json.dumps(prof, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    # Run analyzer gate
    analyzer = pathlib.Path(__file__).resolve().parents[2] / "leeted-cs2-cfg-analyzer-scorer" / "scripts" / "analyze_and_score_cfg.py"
    if analyzer.exists():
        r = subprocess.run([sys.executable, str(analyzer), str(cfg_dst), "--json"], capture_output=True, text=True)
        print(r.stdout)
        sys.exit(r.returncode)
    print(json.dumps({"merged": str(out), "profile": prof, "importedConvars": len(imported_convars)}, indent=2))


if __name__ == "__main__":
    main()
