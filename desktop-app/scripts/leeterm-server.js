'use strict';

const http = require('http');
const fs = require('fs');
const path = require('path');
const os = require('os');
const { URL } = require('url');
const { execFile, spawn } = require('child_process');

const PORT = 1337;
const HOST = '0.0.0.0';
const BRAND_LOGO = 'LΞΞ7ΞÐ™';
const VERSION = 'v1.33.7.008[beta]';
const RELEASE_TARGET = 'v1.33.7.008[beta] · R14-GOLD-2026-12-12';

const CSGO_CFG_DIR = 'C:\\Program Files (x86)\\Steam\\steamapps\\common\\Counter-Strike Global Offensive\\game\\csgo\\cfg';
const USER_OPTIONS_CFG = path.join(CSGO_CFG_DIR, 'user', 'user_options.cfg');
const STAGING_CFG_DIR = 'C:\\DEVKiTZ\\01_PROJECTS\\LEETED_R14_STAGING\\cfg';
const STAGING_USER_OPTIONS_CFG = path.join(STAGING_CFG_DIR, 'user', 'user_options.cfg');
const ENGINE_PS1 = [
  path.join(__dirname, 'LEETED_Engine.ps1'),
  'C:\\DEVKiTZ\\01_PROJECTS\\LEETED_R14_STAGING\\app\\scripts\\LEETED_Engine.ps1',
  'C:\\DEVKiTZ\\01_PROJECTS\\leeted-setup-v1.33.7.77\\scripts\\LEETED_Engine.ps1',
  'C:\\Users\\BAZE²\\Desktop\\LEETED_Setup_v1.33.7.77\\resources\\app\\scripts\\LEETED_Engine.ps1'
].find((p) => fs.existsSync(p)) || 'C:\\DEVKiTZ\\01_PROJECTS\\LEETED_R14_STAGING\\app\\scripts\\LEETED_Engine.ps1';
const BACKUP_PS1 = [
  path.join(__dirname, 'LEETED_Backup.ps1'),
  'C:\\DEVKiTZ\\01_PROJECTS\\LEETED_R14_STAGING\\app\\scripts\\LEETED_Backup.ps1',
  'C:\\DEVKiTZ\\01_PROJECTS\\leeted-setup-v1.33.7.77\\scripts\\LEETED_Backup.ps1'
].find((p) => fs.existsSync(p)) || 'C:\\DEVKiTZ\\01_PROJECTS\\LEETED_R14_STAGING\\app\\scripts\\LEETED_Backup.ps1';
const BACKUPS_ROOT_DIR = path.join(os.homedir(), 'Documents', 'LEETED_BACKUPS');
const CLEAN_START_PS1 = [
  'C:\\DEVKiTZ\\04_SYSTEM\\startup\\dkz-cs2-clean-start.ps1',
  'C:\\DEVKiTZ\\01_PROJECTS\\LEETED_R14_STAGING\\startup\\dkz-cs2-clean-start.ps1'
].find((p) => fs.existsSync(p)) || 'C:\\DEVKiTZ\\04_SYSTEM\\startup\\dkz-cs2-clean-start.ps1';
const STRESS_TEST_PS1 = 'C:\\DEVKiTZ\\01_PROJECTS\\LEETED_R14_STAGING\\STRESS_TEST_R14_CFG.ps1';
const SERVER_PICKER_EXE = 'C:\\Users\\BAZE²\\Desktop\\CS2-ProGaming-Optimizer\\assets\\CS2ServerPicker.exe';
const USER_VAULT_DIR = 'C:\\DEVKiTZ\\04_SYSTEM\\LEETED_USER_VAULTS';
const PROFILES_JSON = path.join(USER_VAULT_DIR, 'SETUP_PROFILES.json');
const CRASH_STATE_JSON = path.join(USER_VAULT_DIR, 'CRASH_SAFE_SESSION_STATE.json');

const RATE_PRESETS = {
  LOW: { val: 98304, winBuf: 65536, label: 'LOW · 98304 (64KB Anti-Bloat)' },
  MID: { val: 393216, winBuf: 131072, label: 'MID · 393216 (128KB Match)' },
  HIGH: { val: 524288, winBuf: 262144, label: 'HIGH · 524288 (256KB Fast)' },
  LAN: { val: 786432, winBuf: 524288, label: 'LAN · 786432 (512KB Max)' }
};

let sessionCwd = fs.existsSync('C:\\DEVKiTZ') ? 'C:\\DEVKiTZ' : process.cwd();

const DUCKDB_CATALOG = [
  { id: 'CFG-00', cat: 'CFG', key: '999 Hz / fps_max 999 (143 Hz Optional)', val: '-freq 999 +fps_max 999', unit: 'Hz/FPS', tier: 'PRO', desc: '999 Hz & fps_max 999 als aktiver LΞΞ7ΞÐ™ Standard (opt_freq_mode_999); 143 Hz optional auswaehlbar (opt_freq_mode_143).' },
  { id: 'GPU-01', cat: 'GPU', key: 'NVIDIA Profile Inspector (BIG Clan / se0rFPS)', val: 'leeted-bigclan-cs2.nip', unit: 'NIP XML', tier: 'PRO', desc: 'BIG Clan Low-Latency Profil (Uncapped 999 FPS, Low Latency On, Pre-Rendered 1, Power Max Perf, Turing/RTX Auto-Tune).' },
  { id: 'CFG-01', cat: 'CFG', key: 'sensitivity / SPACE 0.405 / Knife 0.21 (Tiefe<=5)', val: '0.33 / SPACE 0.405 / KNIFE 0.21 / FIRE 0.205', unit: 'Ratio', tier: 'R14', desc: 'v1.33.7.008 FSM (Tiefe<=5): SPACE=0.405 (+CSOBVA...), Messer=0.21 (+ATTAX), Schuss=0.205 sticky (+attack->cross0->cross1 -> Post-Shot CSH8ze... bis SPACE/Q/W), Idle/W=0.33.' },
  { id: 'CFG-02', cat: 'CFG', key: 'EINFG (INS) & F2 Notes-Mirror', val: '+r14_ins_refresh / r14_f2_cur', unit: 'Bind', tier: 'R14', desc: 'EINFG: Hold-Konsole + Refresh (<8ms); F2: 4-Ordner Notes-Mirror (ALT+F2 Reload).' },
  { id: 'CFG-03', cat: 'CFG', key: 'POS1 (HOME)', val: '+r14_pos1_faceit', unit: 'Bind', tier: 'R14', desc: '-faceit Darstellung (echte Namen, Spielerfotos, Farbenrand) + Scoreboard + callvote.' },
  { id: 'CFG-04', cat: 'CFG', key: 'Taste H / ALT+H', val: 'Viewmodel / HUD-Farbe', unit: 'Bind', tier: 'R14', desc: 'H wechselt Viewmodel (User -> Proview -> Trillview); ALT+H schaltet HUD-Farbe.' },
  { id: 'CFG-05', cat: 'CFG', key: 'Taste 3 / 4 + Wheel', val: '+r14_nade3 / +r14_nade4', unit: 'Bind', tier: 'R14', desc: '3 = Non-Damage (Flash/Smoke/Decoy); 4 = Damage (HE/Molo Fix); Halten + Scroll = Cycle.' },
  { id: 'CFG-06', cat: 'CFG', key: 'Taste R / MWheelUp', val: '+r14_reload_radar / +mwup_reload', unit: 'Bind', tier: 'R14', desc: 'R halten = lautloses Reload + +radarzoom; MWheelUp = Reload mit aktueller Waffe in der Hand.' },
  { id: 'CFG-07', cat: 'CFG', key: 'CAPSLOCK + Wheel / G', val: '+dropbomb / +r14_g_menu', unit: 'Bind', tier: 'R14', desc: 'CAPS halten + Wheel wirft einzelne Granaten; CAPS+G/ALT+CAPS = Waffe droppen; G/SPACE+G = Graffiti.' },
  { id: 'CFG-08', cat: 'CFG', key: 'Taste N / ALT+B / B+SPACE', val: '+r14_n_jump_mode / Swap', unit: 'Bind', tier: 'R14', desc: 'N: Konsole-Status (ohne Jump/Duck); ALT+B: Jump-Mode; B halten+SPACE tauscht B & SPACE live.' },
  { id: 'CFG-09', cat: 'CFG', key: 'SPACE + 2xSHIFT & ALT+SHIFT', val: 'Freihand Sneak-Toggle (Tiefe<=4)', unit: 'Bind', tier: 'R14', desc: 'Dauer-Schleichen bleibt nach Initial-SPACE-Release freihand AN; Schuss / next-SPACE / 3. SHIFT = sofort AUS (-sprint).' },
  { id: 'CFG-10', cat: 'CFG', key: 'Q+SPACE & Taste E (Flash>Smoke / Decoy>Waffe)', val: '+qyq / +qys / +use_buy', unit: 'Bind', tier: 'R14', desc: 'Q+SPACE=Messer -> SPACE-Up=Pistole -> Q-Up=Hauptwaffe; E-Stand Hold=Flash>Smoke, Release=Decoy>Hauptwaffe>Pistole (Alt/Neu umschaltbar).' },
  { id: 'CFG-11', cat: 'CFG', key: 'ALT+V', val: 'clutch_mode_toggle', unit: 'Bind', tier: 'R14', desc: 'Nativer CS2 Voice-Clutch Fix ohne legacy -voice_key Reset.' },
  { id: 'CFG-12', cat: 'PRIVACY', key: 'cl_crosshair_friendly_warning', val: '0', unit: 'Convar', tier: 'LOCK', desc: 'Deaktiviert Fadenkreuz-Warnung auf Mitspielern/Freunden; cl_show_observer_crosshair 0.' },
  { id: 'CFG-13', cat: 'AUDIO', key: 'snd_mute_losefocus', val: 'false', unit: 'Convar', tier: 'LOCK', desc: 'Ton bleibt aktiv wenn CS2 minimiert oder fokusslos ist (Alt-Tab Matchready).' },
  { id: 'CFG-14', cat: 'CFG', key: 'Debug-Modus & 3-Part Start-Konsole', val: 'debug / opt_debug_mode_0', unit: 'Console', tier: 'R14', desc: 'Standard sauber (nur User/Echos/Teamsay); Befehl debug schaltet Laufzeit-Logs AN/AUS; Start-Screen: LΞΞ7ΞÐ™ ASCII + Keymap + Funktions-Board.' },
  { id: 'CFG-15', cat: 'CFG', key: 'CS2 Extra Tick & Kill-Ragdolls + Win-Net Sync', val: 'opt_extra_tick_1 / opt_ragdolls_kills_1', unit: 'Sync', tier: 'PRO', desc: 'Startstandard Tick=1 (0/2 waehlbar, schaltet Windows TCP/Throttling parallel) & Kill-Ragdolls=1 (0 waehlbar).' },
  { id: 'CFG-16', cat: 'CFG', key: 'Modulare Alt/Neu & Subfunktions-Toggles', val: 'user_options.cfg / Popup', unit: 'Toggle', tier: 'R14', desc: 'Alle v1.33.7.008 Binds & Subfunktionen einzeln zwischen NEU (Start-Aktiv), ALT (Gold) und AUS schaltbar.' },
  { id: 'SYS-02', cat: 'BACKUP', key: 'Game-Feeling Backup & Restore Tresor', val: 'Dokumente\\LEETED_BACKUPS', unit: 'Vault', tier: 'PRO', desc: 'Fester Pfad fuer Registry, Netcode, Maus, MMCSS/Timer, CS2 CFG, 1:1 MouseFix-Generator & RESTORE_ALL.bat.' },
  { id: 'GPU-01', cat: 'GPU', key: 'NVIDIA Reflex (r_low_latency)', val: '2 (EIN + BOOST · 0.00ms Sleep)', unit: 'Dropdown', tier: 'SYS', desc: 'ULTIMATE Standard=2 (EIN+BOOST mit engine_low_latency_sleep_after_client_tick=false); 1=EIN; 0=AUS.' },
  { id: 'GPU-02', cat: 'GPU', key: 'Spielerkontrast (r_player_visibility_mode)', val: '1 (ULTIMATE EIN) / 0', unit: 'Dropdown', tier: 'SYS', desc: '1=EIN (ULTIMATE Kontrast-Boost in dunklen Ecken), 0=AUS (LAN-Kanten).' },
  { id: 'GPU-03', cat: 'GPU', key: 'NVIDIA & CS2 ULTIMATE Preset', val: 'ULTIMATE @ 999 Hz', unit: 'Preset', tier: 'PRO', desc: 'PowerMizer Max Performance, EnableLowLatencyMode=1, EnableGR535=0, CMAA2, Schatten Sehr Hoch + Alle, Anisotrop 4x, HDR Qualitaet.' },
  { id: 'NET-01', cat: 'NET', key: 'TCP-Optimizer 1:1 & MTU', val: 'Eth=1460 · VPN=1420', unit: 'Bytes', tier: 'SYS', desc: 'CTCP CongestionProvider=5, AutoTuning=3, ECN=1, TcpAckFrequency=1, TCPNoDelay=1.' },
  { id: 'NET-02', cat: 'NET', key: 'Live-TTL Kalibrierung', val: '64 - MedianHops', unit: 'TTL', tier: 'SYS', desc: 'Asynchroner 5-Target Ping-Sweep auf auswaehlbarem Netzwerkadapter/IP.' },
  { id: 'NET-03', cat: 'NET', key: 'Windows AFD / CS2 Rate & GameMode Throttle', val: 'LOW 98304 (64KB AFD)..LAN', unit: 'B/s', tier: 'PRO', desc: 'Im Gridstack GameMode Overlay waehlbar (LOW/MID/HIGH/LAN) + Auto-Throttle im GameMode + Boot-Persistenz.' },
  { id: 'KRN-01', cat: 'KERNEL', key: 'NtSetTimerResolution + Standby Purge', val: '0.50 ms', unit: 'NT-Syscall', tier: 'PRO', desc: 'NT-Kernel Timer Lock + NtSetSystemInformation Standby-List Purge.' },
  { id: 'KRN-02', cat: 'MOUSE', key: 'CPLMouseFix + SPI_SETMOUSE', val: '[0, 0, 0] 1:1', unit: 'Kernel', tier: 'PRO', desc: 'SmoothMouseX/Y Linear Hex-Kurven + Win32 RAM Watchdog gegen Beschleunigung.' },
  { id: 'SYS-01', cat: 'GAMEMODE', key: 'Gridstack GAME MODE Overlay', val: '12-Col Modular Shell', unit: 'Mode', tier: 'PRO', desc: 'Modular verschiebbares/skalierbares Overlay mit Setup-Profilen, GameMode-Rate-Throttle & Boot-Persistenz.' },
  { id: 'APP-01', cat: 'COMMS', key: 'Discord PiP / TeamSpeak / Server Picker', val: 'Live Integration', unit: 'Tool', tier: 'UI', desc: 'Always-On-Top Discord PiP (Minimiert auf X), TS3 Start/Install, CS2 Server Picker.' },
  { id: 'APP-02', cat: 'DEV', key: 'LEETERM[DEV-CMD] ESC Entwicklerkonsole', val: 'cmd.exe Bridge (:1337)', unit: 'Shell', tier: 'R14', desc: 'ESC oeffnet unten im Fensterboden einen aufziehbaren Split-Drawer verbunden mit lokaler cmd.exe (Landing, GameMode, Taktik).' },
  { id: 'TAC-01', cat: 'TAKTIK', key: 'LΞΞ7ΞÐ™ Taktik-Board v2.0', val: '7 Active Maps', unit: 'Board', tier: 'R14', desc: 'Mirage, Inferno, Nuke, Ancient, Anubis, Dust2, Train · Canvas, setpos, Economy, Timer.' }
];

const REG_CACHE = { ts: 0, data: null };

function isLoopback(req) {
  const addr = String((req && req.socket && req.socket.remoteAddress) || '');
  return addr === '127.0.0.1' || addr === '::1' || addr === '::ffff:127.0.0.1';
}

function getLanIp() {
  const ifaces = os.networkInterfaces();
  let preferred = '';
  for (const name of Object.keys(ifaces)) {
    for (const net of ifaces[name] || []) {
      if (net.family === 'IPv4' && !net.internal) {
        if (net.address.startsWith('192.168.')) return net.address;
        if (!preferred) preferred = net.address;
      }
    }
  }
  return preferred || '192.168.2.69';
}

function readRegistrySnapshot(forceFresh) {
  return new Promise((resolve) => {
    const now = Date.now();
    if (!forceFresh && REG_CACHE.data && now - REG_CACHE.ts < 2500) {
      return resolve(REG_CACHE.data);
    }
    const psCmd = '$r = Get-ItemProperty "HKCU:\\Software\\LEETED\\Netcode" -ErrorAction SilentlyContinue; $r2 = Get-ItemProperty "HKCU:\\Software\\LEETED" -ErrorAction SilentlyContinue; $o = @{}; if ($r2) { foreach ($p in $r2.PSObject.Properties) { if ($p.Name -notlike "PS*") { $o[$p.Name] = $p.Value } } }; if ($r) { foreach ($p in $r.PSObject.Properties) { if ($p.Name -notlike "PS*") { $o[$p.Name] = $p.Value } } }; $o | ConvertTo-Json -Compress';
    execFile('powershell.exe', ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-Command', psCmd], { timeout: 2500, windowsHide: true }, (err, stdout) => {
      let parsed = {};
      if (!err && stdout) {
        try { parsed = JSON.parse(stdout.trim() || '{}'); } catch (_) { parsed = {}; }
      }
      REG_CACHE.ts = Date.now();
      REG_CACHE.data = parsed;
      resolve(parsed);
    });
  });
}

function queryDuckCatalog(rawQuery) {
  const q = String(rawQuery || '').trim();
  const rows = DUCKDB_CATALOG;
  if (!q || q === '*' || q.toUpperCase() === 'SELECT *') {
    return rows;
  }
  const whereMatch = q.match(/where\s+(.+)$/i);
  if (whereMatch) {
    const clause = whereMatch[1];
    const eqMatch = clause.match(/([a-z_]+)\s*=\s*['"]?([a-zA-Z0-9_\-.*]+)['"]?/i);
    if (eqMatch) {
      const col = eqMatch[1].toLowerCase();
      const val = eqMatch[2].toLowerCase();
      return rows.filter((r) => String(r[col] || '').toLowerCase() === val);
    }
    const likeMatch = clause.match(/([a-z_]+)\s+like\s+['"]%?([^%'"]+)%?['"]/i);
    if (likeMatch) {
      const col = likeMatch[1].toLowerCase();
      const val = likeMatch[2].toLowerCase();
      return rows.filter((r) => String(r[col] || '').toLowerCase().includes(val));
    }
  }
  const terms = q.toLowerCase().split(/\s+/).filter(Boolean);
  return rows.filter((r) => {
    const hay = `${r.id} ${r.cat} ${r.key} ${r.val} ${r.tier} ${r.desc}`.toLowerCase();
    return terms.every((t) => hay.includes(t));
  });
}

function executeLocalCmd(rawCmd) {
  return new Promise((resolve) => {
    const cmdText = String(rawCmd || '').trim();
    if (!cmdText) {
      return resolve({ ok: true, cwd: sessionCwd, exitCode: 0, stdout: '', stderr: '', elapsedMs: 0 });
    }
    const t0 = performance.now();
    const marker = '__L3373D_CWD__=';
    const wrapped = `chcp 65001 >nul & ${cmdText} & echo. & echo ${marker}%CD%`;
    execFile(
      'cmd.exe',
      ['/d', '/s', '/c', wrapped],
      {
        cwd: fs.existsSync(sessionCwd) ? sessionCwd : 'C:\\',
        timeout: 15000,
        maxBuffer: 1024 * 1024,
        windowsHide: true,
        encoding: 'utf8'
      },
      (err, stdout, stderr) => {
        let outStr = String(stdout || '');
        const errStr = String(stderr || '');
        const lines = outStr.split(/\r?\n/);
        const kept = [];
        for (const ln of lines) {
          if (ln.startsWith(marker)) {
            const candidate = ln.slice(marker.length).trim();
            if (candidate && fs.existsSync(candidate)) {
              sessionCwd = candidate;
            }
          } else {
            kept.push(ln);
          }
        }
        outStr = kept.join('\n').replace(/\n+$/, '');
        const exitCode = err && typeof err.code === 'number' ? err.code : (err ? 1 : 0);
        const elapsedMs = Math.round((performance.now() - t0) * 100) / 100;
        resolve({
          ok: !err || exitCode === 0,
          cwd: sessionCwd,
          exitCode,
          stdout: outStr,
          stderr: errStr.trim(),
          timedOut: Boolean(err && err.killed),
          elapsedMs
        });
      }
    );
  });
}

function openNativeCmdWindow() {
  const startDir = fs.existsSync(sessionCwd) ? sessionCwd : 'C:\\DEVKiTZ';
  spawn(
    'cmd.exe',
    ['/c', 'start', `${BRAND_LOGO} DEV CONSOLE`, 'cmd.exe', '/k', `cd /d "${startDir}" && echo ${BRAND_LOGO} R14 PRO DEV CONSOLE [VERBUNDEN MIT LEETERM :1337]`],
    { detached: true, stdio: 'ignore', windowsHide: true }
  ).unref();
  return { ok: true, cwd: startDir, msg: `Lokale cmd.exe geoeffnet in ${startDir}` };
}

function normRateKey(v, fallback = 'MID') {
  const k = String(v || '').toUpperCase().trim();
  return Object.prototype.hasOwnProperty.call(RATE_PRESETS, k) ? k : fallback;
}

function buildSettingsSnapshot(reg) {
  const r = reg || {};
  const rp = normRateKey(r.RatePreset, 'LOW');
  const ri = RATE_PRESETS[rp];
  const gmRp = normRateKey(r.GameModeRatePreset, 'LOW');
  const fq = Number(r.TargetFreq) === 143 ? 143 : 999;
  const threads = Number(r.LaunchThreads) > 0 ? Number(r.LaunchThreads) : 12;
  const extraTick = [0, 1, 2].includes(Number(r.Cs2ExtraTick)) ? Number(r.Cs2ExtraTick) : 1;
  const killRagdolls = [0, 1].includes(Number(r.Cs2KillRagdolls)) ? Number(r.Cs2KillRagdolls) : 1;
  const tickProfiles = {
    0: 'TICK 0 (Direkt) · Win-Net: Throttling=OFF · AckFreq=1 · NoDelay=1',
    1: 'TICK 1 (Jitter-Guard STD) · Win-Net: ThrottlingIdx=10 · AckFreq=1 · NoDelay=1',
    2: 'TICK 2 (Loss-Buffer) · Win-Net: ThrottlingIdx=10 · AckFreq=2 · DelAck=1'
  };
  return {
    ratePreset: rp,
    rateValue: Number(r.RateValue) || ri.val,
    afdWindowBytes: Number(r.AfdWindowBytes) || ri.winBuf,
    gameModeRatePreset: gmRp,
    gameModeAutoThrottle: (r.GameModeAutoThrottle === undefined || r.GameModeAutoThrottle === null) ? true : Number(r.GameModeAutoThrottle) === 1,
    cs2ExtraTick: extraTick,
    cs2KillRagdolls: killRagdolls,
    winNetTickProfile: tickProfiles[extraTick] || tickProfiles[1],
    backupsDir: BACKUPS_ROOT_DIR,
    targetMtu: r.TargetMtu || 1460,
    vpnMtu: 1420,
    customTtl: r.CustomTTL || 58,
    launchThreads: threads,
    targetFreq: fq,
    launchOptions: r.LockedLaunchOptions || `-high -threads ${threads} -novid -freq ${fq} +fps_max 999 +exec valve.rc`,
    resolution: r.LockedResolution || '1280x960',
    displayMode: r.LockedDisplayMode || 'FULL',
    videoPreset: r.LockedVideoPreset || 'ULTIMATE',
    playerContrast: typeof r.PlayerContrast === 'number' ? r.PlayerContrast : 1,
    reflexMode: typeof r.ReflexMode === 'number' ? r.ReflexMode : 2,
    debugMode: typeof r.DebugMode === 'number' ? r.DebugMode : 0,
    calibAdapter: r.CalibAdapter || 'AUTO',
    activeProfile: r.ActiveCustomProfile || 'PRO_STD',
    customChecks: r.CustomSelectedChecks || '',
    gameModeActive: r.GameModeActive === 1,
    npiApplied: r.NpiApplied === 1,
    npiProfile: r.NpiProfile || 'BIG_CLAN_999FPS',
    bootPersist: true
  };
}

function runPsCmd(cmdStr, timeoutMs = 4000) {
  return new Promise((resolve) => {
    execFile(
      'powershell.exe',
      ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-Command', cmdStr],
      { timeout: timeoutMs, windowsHide: true },
      (err, stdout) => resolve({ ok: !err, stdout: String(stdout || '').trim() })
    );
  });
}

function runEngineFile(args, timeoutMs = 12000) {
  return new Promise((resolve) => {
    execFile(
      'powershell.exe',
      ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ENGINE_PS1, ...args],
      { timeout: timeoutMs, windowsHide: true },
      (err, stdout) => resolve({ ok: !err, stdout: String(stdout || '').trim() })
    );
  });
}

function getDefaultBuiltinProfiles(reg) {
  const liveSnap = buildSettingsSnapshot(reg);
  let crashChecks = 'mtu_ttl,cs2rate,netstack,tcp_ports,lte_qos,cplmouse,r14_zerobind,r14_lowlatsleep,cs2prio,sysresp,gamemode,dvr,r14_vidpreset,npi_bigclan,dns,ram,temp';
  try {
    if (fs.existsSync(CRASH_STATE_JSON)) {
      const cs = JSON.parse(fs.readFileSync(CRASH_STATE_JSON, 'utf8').replace(/^\uFEFF/, ''));
      if (cs && cs.customChecks) crashChecks = String(cs.customChecks);
      if (cs && cs.rate) liveSnap.ratePreset = normRateKey(cs.rate, liveSnap.ratePreset);
      if (cs && cs.videoPreset) liveSnap.videoPreset = String(cs.videoPreset).toUpperCase();
      if (cs && typeof cs.playerContrast === 'number') liveSnap.playerContrast = cs.playerContrast;
      if (cs && typeof cs.reflexMode === 'number') liveSnap.reflexMode = cs.reflexMode;
      if (cs && cs.ttl) liveSnap.customTtl = Number(cs.ttl) || liveSnap.customTtl;
      if (cs && cs.launchOptions) liveSnap.launchOptions = String(cs.launchOptions);
    }
  } catch (_) {}
  return [
    {
      id: 'PRO_STD',
      name: 'PRO STANDARD (999 Hz)',
      builtin: true,
      settings: {
        ratePreset: 'MID', gameModeRatePreset: 'LOW', gameModeAutoThrottle: true,
        targetFreq: 999, videoPreset: 'ULTIMATE', reflexMode: 2, playerContrast: 1, debugMode: 0,
        launchThreads: 12, customChecks: 'mtu_ttl,bgapps,vfx,wupause,hpet,dyntick,hyperv,svctrim,cs2prio,sysresp,gamemode,dvr,r14_vidpreset,r14_lowlatsleep,gpuprio,nv_lowlat,msi,hags,hib,usb,park,power,r14_zerobind,cplmouse,lte_qos,tcp_ports,netstack,cs2rate,npi_bigclan,dns,ram,temp'
      }
    },
    {
      id: 'GAMEMODE_LOW_RATE',
      name: 'GAMEMODE LOW THROTTLE (98304)',
      builtin: true,
      settings: {
        ratePreset: 'LOW', gameModeRatePreset: 'LOW', gameModeAutoThrottle: true,
        targetFreq: 999, videoPreset: 'LEETED', reflexMode: 2, playerContrast: 1, debugMode: 0,
        launchThreads: 12
      }
    },
    {
      id: 'LTE_PRO',
      name: 'LTE / HOTSPOT PRO (LOW 98304)',
      builtin: true,
      settings: {
        ratePreset: 'LOW', gameModeRatePreset: 'LOW', gameModeAutoThrottle: true,
        targetFreq: 999, videoPreset: 'LEETED', reflexMode: 2, playerContrast: 0, debugMode: 0,
        launchThreads: 12, customChecks: 'mtu_ttl,cs2rate,netstack,tcp_ports,lte_qos,cplmouse,r14_zerobind,r14_lowlatsleep,cs2prio,sysresp'
      }
    },
    {
      id: 'FPS_BOOST',
      name: 'MAX FPS BOOST (HIGH 524288)',
      builtin: true,
      settings: {
        ratePreset: 'HIGH', gameModeRatePreset: 'LOW', gameModeAutoThrottle: true,
        targetFreq: 999, videoPreset: 'BOOST', reflexMode: 2, playerContrast: 1, debugMode: 0,
        launchThreads: 12, customChecks: 'cplmouse,power,park,usb,hib,hags,msi,nv_lowlat,npi_bigclan,gpuprio,dvr,gamemode,sysresp,cs2prio,svctrim,bgapps,vfx,r14_zerobind,r14_lowlatsleep,r14_vidpreset'
      }
    },
    {
      id: 'SAFE_FACEIT',
      name: 'SAFE FACEIT / LAN (786432)',
      builtin: true,
      settings: {
        ratePreset: 'LAN', gameModeRatePreset: 'MID', gameModeAutoThrottle: false,
        targetFreq: 999, videoPreset: 'ULTIMATE', reflexMode: 2, playerContrast: 1, debugMode: 0,
        launchThreads: 12, customChecks: 'mtu_ttl,cs2rate,netstack,cplmouse,power,park,hags,nv_lowlat,dvr,cs2prio,r14_zerobind,r14_lowlatsleep'
      }
    },
    {
      id: 'USER_SAVED',
      name: 'MEIN PROFIL (Boot-Persist)',
      builtin: false,
      settings: { ...liveSnap, customChecks: liveSnap.customChecks || crashChecks }
    }
  ];
}

function loadSetupProfiles(reg) {
  let store = null;
  try {
    if (fs.existsSync(PROFILES_JSON)) {
      const parsed = JSON.parse(fs.readFileSync(PROFILES_JSON, 'utf8').replace(/^\uFEFF/, ''));
      if (parsed && Array.isArray(parsed.profiles)) store = parsed;
    }
  } catch (_) { store = null; }
  if (!store) {
    store = { version: VERSION, updatedAt: new Date().toISOString(), profiles: getDefaultBuiltinProfiles(reg) };
    saveSetupProfiles(store);
  }
  return store;
}

function saveSetupProfiles(store) {
  try {
    if (!fs.existsSync(USER_VAULT_DIR)) fs.mkdirSync(USER_VAULT_DIR, { recursive: true });
    store.updatedAt = new Date().toISOString();
    fs.writeFileSync(PROFILES_JSON, Buffer.from(JSON.stringify(store, null, 2), 'utf8'));
    return true;
  } catch (_) {
    return false;
  }
}

async function updateLiveSettings(payload) {
  const p = payload || {};
  if (p.resetDefaults === true) {
    await runEngineFile(['-Mode', 'reset_defaults'], 12000);
    try {
      if (fs.existsSync(USER_OPTIONS_CFG)) {
        let uTxt = fs.readFileSync(USER_OPTIONS_CFG, 'utf8').replace(/^\uFEFF/, '');
        uTxt = uTxt.replace(/^opt_debug_mode_[01]\s*$/m, 'opt_debug_mode_0');
        uTxt = uTxt.replace(/^opt_freq_mode_(?:999|143)\s*$/m, 'opt_freq_mode_999');
        uTxt = uTxt.replace(/^opt_video_preset_[0123]\s*$/m, 'opt_video_preset_3');
        uTxt = uTxt.replace(/^opt_kontrast_verdeckung_[01]\s*$/m, 'opt_kontrast_verdeckung_1');
        uTxt = uTxt.replace(/^opt_nvidia_reflex_[012]\s*$/m, 'opt_nvidia_reflex_2');
        fs.writeFileSync(USER_OPTIONS_CFG, Buffer.from(uTxt, 'utf8'));
      }
    } catch (_) {}
    REG_CACHE.ts = 0;
    const updatedReset = await readRegistrySnapshot(true);
    return { ok: true, resetDefaults: true, settings: buildSettingsSnapshot(updatedReset) };
  }

  const reg = await readRegistrySnapshot(true);
  const regCmds = ['if (-not (Test-Path "HKCU:\\Software\\LEETED\\Netcode")) { New-Item -Path "HKCU:\\Software\\LEETED\\Netcode" -Force | Out-Null }'];

  if (p.ratePreset) {
    const rp = normRateKey(p.ratePreset, '');
    if (rp) await runEngineFile(['-Mode', 'rate_live', '-Rate', rp], 10000);
  }
  if (p.gameModeRatePreset !== undefined) {
    const gmRp = normRateKey(p.gameModeRatePreset, 'LOW');
    regCmds.push(`Set-ItemProperty -Path "HKCU:\\Software\\LEETED\\Netcode" -Name "GameModeRatePreset" -Value "${gmRp}" -Force`);
    if (reg.GameModeActive === 1 && (p.gameModeAutoThrottle === undefined ? reg.GameModeAutoThrottle !== 0 : Boolean(p.gameModeAutoThrottle))) {
      await runEngineFile(['-Mode', 'rate_live', '-Rate', gmRp], 10000);
    }
  }
  if (typeof p.gameModeAutoThrottle === 'boolean') {
    regCmds.push(`Set-ItemProperty -Path "HKCU:\\Software\\LEETED\\Netcode" -Name "GameModeAutoThrottle" -Value ${p.gameModeAutoThrottle ? 1 : 0} -Type DWord -Force`);
  }
  if (p.activeProfile) {
    const safeProf = String(p.activeProfile).replace(/[^A-Za-z0-9_\-.]/g, '_').slice(0, 48);
    regCmds.push(`Set-ItemProperty -Path "HKCU:\\Software\\LEETED\\Netcode" -Name "ActiveCustomProfile" -Value "${safeProf}" -Force`);
  }
  if (typeof p.customChecks === 'string') {
    const safeChecks = p.customChecks.replace(/[^A-Za-z0-9_,]/g, '');
    regCmds.push(`Set-ItemProperty -Path "HKCU:\\Software\\LEETED\\Netcode" -Name "CustomSelectedChecks" -Value "${safeChecks}" -Force`);
  }

  const hasVideoOrLaunchPatch = (
    p.targetFreq !== undefined || p.videoPreset !== undefined || p.reflexMode !== undefined ||
    p.playerContrast !== undefined || p.debugMode !== undefined || p.resolution !== undefined ||
    p.displayMode !== undefined || p.launchOptions !== undefined || p.launchThreads !== undefined
  );

  if (hasVideoOrLaunchPatch) {
    const targetFreq = Number(p.targetFreq) === 143 ? 143 : (Number(p.targetFreq) === 999 ? 999 : (Number(reg.TargetFreq) === 143 ? 143 : 999));
    const allowedPresets = ['ULTIMATE', 'LEETED', 'STD', 'BOOST'];
    const videoPreset = allowedPresets.includes(String(p.videoPreset || '').toUpperCase())
      ? String(p.videoPreset).toUpperCase()
      : (reg.LockedVideoPreset || 'ULTIMATE');
    const reflexMode = [0, 1, 2].includes(Number(p.reflexMode))
      ? Number(p.reflexMode)
      : (typeof reg.ReflexMode === 'number' ? reg.ReflexMode : 2);
    const playerContrast = [0, 1].includes(Number(p.playerContrast))
      ? Number(p.playerContrast)
      : (typeof reg.PlayerContrast === 'number' ? reg.PlayerContrast : 1);
    const debugMode = [0, 1].includes(Number(p.debugMode))
      ? Number(p.debugMode)
      : (typeof reg.DebugMode === 'number' ? reg.DebugMode : 0);
    const threads = Number(p.launchThreads) > 0 ? Number(p.launchThreads) : (Number(reg.LaunchThreads) > 0 ? Number(reg.LaunchThreads) : 12);
    const baseLo = String(p.launchOptions || reg.LockedLaunchOptions || `-high -threads ${threads} -novid -freq ${targetFreq} +fps_max 999 +exec valve.rc`);
    let launchOptions = baseLo.replace(/-freq\s+\d+/, `-freq ${targetFreq}`).replace(/-threads\s+\d+/, `-threads ${threads}`);
    if (!/-freq\s+\d+/.test(launchOptions)) launchOptions = `-freq ${targetFreq} ${launchOptions}`;

    regCmds.push(`Set-ItemProperty -Path "HKCU:\\Software\\LEETED\\Netcode" -Name "DebugMode" -Value ${debugMode} -Type DWord -Force`);
    if (p.launchThreads) regCmds.push(`Set-ItemProperty -Path "HKCU:\\Software\\LEETED\\Netcode" -Name "LaunchThreads" -Value ${threads} -Type DWord -Force`);

    try {
      if (fs.existsSync(USER_OPTIONS_CFG)) {
        let uTxt = fs.readFileSync(USER_OPTIONS_CFG, 'utf8').replace(/^\uFEFF/, '');
        const vpIdx = { STD: 0, BOOST: 1, LEETED: 2, ULTIMATE: 3 }[videoPreset] ?? 3;
        uTxt = uTxt.replace(/^opt_debug_mode_[01]\s*$/m, `opt_debug_mode_${debugMode}`);
        uTxt = uTxt.replace(/^opt_freq_mode_(?:999|143)\s*$/m, `opt_freq_mode_${targetFreq}`);
        uTxt = uTxt.replace(/^opt_video_preset_[0123]\s*$/m, `opt_video_preset_${vpIdx}`);
        uTxt = uTxt.replace(/^opt_kontrast_verdeckung_[01]\s*$/m, `opt_kontrast_verdeckung_${playerContrast}`);
        uTxt = uTxt.replace(/^opt_nvidia_reflex_[012]\s*$/m, `opt_nvidia_reflex_${reflexMode}`);
        fs.writeFileSync(USER_OPTIONS_CFG, Buffer.from(uTxt, 'utf8'));
      }
    } catch (_) {}

    const psArgs = [
      '-Mode', 'video_launch_set',
      '-VideoPreset', videoPreset,
      '-TargetFreq', String(targetFreq),
      '-ReflexMode', String(reflexMode),
      '-PlayerContrast', String(playerContrast),
      '-LaunchOptions', launchOptions
    ];
    if (p.resolution) psArgs.push('-Resolution', String(p.resolution));
    if (p.displayMode) psArgs.push('-DisplayMode', String(p.displayMode));
    await runEngineFile(psArgs, 10000);
  }

  const nextExtraTick = p.cs2ExtraTick !== undefined ? p.cs2ExtraTick : p.extraTick;
  const nextKillRagdolls = p.cs2KillRagdolls !== undefined ? p.cs2KillRagdolls : p.killRagdolls;
  if (nextExtraTick !== undefined || nextKillRagdolls !== undefined) {
    const tickVal = [0, 1, 2].includes(Number(nextExtraTick))
      ? Number(nextExtraTick)
      : ([0, 1, 2].includes(Number(reg.Cs2ExtraTick)) ? Number(reg.Cs2ExtraTick) : 1);
    const ragVal = [0, 1].includes(Number(nextKillRagdolls))
      ? Number(nextKillRagdolls)
      : ([0, 1].includes(Number(reg.Cs2KillRagdolls)) ? Number(reg.Cs2KillRagdolls) : 1);
    regCmds.push(`Set-ItemProperty -Path "HKCU:\\Software\\LEETED\\Netcode" -Name "Cs2ExtraTick" -Value ${tickVal} -Type DWord -Force`);
    regCmds.push(`Set-ItemProperty -Path "HKCU:\\Software\\LEETED\\Netcode" -Name "Cs2KillRagdolls" -Value ${ragVal} -Type DWord -Force`);
    if (fs.existsSync(ENGINE_PS1)) {
      await runEngineFile(['-Mode', 'tick_ragdoll_set', '-ExtraTick', String(tickVal), '-KillRagdolls', String(ragVal)], 10000);
    }
    writeCfgOptionsMap({ opt_extra_tick: tickVal, opt_ragdolls_kills: ragVal });
  }

  if (regCmds.length > 1) await runPsCmd(regCmds.join('; '), 4000);
  REG_CACHE.ts = 0;
  const updated = await readRegistrySnapshot(true);
  return { ok: true, settings: buildSettingsSnapshot(updated) };
}

const DEFAULT_FEATURE_MAP = [
  {
    id: 'fire_attax',
    titleDe: '+ATTAX Schuss-Kettenbind & Post-Shot',
    titleEn: '+ATTAX Fire Chain & Post-Shot Crosshair',
    opt: 'opt_attax_chain',
    values: [0, 1],
    defaultVal: 1,
    descDe: '1 = NEU: +attack (Token #1) -> crosshair 0 -> ATTAX -> crosshair 1 (letztes Glied) | 0 = ALT: Direkt.',
    subfunctions: [
      { id: 'postshot_cross', titleDe: 'Post-Shot Crosshair (CSH8ze...) bis SPACE/Q/W', opt: 'opt_postshot_cross', values: [0, 1], defaultVal: 1 },
      { id: 'attax_boot', titleDe: 'ATTAX beim Spielstart aktiv', opt: 'opt_attax', values: [0, 1], defaultVal: 1 },
      { id: 'recoil_follow', titleDe: 'Crosshair Recoil-Follow beim Spray', opt: 'opt_recoil', values: [0, 1], defaultVal: 1 }
    ]
  },
  {
    id: 'space_move',
    titleDe: 'SPACE Movement, Sens 0.405 & Move-Crosshair',
    titleEn: 'SPACE Movement, Sens 0.405 & Move Crosshair',
    opt: 'opt_space_sens_0405',
    values: [0, 1],
    defaultVal: 1,
    descDe: '1 = NEU: Sens 0.405 strikt abhaengig von SPACE (Hold=0.405, Release=0.33) | 0 = ALT: 0.41.',
    subfunctions: [
      { id: 'space_cross', titleDe: 'SPACE Move-Crosshair (CSOBVA...)', opt: 'opt_sub_space_cross', values: [0, 1], defaultVal: 1 },
      { id: 'space_firstjump', titleDe: 'Erster Jump via SPACE blockieren (1=Wheel-Only, 0=SPACE+Wheel)', opt: 'opt_space_firstjump', values: [0, 1], defaultVal: 0 }
    ]
  },
  {
    id: 'knife_mode',
    titleDe: 'Messer-Kombi-Alias (ATTAX + Sens 0.21)',
    titleEn: 'Knife Combo Alias (ATTAX + Sens 0.21)',
    opt: 'opt_knife_attax_021',
    values: [0, 1],
    defaultVal: 1,
    descDe: '1 = NEU: Messer aktiviert Kombi-Alias r14_knife_attax_021 (ATTAX + 0.21) | 0 = ALT: Basis-Sens.',
    subfunctions: [
      { id: 'knife_sens', titleDe: 'Messer-Sens 0.21 aktiv', opt: 'opt_sub_knife_sens', values: [0, 1], defaultVal: 1 },
      { id: 'knife_cross', titleDe: 'ATTAX-Crosshair auf Messer aktiv', opt: 'opt_sub_knife_cross', values: [0, 1], defaultVal: 1 }
    ]
  },
  {
    id: 'e_utility',
    titleDe: 'Taste E Utility-Kette (Flash>Smoke / Decoy>Waffe)',
    titleEn: 'Key E Utility Chain (Flash>Smoke / Decoy>Weapon)',
    opt: 'opt_e_flash_decoy',
    values: [0, 1],
    defaultVal: 1,
    descDe: '1 = NEU: Halten=Flash (sonst Smoke), Loslassen=Decoy (sonst Hauptwaffe/Pistole) | 0 = ALT: C4>Decoy>Flash -> Smoke.',
    subfunctions: [
      { id: 'e_hold_flash', titleDe: 'E Halten: Flash > Smoke Prioritaet', opt: 'opt_sub_e_hold_flash', values: [0, 1], defaultVal: 1 },
      { id: 'e_rel_decoy', titleDe: 'E Loslassen: Decoy > Hauptwaffe > Pistole', opt: 'opt_sub_e_rel_decoy', values: [0, 1], defaultVal: 1 }
    ]
  },
  {
    id: 'net_tick_ragdolls',
    titleDe: 'Startoptionen Tick & Kill-Ragdolls (+ Win-Net Sync)',
    titleEn: 'Startup Tick & Kill Ragdolls (+ Win-Net Sync)',
    opt: 'opt_extra_tick',
    values: [0, 1, 2],
    defaultVal: 1,
    descDe: 'Tick=1 (Jitter-Guard Standard) schaltet Windows TCP/Throttling parallel um; 0=Direkt, 2=Packet-Loss.',
    subfunctions: [
      { id: 'kill_ragdolls', titleDe: 'Kill-Ragdolls Prediction (1=EIN Standard, 0=AUS)', opt: 'opt_ragdolls_kills', values: [0, 1], defaultVal: 1 },
      { id: 'player_contrast', titleDe: 'Spielerkontrast (1=EIN, 0=AUS)', opt: 'opt_kontrast_verdeckung', values: [0, 1], defaultVal: 1 }
    ]
  },
  {
    id: 'sneak_tactics',
    titleDe: 'Freihand-Schleichen, Graffiti & Hand-Wechsel',
    titleEn: 'Hands-Free Sneak, Graffiti & Hand Switch',
    opt: 'opt_alt_sneak_hold',
    values: [0, 1],
    defaultVal: 1,
    descDe: 'ALT+SHIFT & SPACE+2xSHIFT Freihand-Schleich-Toggle (Tiefe<=4) & Zusatz-Layer.',
    subfunctions: [
      { id: 'graffiti_g', titleDe: 'G Graffiti-Menue & SPACE+G Fast-Spray', opt: 'opt_g_graffiti', values: [0, 1], defaultVal: 1 },
      { id: 'alt_qe_hand', titleDe: 'ALT+Q / ALT+E Handwechsel-Guard', opt: 'opt_alt_qe_hand', values: [0, 1], defaultVal: 1 },
      { id: 'debug_console', titleDe: 'Debug Konsolen-Logs (0=Sauber, 1=Verbose)', opt: 'opt_debug_mode', values: [0, 1], defaultVal: 0 }
    ]
  }
];

function loadFeatureMapSchema() {
  const candidates = [
    path.join(__dirname, '..', 'renderer', 'feature-map.json'),
    'C:\\DEVKiTZ\\01_PROJECTS\\LEETED_R14_STAGING\\app\\renderer\\feature-map.json'
  ];
  for (const fp of candidates) {
    try {
      if (fs.existsSync(fp)) {
        const parsed = JSON.parse(fs.readFileSync(fp, 'utf8').replace(/^\uFEFF/, ''));
        if (Array.isArray(parsed)) return parsed;
        if (parsed && Array.isArray(parsed.features)) return parsed.features;
      }
    } catch (_) {}
  }
  return DEFAULT_FEATURE_MAP;
}

function readCfgOptionsMap() {
  const srcFile = fs.existsSync(STAGING_USER_OPTIONS_CFG)
    ? STAGING_USER_OPTIONS_CFG
    : (fs.existsSync(USER_OPTIONS_CFG) ? USER_OPTIONS_CFG : null);
  const opts = {};
  if (srcFile) {
    try {
      const lines = fs.readFileSync(srcFile, 'utf8').replace(/^\uFEFF/, '').split(/\r?\n/);
      for (const raw of lines) {
        const ln = raw.trim();
        if (!ln || ln.startsWith('//')) continue;
        const m = ln.match(/^(opt_[a-z0-9_]+?)_([0-9]+|new|old)$/i);
        if (m) {
          const val = /^\d+$/.test(m[2]) ? Number(m[2]) : m[2];
          opts[m[1]] = val;
        }
      }
    } catch (_) {}
  }
  for (const grp of DEFAULT_FEATURE_MAP) {
    if (opts[grp.opt] === undefined) opts[grp.opt] = grp.defaultVal;
    for (const sf of grp.subfunctions || []) {
      if (opts[sf.opt] === undefined) opts[sf.opt] = sf.defaultVal;
    }
  }
  return { options: opts, featureMap: loadFeatureMapSchema(), sourceFile: srcFile };
}

function writeCfgOptionsMap(updates) {
  if (!updates || typeof updates !== 'object') return { ok: false, updatedCount: 0 };
  const cleanEntries = Object.entries(updates).filter(([k, v]) => /^opt_[a-z0-9_]+$/i.test(k) && /^[0-9a-z]+$/i.test(String(v)));
  if (!cleanEntries.length) return { ok: true, updatedCount: 0 };
  const targets = [STAGING_USER_OPTIONS_CFG, USER_OPTIONS_CFG].filter((p, idx, arr) => p && arr.indexOf(p) === idx && fs.existsSync(p));
  let updatedCount = 0;
  for (const fp of targets) {
    try {
      let txt = fs.readFileSync(fp, 'utf8').replace(/^\uFEFF/, '');
      for (const [optPrefix, val] of cleanEntries) {
        const rx = new RegExp(`^${optPrefix}_(?:[0-9]+|new|old)\\s*$`, 'm');
        if (rx.test(txt)) {
          txt = txt.replace(rx, `${optPrefix}_${val}`);
          updatedCount++;
        } else {
          txt = txt.replace(/\s*$/, `\n//#info (${optPrefix}_${val} | Gesetzt ueber LEETED Funktions-Menue)\n${optPrefix}_${val}\n`);
          updatedCount++;
        }
      }
      fs.writeFileSync(fp, Buffer.from(txt, 'utf8'));
    } catch (_) {}
  }
  return { ok: true, updatedCount, targets };
}

function dirSizeBytes(dirPath) {
  let total = 0;
  try {
    if (!fs.existsSync(dirPath)) return 0;
    for (const ent of fs.readdirSync(dirPath, { withFileTypes: true })) {
      const full = path.join(dirPath, ent.name);
      if (ent.isDirectory()) total += dirSizeBytes(full);
      else if (ent.isFile()) total += fs.statSync(full).size;
    }
  } catch (_) {}
  return total;
}

function inspectBackupsVault() {
  const root = BACKUPS_ROOT_DIR;
  const snapRoot = path.join(root, 'Snapshots');
  const snapshots = [];
  const mouseFixes = [];
  try {
    if (fs.existsSync(snapRoot)) {
      for (const ent of fs.readdirSync(snapRoot, { withFileTypes: true })) {
        if (ent.isDirectory()) {
          const sp = path.join(snapRoot, ent.name);
          const st = fs.statSync(sp);
          snapshots.push({
            id: ent.name,
            path: sp,
            createdAt: st.mtime.toISOString(),
            sizeMb: Math.round((dirSizeBytes(sp) / (1024 * 1024)) * 100) / 100
          });
        }
      }
    }
    if (fs.existsSync(root)) {
      for (const ent of fs.readdirSync(root, { withFileTypes: true })) {
        if (ent.isDirectory() && ent.name.startsWith('MouseFix_')) {
          mouseFixes.push({
            name: ent.name.slice('MouseFix_'.length),
            dir: path.join(root, ent.name),
            applyBat: path.join(root, ent.name, `Apply_${ent.name.slice('MouseFix_'.length)}.bat`)
          });
        }
      }
    }
  } catch (_) {}
  snapshots.sort((a, b) => b.id.localeCompare(a.id));
  const restoreBat = [
    path.join(root, 'RESTORE', 'RESTORE_ALL.bat'),
    path.join(root, 'LATEST', 'RESTORE', 'RESTORE_ALL.bat')
  ].find((p) => fs.existsSync(p)) || path.join(root, 'RESTORE', 'RESTORE_ALL.bat');
  const batTool = path.join(root, 'GameFeeling_Backup_Restore.bat');
  return {
    ok: true,
    baseDir: root,
    exists: fs.existsSync(root),
    snapshotCount: snapshots.length,
    latestSnapshot: snapshots[0] ? snapshots[0].id : (fs.existsSync(path.join(root, 'LATEST')) ? 'LATEST' : null),
    lastBackupStamp: snapshots[0] ? snapshots[0].createdAt : null,
    totalSizeMb: Math.round((dirSizeBytes(root) / (1024 * 1024)) * 100) / 100,
    snapshots: snapshots.slice(0, 15),
    mouseFixes,
    restoreBatPath: restoreBat,
    restoreBatExists: fs.existsSync(restoreBat),
    batToolPath: batTool,
    batToolExists: fs.existsSync(batTool)
  };
}

function runBackupScriptAction(body) {
  const act = String((body && body.action) || 'backup_fast').toLowerCase();
  if (act === 'open_dir') {
    try {
      if (!fs.existsSync(BACKUPS_ROOT_DIR)) fs.mkdirSync(BACKUPS_ROOT_DIR, { recursive: true });
      spawn('explorer.exe', [BACKUPS_ROOT_DIR], { detached: true, stdio: 'ignore', windowsHide: false }).unref();
      return Promise.resolve({ ok: true, action: act, opened: BACKUPS_ROOT_DIR, vault: inspectBackupsVault() });
    } catch (e) {
      return Promise.resolve({ ok: false, error: e.message });
    }
  }
  if (!fs.existsSync(BACKUP_PS1)) {
    return Promise.resolve({ ok: false, error: 'LEETED_Backup.ps1 not ready yet', vault: inspectBackupsVault() });
  }
  const modeMap = {
    list: ['list'],
    backup_fast: ['backup_fast'],
    all_fast: ['backup_fast'],
    net: ['backup_area', 'Netcode'],
    mouse: ['backup_area', 'Mouse'],
    game: ['backup_area', 'GameFeeling'],
    cs2: ['backup_area', 'CS2_CFG'],
    reg: ['backup_area', 'Registry'],
    all: ['backup_area', 'Registry,Netcode,Mouse,GameFeeling,CS2_CFG'],
    mousefix: ['mousefix'],
    gen_restore: ['gen_restore']
  };
  const mapped = modeMap[act] || ['backup_fast'];
  const args = ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', BACKUP_PS1, '-Mode', mapped[0]];
  if (mapped[1]) args.push('-Areas', mapped[1]);
  else if (body && body.areas) args.push('-Areas', String(body.areas).replace(/[^A-Za-z0-9_,]/g, ''));
  if (act === 'mousefix') {
    const cleanFix = String((body && body.fixName) || 'LEETED_1to1').replace(/[^A-Za-z0-9_\-]/g, '_').slice(0, 32) || 'LEETED_1to1';
    args.push('-FixName', cleanFix);
  }
  return new Promise((resolve) => {
    execFile('powershell.exe', args, { timeout: 60000, windowsHide: true }, (err, stdout, stderr) => {
      let parsed = null;
      const lines = String(stdout || '').trim().split(/\r?\n/).filter(Boolean);
      for (let i = lines.length - 1; i >= 0; i--) {
        try { parsed = JSON.parse(lines[i]); break; } catch (_) {}
      }
      resolve({
        ok: !err,
        action: act,
        result: parsed,
        stderr: String(stderr || '').trim() || undefined,
        vault: inspectBackupsVault()
      });
    });
  });
}

let SYSINFO_CACHE = { ts: 0, data: null };
async function getRichSysInfoSnapshot(forceFresh) {
  const now = Date.now();
  if (!forceFresh && SYSINFO_CACHE.data && now - SYSINFO_CACHE.ts < 5000) {
    return SYSINFO_CACHE.data;
  }
  const reg = await readRegistrySnapshot(forceFresh);
  const snap = buildSettingsSnapshot(reg);
  const vault = inspectBackupsVault();
  const cpus = os.cpus() || [];
  const base = {
    cpu: cpus[0] ? cpus[0].model.trim() : 'Intel Core Processor',
    threads: cpus.length || 12,
    cpuClockMhz: cpus[0] ? cpus[0].speed : 4700,
    ram: Math.round(os.totalmem() / (1024 ** 3)),
    ramFreeGb: Math.round((os.freemem() / (1024 ** 3)) * 10) / 10,
    uptimeHours: Math.round((os.uptime() / 3600) * 10) / 10,
    os: 'Windows 10/11 Pro x64',
    build: os.release(),
    localIpv4: getLanIp(),
    afdWindowBytes: snap.afdWindowBytes,
    cs2ExtraTick: snap.cs2ExtraTick,
    cs2KillRagdolls: snap.cs2KillRagdolls,
    winNetTickProfile: snap.winNetTickProfile,
    activeProfile: snap.activeProfile,
    bootPersist: snap.bootPersist,
    lastBackupStamp: vault.lastBackupStamp || 'Bereit',
    backupCount: vault.snapshotCount,
    backupsDir: vault.baseDir
  };
  if (fs.existsSync(ENGINE_PS1)) {
    const r = await runEngineFile(['-Mode', 'sysinfo'], 8000);
    if (r.ok && r.stdout) {
      const lines = r.stdout.split(/\r?\n/).filter(Boolean);
      for (const ln of lines) {
        try {
          const obj = JSON.parse(ln);
          if (obj && obj.type === 'sysinfo') {
            Object.assign(base, obj);
          }
        } catch (_) {}
      }
    }
  }
  SYSINFO_CACHE = { ts: Date.now(), data: base };
  return base;
}

function runStandaloneAction(action, payload) {
  if (action === 'teamspeak') {
    spawn('powershell.exe', ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ENGINE_PS1, '-Mode', 'teamspeak_action'], { detached: true, stdio: 'ignore', windowsHide: true }).unref();
    return { ok: true, msg: 'TeamSpeak action triggered' };
  }
  if (action === 'server_picker') {
    if (fs.existsSync(SERVER_PICKER_EXE)) {
      spawn(SERVER_PICKER_EXE, [], { detached: true, stdio: 'ignore' }).unref();
      return { ok: true, msg: 'CS2ServerPicker launched' };
    }
    return { ok: false, msg: 'CS2ServerPicker.exe not found' };
  }
  if (action === 'cs2_clean') {
    spawn('powershell.exe', ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', CLEAN_START_PS1], { detached: true, stdio: 'ignore' }).unref();
    return { ok: true, msg: 'Clean & CS2 Start (730) launched' };
  }
  if (action === 'npi_open') {
    spawn('powershell.exe', ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ENGINE_PS1, '-Mode', 'npi_open'], { detached: true, stdio: 'ignore', windowsHide: true }).unref();
    return { ok: true, msg: 'NVIDIA Profile Inspector (BIG Clan / 999 FPS) opened' };
  }
  if (action === 'npi_apply') {
    spawn('powershell.exe', ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ENGINE_PS1, '-Mode', 'npi_apply'], { detached: true, stdio: 'ignore', windowsHide: true }).unref();
    return { ok: true, msg: 'NVIDIA Profile Inspector BIG Clan / 999 FPS profile applied' };
  }
  if (action === 'gamemode') {
    if (payload && payload.active && payload.withCs2 && fs.existsSync(CLEAN_START_PS1)) {
      spawn('powershell.exe', ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', CLEAN_START_PS1, '-GameMode'], { detached: true, stdio: 'ignore' }).unref();
      return { ok: true, msg: 'GAME MODE + CS2 (App 730) clean launch started' };
    }
    const mode = payload && payload.active ? 'gamemode_on' : 'gamemode_off';
    spawn('powershell.exe', ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ENGINE_PS1, '-Mode', mode], { detached: true, stdio: 'ignore', windowsHide: true }).unref();
    return { ok: true, msg: `Engine ${mode} triggered` };
  }
  if (action === 'discord_pip') {
    spawn('cmd.exe', ['/c', 'start', '', 'https://discord.com/app'], { detached: true, stdio: 'ignore', windowsHide: true }).unref();
    return { ok: true, msg: 'Discord opened in default handler (use Electron app for always-on-top PiP)' };
  }
  return { ok: false, msg: 'Unknown standalone action' };
}

function sendJson(res, code, data) {
  res.writeHead(code, {
    'Content-Type': 'application/json; charset=utf-8',
    'Cache-Control': 'no-store',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type'
  });
  res.end(JSON.stringify(data));
}

function parseJsonBody(req) {
  return new Promise((resolve) => {
    const chunks = [];
    let size = 0;
    req.on('data', (c) => {
      size += c.length;
      if (size <= 1048576) chunks.push(c);
    });
    req.on('end', () => {
      try {
        const raw = Buffer.concat(chunks).toString('utf8').trim();
        resolve(raw ? JSON.parse(raw) : {});
      } catch (_) {
        resolve({});
      }
    });
  });
}

function mimeFor(filePath) {
  const ext = path.extname(filePath).toLowerCase();
  if (ext === '.html') return 'text/html; charset=utf-8';
  if (ext === '.js') return 'application/javascript; charset=utf-8';
  if (ext === '.css') return 'text/css; charset=utf-8';
  if (ext === '.json') return 'application/json; charset=utf-8';
  if (ext === '.svg') return 'image/svg+xml';
  if (ext === '.png') return 'image/png';
  return 'application/octet-stream';
}

function resolveStaticFile(webRoot, pathname) {
  const cleanRel = pathname === '/' ? 'index.html' : decodeURIComponent(pathname).replace(/^\/+/, '');
  if (cleanRel.includes('..')) return null;
  const primary = path.join(webRoot, cleanRel);
  if (fs.existsSync(primary) && fs.statSync(primary).isFile()) return primary;
  if (cleanRel === 'taktik.html') {
    const cs2Taktik = path.join(CSGO_CFG_DIR, 'taktik.html');
    if (fs.existsSync(cs2Taktik)) return cs2Taktik;
  }
  const rendererFallback = path.join(__dirname, '..', 'renderer', cleanRel);
  if (fs.existsSync(rendererFallback) && fs.statSync(rendererFallback).isFile()) return rendererFallback;
  const fallback = path.join(__dirname, cleanRel);
  if (fs.existsSync(fallback) && fs.statSync(fallback).isFile()) return fallback;
  return null;
}

function startServer(opts = {}) {
  const webRoot = opts.webRoot && fs.existsSync(opts.webRoot)
    ? opts.webRoot
    : (fs.existsSync('C:\\DEVKiTZ\\01_PROJECTS\\LEETERM_WEB_TM') ? 'C:\\DEVKiTZ\\01_PROJECTS\\LEETERM_WEB_TM' : __dirname);
  const port = opts.port || PORT;

  return new Promise((resolve) => {
    const server = http.createServer(async (req, res) => {
      const reqUrl = new URL(req.url || '/', `http://127.0.0.1:${port}`);
      const pathname = reqUrl.pathname;

      if (req.method === 'OPTIONS') {
        return sendJson(res, 200, { ok: true });
      }

      if (pathname === '/api/status' && req.method === 'GET') {
        const reg = await readRegistrySnapshot(reqUrl.searchParams.get('fresh') === '1');
        const lanIp = getLanIp();
        const snap = buildSettingsSnapshot(reg);
        return sendJson(res, 200, {
          ok: true,
          brand: `${BRAND_LOGO} · LEETERM[WEB]™*`,
          logo: BRAND_LOGO,
          version: VERSION,
          releaseTarget: RELEASE_TARGET,
          port,
          loopback: isLoopback(req),
          cwd: sessionCwd,
          urls: {
            local: `http://127.0.0.1:${port}`,
            lan: `http://${lanIp}:${port}`,
            taktik: `http://${lanIp}:${port}/taktik.html`,
            gamemode: `http://${lanIp}:${port}/gamemode.html`,
            github: 'https://github.com/7IKED/LEETERM-WEB-TM',
            r14Repo: 'https://github.com/7IKED/LEETED-R14-PRO',
            brandRepo: 'https://github.com/7IKED/LEETED-BRAND-SUITE'
          },
          settings: snap,
          catalogCount: DUCKDB_CATALOG.length,
          timestamp: new Date().toISOString()
        });
      }

      if (pathname === '/api/profiles' && req.method === 'GET') {
        const reg = await readRegistrySnapshot(false);
        const store = loadSetupProfiles(reg);
        return sendJson(res, 200, {
          ok: true,
          activeProfile: reg.ActiveCustomProfile || 'PRO_STD',
          profiles: store.profiles,
          updatedAt: store.updatedAt
        });
      }

      if (pathname === '/api/profiles' && req.method === 'POST') {
        if (!isLoopback(req)) {
          return sendJson(res, 403, { ok: false, error: 'Loopback only (127.0.0.1 / ::1)' });
        }
        const body = await parseJsonBody(req);
        const act = String(body.action || 'save').toLowerCase();
        const reg = await readRegistrySnapshot(true);
        const store = loadSetupProfiles(reg);

        if (act === 'delete') {
          const id = String(body.id || '');
          const idx = store.profiles.findIndex((p) => p.id === id);
          if (idx >= 0 && !store.profiles[idx].builtin) {
            store.profiles.splice(idx, 1);
            saveSetupProfiles(store);
          }
          return sendJson(res, 200, { ok: true, activeProfile: reg.ActiveCustomProfile || 'PRO_STD', profiles: store.profiles });
        }

        if (act === 'apply') {
          const id = String(body.id || '');
          const found = store.profiles.find((p) => p.id === id);
          if (!found) {
            return sendJson(res, 404, { ok: false, error: `Profile '${id}' not found` });
          }
          const appliedRes = await updateLiveSettings({ ...(found.settings || {}), activeProfile: found.id });
          return sendJson(res, 200, {
            ok: true,
            activeProfile: found.id,
            applied: found.name,
            settings: appliedRes.settings,
            profiles: store.profiles
          });
        }

        const liveNow = buildSettingsSnapshot(reg);
        const cleanName = String(body.name || 'Mein Setup Profil').trim().slice(0, 48) || 'Mein Setup Profil';
        const rawId = body.id ? String(body.id) : `USR_${cleanName.toUpperCase().replace(/[^A-Z0-9]+/g, '_').replace(/^_|_$/g, '').slice(0, 24) || Date.now()}`;
        const profId = rawId.replace(/[^A-Za-z0-9_\-.]/g, '_');
        const nextSettings = { ...liveNow, ...(body.settings || {}), activeProfile: profId };
        const entry = {
          id: profId,
          name: cleanName,
          builtin: Boolean(store.profiles.find((p) => p.id === profId && p.builtin)),
          updatedAt: new Date().toISOString(),
          settings: nextSettings
        };
        const idx = store.profiles.findIndex((p) => p.id === profId);
        if (idx >= 0) store.profiles[idx] = entry;
        else store.profiles.push(entry);
        saveSetupProfiles(store);
        await updateLiveSettings({ activeProfile: profId, customChecks: nextSettings.customChecks });
        return sendJson(res, 200, { ok: true, activeProfile: profId, profile: entry, profiles: store.profiles });
      }

      if (pathname === '/api/duckdb' && req.method === 'GET') {
        const t0 = performance.now();
        const q = reqUrl.searchParams.get('q') || '';
        const rows = queryDuckCatalog(q);
        const elapsedMs = Math.round((performance.now() - t0) * 100) / 100;
        return sendJson(res, 200, {
          ok: true,
          engine: 'DuckDB-Columnar/LEETERM',
          query: q,
          elapsedMs,
          count: rows.length,
          rows
        });
      }

      if (pathname === '/api/cmd' && req.method === 'POST') {
        if (!isLoopback(req)) {
          return sendJson(res, 403, { ok: false, error: 'Loopback only (127.0.0.1 / ::1): Lokale cmd.exe ist aus Sicherheitsgruenden fuer LAN gesperrt.' });
        }
        const body = await parseJsonBody(req);
        if (body.cmd === '__stress_test__') {
          const r = await executeLocalCmd(`powershell.exe -NoProfile -ExecutionPolicy Bypass -File "${STRESS_TEST_PS1}"`);
          return sendJson(res, 200, r);
        }
        const r = await executeLocalCmd(body.cmd || '');
        return sendJson(res, 200, r);
      }

      if (pathname === '/api/open-cmd' && req.method === 'POST') {
        if (!isLoopback(req)) {
          return sendJson(res, 403, { ok: false, error: 'Loopback only (127.0.0.1 / ::1)' });
        }
        return sendJson(res, 200, openNativeCmdWindow());
      }

      if (pathname === '/api/settings' && req.method === 'POST') {
        if (!isLoopback(req)) {
          return sendJson(res, 403, { ok: false, error: 'Loopback only (127.0.0.1 / ::1)' });
        }
        const body = await parseJsonBody(req);
        const r = await updateLiveSettings(body);
        return sendJson(res, 200, r);
      }

      if (pathname === '/api/launch' && req.method === 'POST') {
        const body = await parseJsonBody(req);
        const target = String(body.target || '');
        if (typeof opts.onAction === 'function') {
          const r = await Promise.resolve(opts.onAction(target, body));
          return sendJson(res, 200, { ok: true, delegated: true, target, result: r || null });
        }
        const r = runStandaloneAction(target, body);
        return sendJson(res, r.ok ? 200 : 400, { ...r, target });
      }

      if (pathname === '/api/gamemode' && req.method === 'POST') {
        const body = await parseJsonBody(req);
        const active = Boolean(body.active);
        if (typeof opts.onAction === 'function') {
          const r = await Promise.resolve(opts.onAction('gamemode', { active, withCs2: Boolean(body.withCs2) }));
          return sendJson(res, 200, { ok: true, delegated: true, active, result: r || null });
        }
        const r = runStandaloneAction('gamemode', { active, withCs2: Boolean(body.withCs2) });
        return sendJson(res, 200, { ...r, active });
      }

      if (pathname === '/api/sysinfo' && req.method === 'GET') {
        const info = await getRichSysInfoSnapshot(reqUrl.searchParams.get('fresh') === '1');
        return sendJson(res, 200, { ok: true, sysinfo: info });
      }

      if (pathname === '/api/backups' && req.method === 'GET') {
        return sendJson(res, 200, inspectBackupsVault());
      }

      if (pathname === '/api/backups' && req.method === 'POST') {
        if (!isLoopback(req)) {
          return sendJson(res, 403, { ok: false, error: 'Loopback only (127.0.0.1 / ::1)' });
        }
        const body = await parseJsonBody(req);
        const r = await runBackupScriptAction(body);
        return sendJson(res, r.ok ? 200 : 500, r);
      }

      if (pathname === '/api/cfg-options' && req.method === 'GET') {
        const st = readCfgOptionsMap();
        return sendJson(res, 200, { ok: true, ...st });
      }

      if (pathname === '/api/cfg-options' && req.method === 'POST') {
        if (!isLoopback(req)) {
          return sendJson(res, 403, { ok: false, error: 'Loopback only (127.0.0.1 / ::1)' });
        }
        const body = await parseJsonBody(req);
        let patch = (body && typeof body.options === 'object' && body.options) ? { ...body.options } : {};
        if (body && body.preset === 'new') {
          patch = {
            ...patch,
            opt_preset_v008: 'new',
            opt_attax_chain: 1,
            opt_postshot_cross: 1,
            opt_space_sens_0405: 1,
            opt_sub_space_cross: 1,
            opt_knife_attax_021: 1,
            opt_sub_knife_sens: 1,
            opt_sub_knife_cross: 1,
            opt_e_flash_decoy: 1,
            opt_sub_e_hold_flash: 1,
            opt_sub_e_rel_decoy: 1,
            opt_extra_tick: 1,
            opt_ragdolls_kills: 1
          };
        } else if (body && body.preset === 'old') {
          patch = {
            ...patch,
            opt_attax_chain: 0,
            opt_postshot_cross: 0,
            opt_space_sens_0405: 0,
            opt_sub_space_cross: 0,
            opt_knife_attax_021: 0,
            opt_sub_knife_sens: 0,
            opt_sub_knife_cross: 0,
            opt_e_flash_decoy: 0,
            opt_sub_e_hold_flash: 0,
            opt_sub_e_rel_decoy: 0
          };
        }
        const wRes = writeCfgOptionsMap(patch);
        if (patch.opt_extra_tick !== undefined || patch.opt_ragdolls_kills !== undefined) {
          await updateLiveSettings({
            cs2ExtraTick: patch.opt_extra_tick,
            cs2KillRagdolls: patch.opt_ragdolls_kills
          });
        }
        const st = readCfgOptionsMap();
        return sendJson(res, 200, { ok: true, writeResult: wRes, ...st });
      }

      if (pathname === '/favicon.ico' && req.method === 'GET') {
        res.writeHead(200, { 'Content-Type': 'image/svg+xml', 'Cache-Control': 'max-age=86400', 'Access-Control-Allow-Origin': '*' });
        return res.end('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><path d="M32 3 57 17.5v29L32 61 7 46.5v-29z" fill="#060608" stroke="#fa1e4e" stroke-width="3"/><path d="M24 19v26h17" fill="none" stroke="#fa1e4e" stroke-width="6"/></svg>');
      }

      const filePath = resolveStaticFile(webRoot, pathname);
      if (!filePath) {
        res.writeHead(404, {
          'Content-Type': 'text/plain; charset=utf-8',
          'Access-Control-Allow-Origin': '*',
          'Cache-Control': 'no-store'
        });
        return res.end(`${BRAND_LOGO} · LEETERM[WEB]™* · 404 Not Found`);
      }
      fs.readFile(filePath, (err, buf) => {
        if (err) {
          res.writeHead(500, { 'Content-Type': 'text/plain; charset=utf-8' });
          return res.end('Internal Server Error');
        }
        res.writeHead(200, {
          'Content-Type': mimeFor(filePath),
          'Cache-Control': 'no-store'
        });
        res.end(buf);
      });
    });

    server.once('error', (err) => {
      if (err && err.code === 'EADDRINUSE') {
        resolve({ server: null, alreadyRunning: true, port });
      } else {
        resolve({ server: null, error: err ? err.message : 'listen error', port });
      }
    });

    server.listen(port, HOST, () => {
      resolve({ server, alreadyRunning: false, port });
    });
  });
}

if (require.main === module) {
  startServer();
}

module.exports = { startServer, PORT, VERSION, BRAND_LOGO, DUCKDB_CATALOG };
