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
const VERSION = 'v1.33.7.014[beta]';
const RELEASE_TARGET = 'v1.33.7.014[beta] · R14-GOLD-2026-12-12';
const autoUpdater = require('./leeted-autoupdate');
const leetedPaths = require('./leeted-paths');

const WXR_ROOT_DIR = leetedPaths.resolveWxrRoot();
const CSGO_CFG_DIR = leetedPaths.resolveCsgoCfgDir();
const USER_OPTIONS_CFG = path.join(CSGO_CFG_DIR, 'user', 'user_options.cfg');
const STAGING_CFG_DIR = 'C:\\DEVKiTZ\\01_PROJECTS\\LEETED_R14_STAGING\\cfg';
const HAS_STAGING_CFG = fs.existsSync(STAGING_CFG_DIR);
const STAGING_USER_OPTIONS_CFG = path.join(STAGING_CFG_DIR, 'user', 'user_options.cfg');
const STAGING_START_CROSS_CFG = path.join(STAGING_CFG_DIR, 'user', 'user_start_crosshairs.cfg');
const LIVE_START_CROSS_CFG = path.join(CSGO_CFG_DIR, 'user', 'user_start_crosshairs.cfg');
const STAGING_ALT_CROSS_CFG = path.join(STAGING_CFG_DIR, 'user', 'user_alt_crosshairs.cfg');
const LIVE_ALT_CROSS_CFG = path.join(CSGO_CFG_DIR, 'user', 'user_alt_crosshairs.cfg');
const STAGING_SENS_STAGES_CFG = path.join(STAGING_CFG_DIR, 'user', 'user_sens_stages.cfg');
const LIVE_SENS_STAGES_CFG = path.join(CSGO_CFG_DIR, 'user', 'user_sens_stages.cfg');
const STAGING_TABLET_LIVE_CFG = path.join(STAGING_CFG_DIR, 'user', 'user_tablet_live.cfg');
const LIVE_TABLET_LIVE_CFG = path.join(CSGO_CFG_DIR, 'user', 'user_tablet_live.cfg');
const STAGING_DASHBOARD_LOCK_CFG = path.join(STAGING_CFG_DIR, 'leeted', 'R14_DASHBOARD_LOCK.cfg');
const LIVE_DASHBOARD_LOCK_CFG = path.join(CSGO_CFG_DIR, 'leeted', 'R14_DASHBOARD_LOCK.cfg');
const HOME_DIR = os.homedir();
const ENGINE_PS1 = [
  path.join(__dirname, 'LEETED_Engine.ps1'),
  'C:\\DEVKiTZ\\01_PROJECTS\\LEETED_R14_STAGING\\app\\scripts\\LEETED_Engine.ps1',
  'C:\\DEVKiTZ\\01_PROJECTS\\leeted-setup-v1.33.7.77\\scripts\\LEETED_Engine.ps1',
  path.join(HOME_DIR, 'Desktop', 'LEETED_Setup_v1.33.7.77', 'resources', 'app', 'scripts', 'LEETED_Engine.ps1')
].find((p) => fs.existsSync(p)) || path.join(__dirname, 'LEETED_Engine.ps1');
const BACKUP_PS1 = [
  path.join(__dirname, 'LEETED_Backup.ps1'),
  'C:\\DEVKiTZ\\01_PROJECTS\\LEETED_R14_STAGING\\app\\scripts\\LEETED_Backup.ps1',
  'C:\\DEVKiTZ\\01_PROJECTS\\leeted-setup-v1.33.7.77\\scripts\\LEETED_Backup.ps1'
].find((p) => fs.existsSync(p)) || path.join(__dirname, 'LEETED_Backup.ps1');
const BACKUPS_ROOT_DIR = path.join(HOME_DIR, 'Documents', 'LEETED_BACKUPS');
const CLEAN_START_PS1 = [
  path.join(__dirname, 'dkz-cs2-clean-start.ps1'),
  path.join(WXR_ROOT_DIR, 'scripts', 'dkz-cs2-clean-start.ps1'),
  'C:\\DEVKiTZ\\04_SYSTEM\\startup\\dkz-cs2-clean-start.ps1',
  'C:\\DEVKiTZ\\01_PROJECTS\\LEETED_R14_STAGING\\startup\\dkz-cs2-clean-start.ps1'
].find((p) => fs.existsSync(p)) || path.join(WXR_ROOT_DIR, 'scripts', 'dkz-cs2-clean-start.ps1');
const STRESS_TEST_PS1 = 'C:\\DEVKiTZ\\01_PROJECTS\\LEETED_R14_STAGING\\STRESS_TEST_R14_CFG.ps1';
const SERVER_PICKER_EXE = [
  path.join(WXR_ROOT_DIR, 'tools', 'leeted-v1.01.1_18', 'LEETED-ServerPicker-Smart-v1.01.1_18.exe'),
  path.join(WXR_ROOT_DIR, 'tools', 'leeted-v1.01.1_18', 'LEETED-ServerPicker-v1.01.1_18.exe'),
  path.join(HOME_DIR, 'Downloads', 'LEETED-ServerPicker-Smart-v1.01.1_18.exe'),
  path.join(HOME_DIR, 'Desktop', 'CS2-ProGaming-Optimizer', 'assets', 'CS2ServerPicker.exe')
].find((p) => fs.existsSync(p)) || path.join(WXR_ROOT_DIR, 'tools', 'leeted-v1.01.1_18', 'LEETED-ServerPicker-Smart-v1.01.1_18.exe');
const HANDBOOKS_DIRS = [
  path.join(WXR_ROOT_DIR, 'handbooks'),
  path.join(__dirname, '..', 'handbooks'),
  'C:\\DEVKiTZ\\01_PROJECTS\\LEETED_R14_STAGING\\docs'
];
const USER_VAULT_DIR = leetedPaths.resolveUserVaultDir();
const PROFILES_JSON = path.join(USER_VAULT_DIR, 'SETUP_PROFILES.json');
const CRASH_STATE_JSON = path.join(USER_VAULT_DIR, 'CRASH_SAFE_SESSION_STATE.json');
const START_CROSSHAIRS_JSON = path.join(USER_VAULT_DIR, 'START_CROSSHAIRS_5SLOT.json');
const START_SENS_STAGES_JSON = path.join(USER_VAULT_DIR, 'START_SENS_STAGES.json');
const SERVER_PICKER_JSON = path.join(USER_VAULT_DIR, 'SERVER_PICKER_STATE.json');
const ADAPTIVE_3X_JSON = path.join(USER_VAULT_DIR, 'ADAPTIVE_3X_STATE.json');
const DEVKITZ_ROOT_DIR = 'C:\\DEVKiTZ';

const RATE_PRESETS = {
  LOW: { val: 98304, winBuf: 32768, label: 'LOW · 98304 (32KB Raw Wire Anti-Bloat)' },
  MID: { val: 393216, winBuf: 131072, label: 'MID · 393216 (128KB Match)' },
  HIGH: { val: 524288, winBuf: 262144, label: 'HIGH · 524288 (256KB Fast)' },
  LAN: { val: 786432, winBuf: 524288, label: 'LAN · 786432 (512KB Max)' }
};

let sessionCwd = fs.existsSync('C:\\DEVKiTZ') ? 'C:\\DEVKiTZ' : process.cwd();

const DUCKDB_CATALOG = [
  { id: 'CFG-00', cat: 'CFG', key: '999 Hz / fps_max 999 (143 Hz Optional)', val: '-freq 999 +fps_max 999', unit: 'Hz/FPS', tier: 'PRO', desc: '999 Hz & fps_max 999 als aktiver LΞΞ7ΞÐ™ Standard (opt_freq_mode_999); 143 Hz optional auswaehlbar (opt_freq_mode_143).' },
  { id: 'GPU-01', cat: 'GPU', key: 'NVIDIA Profile Inspector (BIG Clan / se0rFPS)', val: 'leeted-bigclan-cs2.nip', unit: 'NIP XML', tier: 'PRO', desc: 'BIG Clan Low-Latency Profil (Uncapped 999 FPS, Low Latency On, Pre-Rendered 1, Power Max Perf, Turing/RTX Auto-Tune).' },
  { id: 'CFG-01', cat: 'CFG', key: 'sensitivity / SPACE 0.405 / Knife 0.21 (Tiefe<=5)', val: '0.33 / SPACE 0.405 / KNIFE 0.21 / FIRE 0.205', unit: 'Ratio', tier: 'R14', desc: 'v1.33.7.009 FSM (Tiefe<=5): SPACE=0.405 (roter Kreis), Messer=0.21 (T-Balken cl_crosshair_t 1), Schuss=0.205 sticky (Post-Shot Hellneon-Gruen #b6ff00 bis SPACE/Q/W), Idle/W=0.33.' },
  { id: 'CFG-02', cat: 'CFG', key: 'EINFG (INS) & F2 Notes-Mirror', val: '+r14_ins_refresh / r14_f2_cur', unit: 'Bind', tier: 'R14', desc: 'EINFG: Hold-Konsole + Refresh (<8ms); F2: 4-Ordner Notes-Mirror (ALT+F2 Reload).' },
  { id: 'CFG-03', cat: 'CFG', key: 'POS1 (HOME)', val: '+r14_pos1_faceit', unit: 'Bind', tier: 'R14', desc: '-faceit Darstellung (echte Namen, Spielerfotos, Farbenrand) + Scoreboard + callvote.' },
  { id: 'CFG-04', cat: 'CFG', key: 'Taste H / ALT+H', val: 'Viewmodel / HUD-Farbe', unit: 'Bind', tier: 'R14', desc: 'H wechselt Viewmodel (User -> Proview -> Trillview); ALT+H schaltet HUD-Farbe.' },
  { id: 'CFG-05', cat: 'CFG', key: 'Taste 3 / 4 + Wheel', val: '+r14_nade3 / +r14_nade4', unit: 'Bind', tier: 'R14', desc: '3 = Non-Damage (Flash/Smoke/Decoy); 4 = Damage (HE/Molo Fix); Halten + Scroll = Cycle.' },
  { id: 'CFG-06', cat: 'CFG', key: 'Taste R / MWheelUp', val: '+r14_reload_radar / +mwup_reload', unit: 'Bind', tier: 'R14', desc: 'R halten = lautloses Reload + +radarzoom; MWheelUp = Reload mit aktueller Waffe in der Hand.' },
  { id: 'CFG-07', cat: 'CFG', key: 'CAPSLOCK + Wheel / G', val: '+dropbomb / +r14_g_menu', unit: 'Bind', tier: 'R14', desc: 'CAPS halten + Wheel wirft einzelne Granaten; CAPS+G/ALT+CAPS = Waffe droppen; G/SPACE+G = Graffiti.' },
  { id: 'CFG-08', cat: 'CFG', key: 'Taste N / ALT+B / B+SPACE', val: '+r14_n_jump_mode / Swap', unit: 'Bind', tier: 'R14', desc: 'N: Konsole-Status (ohne Jump/Duck); ALT+B: Jump-Mode; B halten+SPACE tauscht B & SPACE live.' },
  { id: 'CFG-09', cat: 'CFG', key: 'SPACE + 2xSHIFT, ALT+SHIFT & Schleichen+SPACE', val: 'Zero-Multi-Action Sneak + Bomb-Smoke-Info', unit: 'Bind', tier: 'R14', desc: 'Sneak+Shoot Fix (cl_allow_multi_input_binds 0 safe); Schleichen+SPACE schaltet Bomb-in-Smoke Info + +radarzoom ein und beim Loslassen aus.' },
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
  { id: 'NET-03', cat: 'NET', key: 'Windows AFD / CS2 Rate & GameMode Throttle', val: 'LOW 98304 (64KB AFD)..LAN', unit: 'B/s', tier: 'PRO', desc: 'Im Modul-GameMode Overlay waehlbar (LOW/MID/HIGH/LAN) + Auto-Throttle im GameMode + Boot-Persistenz.' },
  { id: 'KRN-01', cat: 'KERNEL', key: 'NtSetTimerResolution + Standby Purge', val: '0.50 ms', unit: 'NT-Syscall', tier: 'PRO', desc: 'NT-Kernel Timer Lock + NtSetSystemInformation Standby-List Purge.' },
  { id: 'KRN-02', cat: 'MOUSE', key: 'CPLMouseFix + SPI_SETMOUSE', val: '[0, 0, 0] 1:1', unit: 'Kernel', tier: 'PRO', desc: 'SmoothMouseX/Y Linear Hex-Kurven + Win32 RAM Watchdog gegen Beschleunigung.' },
  { id: 'SYS-01', cat: 'GAMEMODE', key: 'Modulares GAME MODE Overlay', val: '12-Col Modular Shell', unit: 'Mode', tier: 'PRO', desc: 'Modular verschiebbares/skalierbares Overlay mit Setup-Profilen, GameMode-Rate-Throttle & Boot-Persistenz.' },
  { id: 'APP-01', cat: 'COMMS', key: 'Discord PiP / TeamSpeak / Server Picker', val: 'Live Integration', unit: 'Tool', tier: 'UI', desc: 'Always-On-Top Discord PiP (Minimiert auf X), TS3 Start/Install, CS2 Server Picker.' },
  { id: 'APP-02', cat: 'DEV', key: 'LEETERM[DEV-CMD] ESC Entwicklerkonsole', val: 'cmd.exe Bridge (:1337)', unit: 'Shell', tier: 'R14', desc: 'ESC oeffnet unten im Fensterboden einen aufziehbaren Split-Drawer verbunden mit lokaler cmd.exe (Landing, GameMode, Taktik).' },
  { id: 'TAC-01', cat: 'TAKTIK', key: 'LΞΞ7ΞÐ™ Taktik-Board v2.0', val: '7 Active Maps', unit: 'Board', tier: 'R14', desc: 'Mirage, Inferno, Nuke, Ancient, Anubis, Dust2, Train · Canvas, setpos, Economy, Timer.' }
];

const REG_CACHE = { ts: 0, data: null };

function isLoopback(req) {
  const addr = String((req && req.socket && req.socket.remoteAddress) || '');
  return addr === '127.0.0.1' || addr === '::1' || addr === '::ffff:127.0.0.1';
}

function isTrustedLanOrLoopback(req) {
  if (isLoopback(req)) return true;
  let addr = String((req && req.socket && req.socket.remoteAddress) || '').trim();
  if (addr.startsWith('::ffff:')) addr = addr.slice(7);
  if (/^192\.168\.\d{1,3}\.\d{1,3}$/.test(addr)) return true;
  if (/^10\.\d{1,3}\.\d{1,3}\.\d{1,3}$/.test(addr)) return true;
  const m172 = addr.match(/^172\.(\d{1,3})\.\d{1,3}\.\d{1,3}$/);
  if (m172) {
    const o = Number(m172[1]);
    if (o >= 16 && o <= 31) return true;
  }
  return false;
}

function getLanIps() {
  const ifaces = os.networkInterfaces();
  const list = [];
  for (const name of Object.keys(ifaces)) {
    for (const net of ifaces[name] || []) {
      if (net.family === 'IPv4' && !net.internal) {
        list.push(net.address);
      }
    }
  }
  list.sort((a, b) => {
    const aPref = a.startsWith('192.168.') ? 0 : (a.startsWith('10.') ? 1 : 2);
    const bPref = b.startsWith('192.168.') ? 0 : (b.startsWith('10.') ? 1 : 2);
    return aPref - bPref || a.localeCompare(b);
  });
  return list.length ? list : ['192.168.2.69'];
}

function getLanIp() {
  return getLanIps()[0] || '192.168.2.69';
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
    r12OptionalTweaks: String(r.R12OptionalTweaks || '').split(',').map((s) => s.trim()).filter(Boolean),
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
    if (rp) {
      await runEngineFile(['-Mode', 'rate_live', '-Rate', rp], 10000);
      writeTabletLiveCfg();
      ensureDashboardLockCfg();
    }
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

  if (p.r12OptionalTweaks !== undefined) {
    const allowedR12 = ['dwm_mpo_overlay', 'nic_offload_lan', 'kernel_timer_irq8', 'telemetry_cortana_off'];
    const rawList = Array.isArray(p.r12OptionalTweaks)
      ? p.r12OptionalTweaks
      : String(p.r12OptionalTweaks || '').split(',');
    const cleanR12 = rawList.map((s) => String(s).trim().toLowerCase()).filter((s) => allowedR12.includes(s));
    const joinedR12 = cleanR12.join(',');
    regCmds.push(`Set-ItemProperty -Path "HKCU:\\Software\\LEETED\\Netcode" -Name "R12OptionalTweaks" -Value "${joinedR12}" -Force`);
    if (p.applyR12Now !== false && fs.existsSync(ENGINE_PS1)) {
      await runEngineFile(['-Mode', 'r12_tweaks', '-Include', joinedR12], 12000);
    }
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
      { id: 'sneak_space_info', titleDe: 'Schleichen + SPACE: Bomb-in-Smoke Info + Radarzoom', opt: 'opt_sneak_space_info', values: [0, 1], defaultVal: 1 },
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
  const netcodeFixes = [];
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
          const fn = ent.name.slice('MouseFix_'.length);
          mouseFixes.push({
            name: fn,
            dir: path.join(root, ent.name),
            applyBat: path.join(root, ent.name, `Apply_${fn}.bat`)
          });
        } else if (ent.isDirectory() && ent.name.startsWith('NetcodeFix_')) {
          const fn = ent.name.slice('NetcodeFix_'.length);
          netcodeFixes.push({
            name: fn,
            dir: path.join(root, ent.name),
            applyBat: path.join(root, ent.name, `Apply_${fn}.bat`)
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
    netcodeFixes,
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
    netcodefix: ['netcodefix'],
    apply_mousefix: ['apply_mousefix'],
    apply_netcodefix: ['apply_netcodefix'],
    gen_restore: ['gen_restore']
  };
  const mapped = modeMap[act] || ['backup_fast'];
  const args = ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', BACKUP_PS1, '-Mode', mapped[0]];
  if (mapped[1]) args.push('-Areas', mapped[1]);
  else if (body && body.areas) args.push('-Areas', String(body.areas).replace(/[^A-Za-z0-9_,]/g, ''));
  if (['mousefix', 'netcodefix', 'apply_mousefix', 'apply_netcodefix'].includes(act)) {
    const defName = act.includes('netcode') ? 'LEETED_Netcode' : 'LEETED_1to1';
    const cleanFix = String((body && body.fixName) || defName).replace(/[^A-Za-z0-9_\-]/g, '_').slice(0, 32) || defName;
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

// -----------------------------------------------------------------------------
// v1.33.7.009[beta]: 5-SLOT START CROSSHAIRS, DASHBOARD-LOCK, 3x-REGEL & AUTO-GIT
// -----------------------------------------------------------------------------
const CROSSHAIR_SLOTS = ['normal', 'attax', 'postshot', 'space', 'knife'];
const ALT_CROSSHAIR_SLOTS = ['alt1', 'alt2', 'alt3', 'alt4', 'alt5', 'alt6', 'alt7'];

function getDefaultAltCrosshairs7() {
  return {
    alt1: { label: 'ALT 1 · Weiss S2 Wide', enabled: true, style: 2, recoil: 0, dot: 0, t: 0, gap: 2, length: 3, thickness: 10, drawoutline: 0, r: 255, g: 255, b: 255, a: 255, outR: 0, outG: 0, outB: 0, outA: 255, spreadLimit: 0, splitdist: 0, innermod: 1, outermod: 0.3, splitratio: 0.7, dotScale: 1, sharecode: 'CSaXPtXO7xr3bb2VxtCCzamzKChx8DCYQdbGxzBbDhXwGF' },
    alt2: { label: 'ALT 2 · Schwarz Block S4', enabled: true, style: 4, recoil: 0, dot: 0, t: 0, gap: 3, length: 1, thickness: 32, drawoutline: 2, r: 0, g: 0, b: 0, a: 255, outR: 127, outG: 127, outB: 127, outA: 64, spreadLimit: 0, splitdist: 2, innermod: 1, outermod: 0.3, splitratio: 0.5, dotScale: 1, sharecode: 'CShAmW8N4t4uFnq3aPPJPchPz7cPqyxhvdSNpy8NB2xOym' },
    alt3: { label: 'ALT 3 · Schwarz Dyn S3', enabled: true, style: 3, recoil: 0, dot: 0, t: 0, gap: 4, length: 10, thickness: 4, drawoutline: 1, r: 0, g: 0, b: 0, a: 128, outR: 191, outG: 191, outB: 191, outA: 64, spreadLimit: 0, splitdist: 2, innermod: 1, outermod: 0.3, splitratio: 1, dotScale: 1, sharecode: 'CS65OOdvv94f3uKETBQmN6AT2koOPfMVcFOeTZYyhDcCyG' },
    alt4: { label: 'ALT 4 · Gruen Recoil S6', enabled: true, style: 6, recoil: 1, dot: 0, t: 0, gap: 1, length: 3, thickness: 2, drawoutline: 0, r: 11, g: 255, b: 0, a: 255, outR: 0, outG: 0, outB: 0, outA: 255, spreadLimit: 227, splitdist: 3, innermod: 0, outermod: 1, splitratio: 1, dotScale: 1, sharecode: 'CS6Ka6mzwmqPvMADrBRHP3Kjqph7FWP6kktXMnGBvOn3EN' },
    alt5: { label: 'ALT 5 · Crimson T-Bar S2', enabled: true, style: 2, recoil: 0, dot: 0, t: 1, gap: 1, length: 100, thickness: 1, drawoutline: 2, r: 251, g: 32, b: 91, a: 249, outR: 0, outG: 0, outB: 0, outA: 192, spreadLimit: 0, splitdist: 0, innermod: 1, outermod: 0.3, splitratio: 0.98, dotScale: 1.5, sharecode: 'CS2bBsoiaRzb5tkWtXGMbPk9YKtjqnGnrzFLVUHrHQYhVP' },
    alt6: { label: 'ALT 6 · Kleines X Mini-Gap', enabled: true, style: 4, recoil: 0, dot: 0, t: 0, gap: -2, length: 2, thickness: 1, drawoutline: 1, r: 182, g: 255, b: 0, a: 255, outR: 0, outG: 0, outB: 0, outA: 220, spreadLimit: 255, splitdist: 0, innermod: 0, outermod: 0.3, splitratio: 0, dotScale: 1, sharecode: 'CSWmfqqCi99VGpiFPeLnd8j4mdKdRdbe99OuDEMOO8oFQk' },
    alt7: { label: 'ALT 7 · Micro-X Tight-Gap', enabled: true, style: 4, recoil: 0, dot: 0, t: 0, gap: -3, length: 1, thickness: 1, drawoutline: 2, r: 0, g: 255, b: 255, a: 255, outR: 0, outG: 0, outB: 0, outA: 180, spreadLimit: 255, splitdist: 0, innermod: 0, outermod: 0.3, splitratio: 0, dotScale: 1, sharecode: 'CSAsoUUTWMRE4ZHHVqpGQpT5GwbWKpmo2NtLB5heNGBWWM' }
  };
}

function getDefaultCrosshairs5() {
  return {
    version: VERSION,
    updatedAt: new Date().toISOString(),
    specialAttaxOff: false,
    altSlots: getDefaultAltCrosshairs7(),
    slots: {
      normal: {
        label: 'NORMAL (Start STD)',
        enabled: true,
        style: 1, recoil: 0, dot: 1, t: 1, gap: 4, length: 255, thickness: 1, drawoutline: 2,
        r: 255, g: 16, b: 64, a: 96, outR: 255, outG: 255, outB: 255, outA: 128,
        sharecode: ''
      },
      attax: {
        label: 'ATTAX (Schuss)',
        enabled: true,
        style: 1, recoil: 1, dot: 1, t: 1, gap: 18, length: 255, thickness: 1, drawoutline: 2,
        r: 255, g: 0, b: 0, a: 64, outR: 255, outG: 255, outB: 255, outA: 128,
        sharecode: ''
      },
      postshot: {
        label: 'NACH ATTAX (Hellneon-Gruen)',
        enabled: true,
        style: 1, recoil: 0, dot: 0, t: 0, gap: 4, length: 1, thickness: 1, drawoutline: 2,
        r: 182, g: 255, b: 0, a: 255, outR: 0, outG: 0, outB: 0, outA: 255,
        sharecode: 'CSH8zeBWBNJswKDHBkprsDzuiYrYLqixknA83HG2tS724T'
      },
      space: {
        label: 'SPACE 0.405 (Roter Kreis)',
        enabled: true,
        style: 1, recoil: 0, dot: 0, t: 0, gap: 4, length: 1, thickness: 1, drawoutline: 2,
        r: 255, g: 0, b: 0, a: 255, outR: 0, outG: 0, outB: 0, outA: 255,
        sharecode: 'CSOBVAa3zJrthBE9S3RQCeRrQ7RjoOAoD55HMs9iJUsfLW'
      },
      knife: {
        label: 'MESSER 0.21 (Riesiger T-Balken)',
        enabled: true,
        style: 4, recoil: 0, dot: 0, t: 1, gap: -4, length: 255, thickness: 1, drawoutline: 2,
        r: 255, g: 0, b: 0, a: 200, outR: 255, outG: 255, outB: 255, outA: 180,
        sharecode: ''
      }
    }
  };
}

function clampNum(v, min, max, fallback) {
  const n = Number(v);
  if (!Number.isFinite(n)) return fallback;
  return Math.max(min, Math.min(max, Math.round(n * 100) / 100));
}

function sanitizeSlotData(input, base) {
  const b = base || getDefaultCrosshairs5().slots.normal;
  const s = input && typeof input === 'object' ? input : {};
  return {
    label: String(s.label || b.label).replace(/[\r\n";]/g, ' ').trim().slice(0, 64),
    enabled: s.enabled === undefined ? (b.enabled !== false) : Boolean(s.enabled),
    style: Math.round(clampNum(s.style, 0, 9, b.style)),
    recoil: clampNum(s.recoil, 0, 1, b.recoil) ? 1 : 0,
    dot: clampNum(s.dot, 0, 1, b.dot) ? 1 : 0,
    t: clampNum(s.t, 0, 1, b.t) ? 1 : 0,
    gap: clampNum(s.gap, -3840, 3840, b.gap),
    length: clampNum(s.length, 0, 255, b.length),
    thickness: clampNum(s.thickness, 0, 32, b.thickness),
    drawoutline: Math.round(clampNum(s.drawoutline, 0, 2, b.drawoutline)),
    r: Math.round(clampNum(s.r, 0, 255, b.r)),
    g: Math.round(clampNum(s.g, 0, 255, b.g)),
    b: Math.round(clampNum(s.b, 0, 255, b.b)),
    a: Math.round(clampNum(s.a, 0, 255, b.a)),
    outR: Math.round(clampNum(s.outR, 0, 255, b.outR)),
    outG: Math.round(clampNum(s.outG, 0, 255, b.outG)),
    outB: Math.round(clampNum(s.outB, 0, 255, b.outB)),
    outA: Math.round(clampNum(s.outA, 0, 255, b.outA)),
    spreadLimit: Math.round(clampNum(s.spreadLimit, 0, 255, b.spreadLimit !== undefined ? b.spreadLimit : 255)),
    splitdist: Math.round(clampNum(s.splitdist, 0, 127, b.splitdist !== undefined ? b.splitdist : 0)),
    innermod: clampNum(s.innermod, 0, 1, b.innermod !== undefined ? b.innermod : 0),
    outermod: clampNum(s.outermod, 0.3, 1, b.outermod !== undefined ? b.outermod : 0.3),
    splitratio: clampNum(s.splitratio, 0, 1, b.splitratio !== undefined ? b.splitratio : 0),
    dotScale: clampNum(s.dotScale, 0.1, 2, b.dotScale !== undefined ? b.dotScale : 1),
    sharecode: String(s.sharecode !== undefined ? s.sharecode : (b.sharecode || '')).replace(/[^A-Za-z0-9\-]/g, '').slice(0, 64)
  };
}

function loadCrosshairs5() {
  const def = getDefaultCrosshairs5();
  try {
    if (fs.existsSync(START_CROSSHAIRS_JSON)) {
      const parsed = JSON.parse(fs.readFileSync(START_CROSSHAIRS_JSON, 'utf8').replace(/^\uFEFF/, ''));
      if (parsed && parsed.slots && typeof parsed.slots === 'object') {
        for (const k of CROSSHAIR_SLOTS) {
          def.slots[k] = sanitizeSlotData(parsed.slots[k], def.slots[k]);
        }
        def.updatedAt = parsed.updatedAt || def.updatedAt;
      }
      if (parsed && typeof parsed.specialAttaxOff === 'boolean') {
        def.specialAttaxOff = parsed.specialAttaxOff;
      }
      if (parsed && parsed.altSlots && typeof parsed.altSlots === 'object') {
        for (const ak of ALT_CROSSHAIR_SLOTS) {
          def.altSlots[ak] = sanitizeSlotData(parsed.altSlots[ak], def.altSlots[ak]);
        }
      }
    }
  } catch (_) {}
  return def;
}

function generateAltCrosshairsCfg(data) {
  const defAlt = getDefaultAltCrosshairs7();
  const srcAlt = (data && data.altSlots && typeof data.altSlots === 'object') ? data.altSlots : {};
  const spOff = Boolean(data && data.specialAttaxOff);
  const lines = [
    '// =============================================================================',
    '// LΞΞ7ΞÐ™ R14 PRO v1.33.7.013[beta] — 7 ALTERNATIVE USER CROSSHAIRS (ALT+↓ / ALT+→)',
    '// Aktiv wenn "Spezial-Crosshairs & ATTAX AUS" (opt_special_attax_off_1) aktiv ist!',
    '// ALT+Pfeil RECHTS = naechstes (1->7) | ALT+Pfeil RUNTER = vorheriges (7->1)',
    '// =============================================================================',
    '//#info (cfg/user/user_alt_crosshairs.cfg | 7 alternative User-Crosshairs + Spezial/ATTAX-AUS Schalter)',
    ''
  ];
  ALT_CROSSHAIR_SLOTS.forEach((ak, i) => {
    const n = i + 1;
    const c = sanitizeSlotData(srcAlt[ak], defAlt[ak]);
    const safeLbl = String(c.label || `ALT ${n}`).replace(/[\r\n";()]/g, ' ').slice(0, 48);
    lines.push(`//#info (r14_uch${n}_p1 | ALT-Slot ${n} Geometrie: ${safeLbl})`);
    lines.push(`alias "r14_uch${n}_p1" "cl_crosshairstyle ${c.style};cl_crosshair_recoil ${c.recoil};cl_crosshairdot ${c.dot};cl_crosshair_t ${c.t};cl_crosshair_gap ${c.gap};cl_crosshair_length ${c.length};cl_crosshair_thickness ${c.thickness};cl_crosshair_drawoutline ${c.drawoutline}"`);
    lines.push(`//#info (r14_uch${n}_p2 | ALT-Slot ${n} Farbe & Outline)`);
    lines.push(`alias "r14_uch${n}_p2" "cl_crosshaircolor 5;cl_crosshaircolor_r ${c.r};cl_crosshaircolor_g ${c.g};cl_crosshaircolor_b ${c.b};cl_crosshaircolor_a ${c.a};cl_crosshairoutline_r ${c.outR};cl_crosshairoutline_g ${c.outG};cl_crosshairoutline_b ${c.outB};cl_crosshairoutline_a ${c.outA};crosshair 1"`);
    lines.push(`//#info (r14_uch${n}_p3 | ALT-Slot ${n} CS2 Dynamic Split & Dot Scale)`);
    lines.push(`alias "r14_uch${n}_p3" "cl_crosshair_dynamic_spread_limit ${c.spreadLimit};cl_crosshair_dynamic_splitdist ${c.splitdist};cl_crosshair_dynamic_splitalpha_innermod ${c.innermod};cl_crosshair_dynamic_splitalpha_outermod ${c.outermod};cl_crosshair_dynamic_maxdist_splitratio ${c.splitratio};cl_ironsight_dot_scale ${c.dotScale}"`);
    lines.push(`//#info (r14_uch${n}_rest | ALT-Slot ${n} Flach-Restore)`);
    lines.push(`alias "r14_uch${n}_rest" "crosshair 1;r14_uch${n}_p1;r14_uch${n}_p2;r14_uch${n}_p3;ch1"`);
    lines.push('');
  });
  for (let i = 0; i < 7; i++) {
    const n = i + 1;
    const nxt = ((i + 1) % 7) + 1;
    const prv = ((i + 6) % 7) + 1;
    lines.push(`//#info (r14_uch_s${n} | Aktiviert ALT-Slot ${n}/7 & setzt next=${nxt} / prev=${prv})`);
    lines.push(`alias "r14_uch_s${n}" "r14_uch${n}_p1;r14_uch${n}_p2;r14_uch${n}_p3;alias cross_saved r14_uch${n}_rest;alias gmrcrossnow r14_uch${n}_p1;alias r14_alt7_next r14_uch_s${nxt};alias r14_alt7_prev r14_uch_s${prv};echo >>> [ALT-USER-CH ${n}/7] <<<;r14_hwc"`);
  }
  lines.push(
    '',
    '//#info (r14_alt7_next | Init Zeiger vorwaerts auf 1/7)',
    'alias "r14_alt7_next" "r14_uch_s1"',
    '//#info (r14_alt7_prev | Init Zeiger rueckwaerts auf 7/7)',
    'alias "r14_alt7_prev" "r14_uch_s7"',
    '//#info (alt_ch1 | Direkt ALT-Slot 1)',
    'alias "alt_ch1" "r14_uch_s1"',
    '//#info (alt_ch2 | Direkt ALT-Slot 2)',
    'alias "alt_ch2" "r14_uch_s2"',
    '//#info (alt_ch3 | Direkt ALT-Slot 3)',
    'alias "alt_ch3" "r14_uch_s3"',
    '//#info (alt_ch4 | Direkt ALT-Slot 4)',
    'alias "alt_ch4" "r14_uch_s4"',
    '//#info (alt_ch5 | Direkt ALT-Slot 5)',
    'alias "alt_ch5" "r14_uch_s5"',
    '//#info (alt_ch6 | Direkt ALT-Slot 6)',
    'alias "alt_ch6" "r14_uch_s6"',
    '//#info (alt_ch7 | Direkt ALT-Slot 7)',
    'alias "alt_ch7" "r14_uch_s7"',
    '//#info (alt_ch_next | Vorwaerts durch 7 User-Crosshairs)',
    'alias "alt_ch_next" "r14_alt7_next"',
    '//#info (alt_ch_prev | Rueckwaerts durch 7 User-Crosshairs)',
    'alias "alt_ch_prev" "r14_alt7_prev"',
    '//#info (cm_edit_std | Standard ALT+Pfeiltasten Editor [ATTAX-Form & -Farbe])',
    'alias "cm_edit_std" "alias arrow_up cm_gou;alias arrow_down cm_god;alias arrow_left cm_gol;alias arrow_right cm_gor"',
    '//#info (cm_edit_alt7 | ALT+↓ = User-CH zurueck | ALT+→ = User-CH vor [Release ueberschreibt nicht!])',
    'alias "cm_edit_alt7" "alias arrow_up cm_gou;alias arrow_down r14_alt7_prev;alias arrow_left cm_gol;alias arrow_right r14_alt7_next;alias cm_rd cm_no;alias cm_rr cm_no"',
    '//#info (r14_sp_atx_is_on | Status-Echo AN)',
    'alias "r14_sp_atx_is_on" "echo >>> [SPEZIAL+ATTAX: AN · 5-Zustands-Engine aktiv] <<<"',
    '//#info (r14_sp_atx_is_off | Status-Echo AUS)',
    'alias "r14_sp_atx_is_off" "echo >>> [SPEZIAL+ATTAX: AUS · ALT+RUNTER/RECHTS = 7 USER-CROSSHAIRS] <<<"',
    '//#info (r14_sp_atx_st | Status-Zeiger Init)',
    `alias "r14_sp_atx_st" "${spOff ? 'r14_sp_atx_is_off' : 'r14_sp_atx_is_on'}"`,
    '//#info (opt_special_attax_off_0 | Standard: 5-Zustands-Crosshair-Engine aktiv)',
    'alias "opt_special_attax_off_0" "alias cm_edit cm_edit_std;alias cm_mgate cm_edit_std;alias r14_sp_atx_st r14_sp_atx_is_on;echo >>> [OPT_SPECIAL_ATTAX_OFF = 0: SPEZIAL+ATTAX AN] <<<"',
    '//#info (opt_special_attax_off_1 | AUS: Spezial+ATTAX pausiert + ALT+↓/→ wechseln 7 User-Crosshairs [Depth<=5])',
    'alias "opt_special_attax_off_1" "alias cm_agate cm_idle;alias os_attax ov_attax_0;opt_postshot_cross_0;opt_sub_space_cross_0;opt_sub_knife_cross_0;alias cm_edit cm_edit_alt7;alias cm_mgate cm_edit_alt7;alias r14_sp_atx_st r14_sp_atx_is_off;r14_sp_atx_is_off"',
    `//#info (opt_special_attax_off_${spOff ? 1 : 0} | Gesetzt ueber LEETED Crosshair-Board)`,
    `opt_special_attax_off_${spOff ? 1 : 0}`,
    '//#info (Boot-Echo user_alt_crosshairs.cfg)',
    `echo >>> [USER/USER_ALT_CROSSHAIRS.CFG v1.33.7.013 GELADEN: 7 ALT-SLOTS | SPECIAL_OFF=${spOff ? 1 : 0}] <<<`,
    ''
  );
  return lines.join('\n');
}

function generateStartCrosshairsCfg(data) {
  const s = (data && data.slots) ? data.slots : getDefaultCrosshairs5().slots;
  const n = sanitizeSlotData(s.normal, getDefaultCrosshairs5().slots.normal);
  const ax = sanitizeSlotData(s.attax, getDefaultCrosshairs5().slots.attax);
  const ps = sanitizeSlotData(s.postshot, getDefaultCrosshairs5().slots.postshot);
  const sp = sanitizeSlotData(s.space, getDefaultCrosshairs5().slots.space);
  const kn = sanitizeSlotData(s.knife, getDefaultCrosshairs5().slots.knife);

  const lines = [
    '// =============================================================================',
    '// LΞΞ7ΞÐ™ R14 PRO v1.33.7.009[beta] — 5-SLOT START CROSSHAIRS (UI BOARD)',
    '// Slots: NORMAL | ATTAX | NACH ATTAX (Hellneon-Gruen) | SPACE (Roter Kreis) | MESSER (T-Balken)',
    '// =============================================================================',
    '//#info (cfg/user/user_start_crosshairs.cfg | 5 Start-Crosshair Slots verwaltet vom LEETED UI-Crosshair-Board)',
    '',
    '// Slot 1: NORMAL (Start-STD)',
    '//#info (usercross_p0 | UI-Slot NORMAL Geometrie Teil 1/3)',
    `alias usercross_p0 "cl_crosshairstyle ${n.style};cl_crosshair_recoil ${n.recoil};cl_crosshairdot ${n.dot};cl_crosshair_t ${n.t};cl_crosshair_thickness ${n.thickness};cl_crosshair_drawoutline ${n.drawoutline};cl_crosshair_gap ${n.gap};cl_crosshair_length ${n.length}"`,
    '//#info (usercross_p2 | UI-Slot NORMAL Farbe Teil 2/3)',
    `alias usercross_p2 ";cl_crosshaircolor_r ${n.r};cl_crosshaircolor_g ${n.g};cl_crosshaircolor_b ${n.b};cl_crosshaircolor_a ${n.a}"`,
    '//#info (usercross_p3 | UI-Slot NORMAL Outline Teil 3/3)',
    `alias usercross_p3 "cl_crosshair_drawoutline ${n.drawoutline};cl_crosshairoutline_r ${n.outR};cl_crosshairoutline_g ${n.outG};cl_crosshairoutline_b ${n.outB};cl_crosshairoutline_a ${n.outA};cl_ironsight_dot_scale 1"`,
    '//#info (rgb_user | UI-Slot NORMAL Farbwiederherstellung)',
    `alias rgb_user "cl_crosshaircolor_r ${n.r};cl_crosshaircolor_g ${n.g};cl_crosshaircolor_b ${n.b};cl_crosshaircolor_a ${n.a};usercross_p3"`,
    '//#info (restore_user | UI-Slot NORMAL sofort anwenden)',
    'restore_user',
    '',
    '// Slot 2: ATTAX (Schuss)',
    '//#info (attaxuser_p0 | UI-Slot ATTAX Geometrie Teil 1/3)',
    `alias attaxuser_p0 "cl_crosshairstyle ${ax.style};cl_crosshair_recoil ${ax.recoil};cl_crosshairdot ${ax.dot};cl_crosshair_t ${ax.t};cl_crosshair_thickness ${ax.thickness};cl_crosshair_drawoutline ${ax.drawoutline};cl_crosshair_gap ${ax.gap};cl_crosshair_length ${ax.length}"`,
    '//#info (attaxuser_p2 | UI-Slot ATTAX Farbe Teil 2/3)',
    `alias attaxuser_p2 ";cl_crosshaircolor_r ${ax.r};cl_crosshaircolor_g ${ax.g};cl_crosshaircolor_b ${ax.b};cl_crosshaircolor_a ${ax.a}"`,
    '//#info (attaxuser_p3 | UI-Slot ATTAX Outline Teil 3/3)',
    `alias attaxuser_p3 "cl_crosshair_drawoutline ${ax.drawoutline};cl_crosshairoutline_r ${ax.outR};cl_crosshairoutline_g ${ax.outG};cl_crosshairoutline_b ${ax.outB};cl_crosshairoutline_a ${ax.outA};cl_ironsight_dot_scale 1"`,
    '//#info (rgb_attax_user | UI-Slot ATTAX Farbwiederherstellung)',
    `alias rgb_attax_user "cl_crosshaircolor_r ${ax.r};cl_crosshaircolor_g ${ax.g};cl_crosshaircolor_b ${ax.b};attaxuser_p3"`,
    '//#info (alpha_attax_user | UI-Slot ATTAX Alpha)',
    `alias alpha_attax_user "cl_crosshaircolor_a ${ax.a};attaxuser_p3"`,
    '',
    '// Slot 3: NACH ATTAX (Post-Shot)',
    '//#info (r14_ps_ch_p1 | UI-Slot NACH ATTAX Teil 1/2)',
    `alias r14_ps_ch_p1 "cl_crosshairstyle ${ps.style};cl_crosshair_recoil ${ps.recoil};cl_crosshairdot ${ps.dot};cl_crosshair_t ${ps.t};cl_crosshair_gap ${ps.gap};cl_crosshair_length ${ps.length};cl_crosshair_thickness ${ps.thickness};cl_crosshair_drawoutline ${ps.drawoutline}"`,
    '//#info (r14_ps_ch_p2 | UI-Slot NACH ATTAX Farbe & Outline Teil 2/2)',
    `alias r14_ps_ch_p2 "cl_crosshaircolor 5;cl_crosshaircolor_r ${ps.r};cl_crosshaircolor_g ${ps.g};cl_crosshaircolor_b ${ps.b};cl_crosshaircolor_a ${ps.a};cl_crosshairoutline_r ${ps.outR};cl_crosshairoutline_g ${ps.outG};cl_crosshairoutline_b ${ps.outB};cl_crosshairoutline_a ${ps.outA};crosshair 1"`,
    '',
    '// Slot 4: SPACE (0.405)',
    '//#info (r14_sp_ch_p1 | UI-Slot SPACE 0.405 Teil 1/2)',
    `alias r14_sp_ch_p1 "cl_crosshairstyle ${sp.style};cl_crosshair_recoil ${sp.recoil};cl_crosshairdot ${sp.dot};cl_crosshair_t ${sp.t};cl_crosshair_gap ${sp.gap};cl_crosshair_length ${sp.length};cl_crosshair_thickness ${sp.thickness};cl_crosshair_drawoutline ${sp.drawoutline}"`,
    '//#info (r14_sp_ch_p2 | UI-Slot SPACE 0.405 Farbe & Outline Teil 2/2)',
    `alias r14_sp_ch_p2 "cl_crosshaircolor 5;cl_crosshaircolor_r ${sp.r};cl_crosshaircolor_g ${sp.g};cl_crosshaircolor_b ${sp.b};cl_crosshaircolor_a ${sp.a};cl_crosshairoutline_r ${sp.outR};cl_crosshairoutline_g ${sp.outG};cl_crosshairoutline_b ${sp.outB};cl_crosshairoutline_a ${sp.outA};crosshair 1"`,
    '',
    '// Slot 5: MESSER (0.21)',
    '//#info (r14_kn_ch_p1 | UI-Slot MESSER T-Balken Teil 1/2)',
    `alias r14_kn_ch_p1 "cl_crosshairstyle ${kn.style};cl_crosshair_recoil ${kn.recoil};cl_crosshairdot ${kn.dot};cl_crosshair_t ${kn.t};cl_crosshair_gap ${kn.gap};cl_crosshair_length ${kn.length};cl_crosshair_thickness ${kn.thickness};cl_crosshair_drawoutline ${kn.drawoutline}"`,
    '//#info (r14_kn_ch_p2 | UI-Slot MESSER T-Balken Farbe & Outline Teil 2/2)',
    `alias r14_kn_ch_p2 "cl_crosshaircolor 5;cl_crosshaircolor_r ${kn.r};cl_crosshaircolor_g ${kn.g};cl_crosshaircolor_b ${kn.b};cl_crosshaircolor_a ${kn.a};cl_crosshairoutline_r ${kn.outR};cl_crosshairoutline_g ${kn.outG};cl_crosshairoutline_b ${kn.outB};cl_crosshairoutline_a ${kn.outA};crosshair 1"`,
    '',
    '// Per-State AN/AUS Schalter (v1.33.7.010[beta])',
    '//#info (crosshair | Slot 1 NORMAL AN/AUS)',
    `crosshair ${n.enabled ? 1 : 0}`,
    `//#info (opt_attax_${ax.enabled ? 1 : 0} | Slot 2 ATTAX AN/AUS)`,
    `opt_attax_${ax.enabled ? 1 : 0}`,
    '//#info (r14_attax_gate_apply | Wendet ATTAX-Schalter sofort an)',
    'r14_attax_gate_apply',
    `//#info (opt_postshot_cross_${ps.enabled ? 1 : 0} | Slot 3 NACH ATTAX AN/AUS)`,
    `opt_postshot_cross_${ps.enabled ? 1 : 0}`,
    `//#info (opt_sub_space_cross_${sp.enabled ? 1 : 0} | Slot 4 SPACE AN/AUS)`,
    `opt_sub_space_cross_${sp.enabled ? 1 : 0}`,
    `//#info (opt_sub_knife_cross_${kn.enabled ? 1 : 0} | Slot 5 MESSER AN/AUS)`,
    `opt_sub_knife_cross_${kn.enabled ? 1 : 0}`,
    '//#info (Boot-Echo user_start_crosshairs.cfg)',
    `echo >>> [USER/USER_START_CROSSHAIRS.CFG v1.33.7.010 GELADEN: 5-SLOT BOARD | ON=${n.enabled?1:0},${ax.enabled?1:0},${ps.enabled?1:0},${sp.enabled?1:0},${kn.enabled?1:0} | POST=${ps.r},${ps.g},${ps.b} | SPACE=${sp.r},${sp.g},${sp.b} | KNIFE_T=${kn.t}] <<<`,
    ''
  ];
  return lines.join('\n');
}

// --- v1.33.7.010[beta]: 3-STUFEN SENSITIVITY, TABLET LIVE-SYNC & SERVER PICKER ---
function getDefaultSensStages() {
  return {
    version: VERSION,
    updatedAt: new Date().toISOString(),
    masterEnabled: true,
    mouse4HoldBack: true,
    aspect: '4:3',
    yScale: 1.5,
    zoomSens: 0.8123,
    syncKey: 'F12',
    stages: {
      normal: { val: 0.33, enabled: true, label: 'NORMAL (Basis)' },
      shoot:  { val: 0.205, enabled: true, label: 'ATTAX (Schuss)' },
      space:  { val: 0.405, enabled: true, label: 'SPACE (Move)' },
      knife:  { val: 0.21, enabled: true, label: 'MESSER (Knife)' }
    }
  };
}

function clampSens(v, fallback) {
  const n = Number(v);
  if (!Number.isFinite(n)) return fallback;
  return Math.max(0.05, Math.min(5.0, Math.round(n * 1000) / 1000));
}

function clampYScale(v, fallback = 1.5) {
  const n = Number(v);
  if (!Number.isFinite(n)) return fallback;
  return Math.max(0.1, Math.min(5.0, Math.round(n * 10000) / 10000));
}

function clampZoomSens(v, fallback = 0.8123) {
  const n = Number(v);
  if (!Number.isFinite(n)) return fallback;
  return Math.max(0.1, Math.min(5.0, Math.round(n * 10000) / 10000));
}

function loadSensStages() {
  const def = getDefaultSensStages();
  try {
    if (fs.existsSync(START_SENS_STAGES_JSON)) {
      const parsed = JSON.parse(fs.readFileSync(START_SENS_STAGES_JSON, 'utf8').replace(/^\uFEFF/, ''));
      if (parsed && typeof parsed === 'object') {
        def.masterEnabled = parsed.masterEnabled === undefined ? true : Boolean(parsed.masterEnabled);
        def.mouse4HoldBack = parsed.mouse4HoldBack === undefined ? true : Boolean(parsed.mouse4HoldBack);
        def.aspect = parsed.aspect === '16:9' ? '16:9' : (parsed.aspect === 'custom' ? 'custom' : '4:3');
        const defY = def.aspect === '16:9' ? 1.0 : 1.5;
        const defZ = def.aspect === '16:9' ? 1.0 : 0.8123;
        def.yScale = parsed.yScale !== undefined ? clampYScale(parsed.yScale, defY) : defY;
        def.zoomSens = parsed.zoomSens !== undefined ? clampZoomSens(parsed.zoomSens, defZ) : defZ;
        def.syncKey = String(parsed.syncKey || 'F12').replace(/[^A-Z0-9_]/gi, '').slice(0, 16) || 'F12';
        def.updatedAt = parsed.updatedAt || def.updatedAt;
        if (parsed.stages && typeof parsed.stages === 'object') {
          for (const k of ['normal', 'shoot', 'space', 'knife']) {
            if (parsed.stages[k]) {
              def.stages[k] = {
                val: clampSens(parsed.stages[k].val, def.stages[k].val),
                enabled: parsed.stages[k].enabled === undefined ? def.stages[k].enabled : Boolean(parsed.stages[k].enabled),
                label: def.stages[k].label
              };
            }
          }
        }
      }
    }
  } catch (_) {}
  return def;
}

function generateSensStagesCfg(data) {
  const d = data || getDefaultSensStages();
  const master = d.masterEnabled !== false;
  const m4Hold = d.mouse4HoldBack !== false;
  const defY = d.aspect === '16:9' ? 1.0 : 1.5;
  const defZ = d.aspect === '16:9' ? 1.0 : 0.8123;
  const yScale = clampYScale(d.yScale !== undefined ? d.yScale : defY, defY);
  const zoomSens = clampZoomSens(d.zoomSens !== undefined ? d.zoomSens : defZ, defZ);
  const nVal = clampSens(d.stages.normal.val, 0.33);
  const fOn = master && d.stages.shoot.enabled !== false;
  const fVal = fOn ? clampSens(d.stages.shoot.val, 0.205) : nVal;
  const sOn = master && d.stages.space.enabled !== false;
  const sVal = sOn ? clampSens(d.stages.space.val, 0.405) : nVal;
  const kOn = master && d.stages.knife.enabled !== false;
  const kVal = kOn ? clampSens(d.stages.knife.val, 0.21) : nVal;
  const y180 = (v) => (180 / (Math.max(0.05, Number(v) || 0.33) * 0.022)).toFixed(2);
  const yN = y180(nVal);
  const yF = y180(fVal);
  const yS = y180(sVal);
  const yK = y180(kVal);
  return [
    '// =============================================================================',
    '// LΞΞ7ΞÐ™ R14 PRO v1.33.7.012[beta] — 3-STUFEN SENS, Y-SCALE & ZOOM SENS',
    `// Master: ${master ? 'AN' : 'AUS'} | Normal: ${nVal} | Schuss: ${fVal} (${fOn ? 'AN' : 'AUS'}) | SPACE: ${sVal} (${sOn ? 'AN' : 'AUS'}) | Messer: ${kVal} (${kOn ? 'AN' : 'AUS'}) | YScale: ${yScale} | Zoom: ${zoomSens} | M4: ${m4Hold ? 'AN' : 'AUS'}`,
    '// =============================================================================',
    '//#info (cfg/user/user_sens_stages.cfg | Sensitivitaet, Y-Scale & Zoom-Sens verwaltet vom LEETED UI & Tablet)',
    `//#info (sensitivity_y_scale ${yScale} | Aktive vertikale Sens-Skalierung [0.5/1/1.5/2/stufenlos])`,
    `sensitivity_y_scale ${yScale}`,
    `//#info (r14_y_lock | Aktiver Y-Scale Lock fuer Q/SPACE/J-Stufen -> ${yScale})`,
    `alias "r14_y_lock" "sensitivity_y_scale ${yScale}"`,
    `//#info (zoom_sensitivity_ratio ${zoomSens} | Aktive Zoom-Sens [4:3=0.8123 | 16:9=1 | stufenlos])`,
    `zoom_sensitivity_ratio ${zoomSens}`,
    '//#info (r14_ys_05 / yscale_05 | Ingame Schnellwahl Sens Scale 0.5)',
    'alias "r14_ys_05" "sensitivity_y_scale 0.5"',
    '//#info (yscale_05 | Setzt Sens Scale 0.5 + Lock + host_writeconfig)',
    'alias "yscale_05" "r14_ys_05;alias r14_y_lock r14_ys_05;r14_hwc"',
    '//#info (r14_ys_1 / yscale_1 | Ingame Schnellwahl Sens Scale 1.0)',
    'alias "r14_ys_1" "sensitivity_y_scale 1"',
    '//#info (yscale_1 | Setzt Sens Scale 1.0 + Lock + host_writeconfig)',
    'alias "yscale_1" "r14_ys_1;alias r14_y_lock r14_ys_1;r14_hwc"',
    '//#info (r14_ys_15 / yscale_15 | Ingame Schnellwahl Sens Scale 1.5 [4:3 STD])',
    'alias "r14_ys_15" "sensitivity_y_scale 1.5"',
    '//#info (yscale_15 | Setzt Sens Scale 1.5 + Lock + host_writeconfig)',
    'alias "yscale_15" "r14_ys_15;alias r14_y_lock r14_ys_15;r14_hwc"',
    '//#info (r14_ys_2 / yscale_2 | Ingame Schnellwahl Sens Scale 2.0)',
    'alias "r14_ys_2" "sensitivity_y_scale 2"',
    '//#info (yscale_2 | Setzt Sens Scale 2.0 + Lock + host_writeconfig)',
    'alias "yscale_2" "r14_ys_2;alias r14_y_lock r14_ys_2;r14_hwc"',
    '//#info (zsens_43 | Ingame Schnellwahl Zoom Sens 0.8123 [4:3 STD])',
    'alias "zsens_43" "zoom_sensitivity_ratio 0.8123;r14_hwc"',
    '//#info (zsens_169 | Ingame Schnellwahl Zoom Sens 1.0 [16:9])',
    'alias "zsens_169" "zoom_sensitivity_ratio 1;r14_hwc"',
    `//#info (r14_yaw_dn_mid | MOUSE4 +180 fuer Normal-Sens ${nVal})`,
    `alias "r14_yaw_dn_mid" "yaw ${yN} 1 1"`,
    `//#info (r14_yaw_up_mid | MOUSE4 -180 zurueck fuer Normal-Sens ${nVal})`,
    `alias "r14_yaw_up_mid" "yaw -${yN} 1 1"`,
    `//#info (r14_yaw_dn_low | MOUSE4 +180 fuer Schuss-Sens ${fVal})`,
    `alias "r14_yaw_dn_low" "yaw ${yF} 1 1"`,
    `//#info (r14_yaw_up_low | MOUSE4 -180 zurueck fuer Schuss-Sens ${fVal})`,
    `alias "r14_yaw_up_low" "yaw -${yF} 1 1"`,
    `//#info (r14_yaw_dn_hi | MOUSE4 +180 fuer SPACE-Sens ${sVal})`,
    `alias "r14_yaw_dn_hi" "yaw ${yS} 1 1"`,
    `//#info (r14_yaw_up_hi | MOUSE4 -180 zurueck fuer SPACE-Sens ${sVal})`,
    `alias "r14_yaw_up_hi" "yaw -${yS} 1 1"`,
    `//#info (r14_yaw_dn_kn | MOUSE4 +180 fuer Messer-Sens ${kVal})`,
    `alias "r14_yaw_dn_kn" "yaw ${yK} 1 1"`,
    `//#info (r14_yaw_up_kn | MOUSE4 -180 zurueck fuer Messer-Sens ${kVal})`,
    `alias "r14_yaw_up_kn" "yaw -${yK} 1 1"`,
    `//#info (user_sens_mid | Basis/Normal Sensitivitaet ${nVal} + Y-Scale ${yScale} + MOUSE4 180 Sync)`,
    `alias "user_sens_mid" "sensitivity ${nVal};r14_y_lock;alias r14_m4_dn_cur r14_yaw_dn_mid;alias r14_m4_up_cur r14_yaw_up_mid;alias r14_m4_arm_up r14_m4_latch_mid;user_ch_sens_mid"`,
    `//#info (r14_s033_flat | Flacher Normal-Sens Reset ${nVal} + Y-Scale ${yScale} + MOUSE4 180 Sync)`,
    `alias "r14_s033_flat" "sensitivity ${nVal};r14_y_lock;alias r14_m4_dn_cur r14_yaw_dn_mid;alias r14_m4_up_cur r14_yaw_up_mid;alias r14_m4_arm_up r14_m4_latch_mid"`,
    `//#info (user_sens_low | Schuss/ATTAX Sensitivitaet ${fVal} [${fOn ? 'AN' : 'AUS'}] + Y-Scale ${yScale} + MOUSE4 180 Sync)`,
    `alias "user_sens_low" "sensitivity ${fVal};r14_y_lock;alias r14_m4_dn_cur r14_yaw_dn_low;alias r14_m4_up_cur r14_yaw_up_low;alias r14_m4_arm_up r14_m4_latch_low;user_ch_sens_low"`,
    `//#info (r14_s0405 | SPACE Move Sensitivitaet ${sVal} [${sOn ? 'AN' : 'AUS'}] + Y-Scale ${yScale} + MOUSE4 180 Sync)`,
    `alias "r14_s0405" "sensitivity ${sVal};r14_y_lock;alias r14_m4_dn_cur r14_yaw_dn_hi;alias r14_m4_up_cur r14_yaw_up_hi;alias r14_m4_arm_up r14_m4_latch_hi;user_ch_sens_high"`,
    `//#info (r14_sp_sens_hi | Aktiver SPACE-Sens-Zielwert -> ${sVal})`,
    'alias "r14_sp_sens_hi" "r14_s0405"',
    `//#info (r14_s021 | Messer Sensitivitaet ${kVal} [${kOn ? 'AN' : 'AUS'}] + Y-Scale ${yScale} + MOUSE4 180 Sync)`,
    `alias "r14_s021" "sensitivity ${kVal};r14_y_lock;alias r14_m4_dn_cur r14_yaw_dn_kn;alias r14_m4_up_cur r14_yaw_up_kn;alias r14_m4_arm_up r14_m4_latch_kn"`,
    `//#info (opt_sub_knife_sens_${kOn ? 1 : 0} | Messer-Sens Subfunktion ${kOn ? 'AN' : 'AUS'})`,
    `opt_sub_knife_sens_${kOn ? 1 : 0}`,
    `//#info (opt_mouse4_180_hold_${m4Hold ? 1 : 0} | MOUSE4 Hold +180 / Release -180 exakt zurueck ${m4Hold ? 'AN' : 'AUS'})`,
    `opt_mouse4_180_hold_${m4Hold ? 1 : 0}`,
    '//#info (r14_turn180 | Instant-180-Grad-Turn Kompat-Alias gekoppelt an aktive Sens)',
    'alias "r14_turn180" "r14_m4_dn_cur"',
    '//#info (user_sens_mid | Wendet Basis-Sensitivitaet sofort an)',
    'user_sens_mid',
    '//#info (Echo | Ladebestaetigung user_sens_stages.cfg)',
    `echo >>> [USER/USER_SENS_STAGES.CFG v1.33.7.012 GELADEN: M=${master ? 1 : 0} STD=${nVal} FIRE=${fVal} SPACE=${sVal} KNIFE=${kVal} YSCALE=${yScale} ZOOM=${zoomSens} M4HOLD=${m4Hold ? 1 : 0}] <<<`,
    ''
  ].join('\n');
}

function writeTabletLiveCfg(opts) {
  const txt = [
    '// =============================================================================',
    '// LΞΞ7ΞÐ™ R14 PRO v1.33.7.014[beta] — TABLET LIVE-SYNC (F12 / ROLLEN)',
    `// Aktualisiert: ${new Date().toISOString()}`,
    '// =============================================================================',
    '//#info (cfg/user/user_tablet_live.cfg | Sofortiger Ingame-Abgleich per Taste F12 [links neben DRUCK] oder ROLLEN)',
    '//#info (exec user/user_start_crosshairs.cfg | Laedt alle 5 Crosshair-Slots & AN/AUS-Schalter)',
    'exec user/user_start_crosshairs.cfg',
    '//#info (exec user/user_alt_crosshairs.cfg | Laedt Spezial/ATTAX-Schalter & 7 alternative User-Crosshairs)',
    'exec user/user_alt_crosshairs.cfg',
    '//#info (exec user/user_sens_stages.cfg | Laedt 3-Stufen Sensitivity & AN/AUS-Schalter)',
    'exec user/user_sens_stages.cfg',
    '//#info (exec user/user_rate_live.cfg | Laedt aktive Live-Rate & lorate/midrate/highrate/lanrate)',
    'exec user/user_rate_live.cfg',
    '//#info (r14_hwc | Speichert neuen Stand in CS2 config via host_writeconfig)',
    'r14_hwc',
    '//#info (play | Akustische Bestaetigung fuer Live-Sync)',
    'play ui/panorama/sidemenu_click_01',
    '//#info (echo | Konsolen-Bestaetigung Tablet Live-Sync)',
    'echo >>> [LΞΞ7ΞÐ™ TABLET LIVE-SYNC ANGEWENDET (F12 / ROLLEN) — CROSSHAIRS, SENS & RATE AKTIV] <<<',
    ''
  ].join('\n');
  const targets = (opts && opts.targets) || (HAS_STAGING_CFG ? [STAGING_TABLET_LIVE_CFG, LIVE_TABLET_LIVE_CFG] : [LIVE_TABLET_LIVE_CFG]);
  const written = [];
  for (const fp of targets) {
    try {
      if (fs.existsSync(path.dirname(fp))) {
        fs.writeFileSync(fp, Buffer.from(txt, 'utf8'));
        written.push(fp);
      }
    } catch (_) {}
  }
  return written;
}

function saveSensStages(patch, opts) {
  const cur = loadSensStages();
  const p = patch && typeof patch === 'object' ? patch : {};
  if (p.masterEnabled !== undefined) cur.masterEnabled = Boolean(p.masterEnabled);
  if (p.mouse4HoldBack !== undefined) cur.mouse4HoldBack = Boolean(p.mouse4HoldBack);
  if (p.aspect === '16:9' || p.aspect === '4:3' || p.aspect === 'custom') {
    cur.aspect = p.aspect;
    if (p.aspect === '16:9') {
      if (p.yScale === undefined) cur.yScale = 1.0;
      if (p.zoomSens === undefined) cur.zoomSens = 1.0;
    } else if (p.aspect === '4:3') {
      if (p.yScale === undefined) cur.yScale = 1.5;
      if (p.zoomSens === undefined) cur.zoomSens = 0.8123;
    }
  }
  if (p.yScale !== undefined) cur.yScale = clampYScale(p.yScale, cur.yScale);
  if (p.zoomSens !== undefined) cur.zoomSens = clampZoomSens(p.zoomSens, cur.zoomSens);
  if (p.syncKey) cur.syncKey = String(p.syncKey).replace(/[^A-Z0-9_]/gi, '').slice(0, 16) || cur.syncKey;
  if (p.stages && typeof p.stages === 'object') {
    for (const k of ['normal', 'shoot', 'space', 'knife']) {
      if (p.stages[k]) {
        cur.stages[k] = {
          val: clampSens(p.stages[k].val !== undefined ? p.stages[k].val : cur.stages[k].val, cur.stages[k].val),
          enabled: p.stages[k].enabled !== undefined ? Boolean(p.stages[k].enabled) : cur.stages[k].enabled,
          label: cur.stages[k].label
        };
      }
    }
  }
  cur.version = VERSION;
  cur.updatedAt = new Date().toISOString();
  if (!(opts && opts.skipDisk)) {
    try {
      if (!fs.existsSync(USER_VAULT_DIR)) fs.mkdirSync(USER_VAULT_DIR, { recursive: true });
      fs.writeFileSync(START_SENS_STAGES_JSON, Buffer.from(JSON.stringify(cur, null, 2), 'utf8'));
    } catch (_) {}
  }
  const cfgText = generateSensStagesCfg(cur);
  const writtenCfg = [];
  for (const fp of (HAS_STAGING_CFG ? [STAGING_SENS_STAGES_CFG, LIVE_SENS_STAGES_CFG] : [LIVE_SENS_STAGES_CFG])) {
    try {
      if (fs.existsSync(path.dirname(fp))) {
        fs.writeFileSync(fp, Buffer.from(cfgText, 'utf8'));
        writtenCfg.push(fp);
      }
    } catch (_) {}
  }
  const tabletWritten = writeTabletLiveCfg();
  const lockWritten = ensureDashboardLockCfg();
  return { ok: true, data: cur, writtenCfg, tabletWritten, lockWritten };
}

const CS2_SDR_REGIONS = [
  { id: 'fra', name: 'EU West · Frankfurt', host: '155.133.226.74', code: 'DE' },
  { id: 'sto', name: 'EU North · Stockholm', host: '155.133.252.97', code: 'SE' },
  { id: 'vie', name: 'EU East · Wien', host: '146.66.155.1', code: 'AT' },
  { id: 'waw', name: 'EU Central · Warschau', host: '155.133.230.34', code: 'PL' },
  { id: 'ams', name: 'EU West · Amsterdam', host: '155.133.248.34', code: 'NL' },
  { id: 'mad', name: 'EU South · Madrid', host: '155.133.246.34', code: 'ES' },
  { id: 'iad', name: 'US East · Sterling', host: '162.254.192.66', code: 'US' }
];

function loadServerPickerState() {
  const def = { selected: ['fra', 'vie', 'ams'], blocked: [], updatedAt: new Date().toISOString() };
  try {
    if (fs.existsSync(SERVER_PICKER_JSON)) {
      const p = JSON.parse(fs.readFileSync(SERVER_PICKER_JSON, 'utf8').replace(/^\uFEFF/, ''));
      if (p && Array.isArray(p.selected)) def.selected = p.selected;
      if (p && Array.isArray(p.blocked)) def.blocked = p.blocked;
      if (p && p.updatedAt) def.updatedAt = p.updatedAt;
    }
  } catch (_) {}
  return def;
}

function saveServerPickerState(st) {
  try {
    if (!fs.existsSync(USER_VAULT_DIR)) fs.mkdirSync(USER_VAULT_DIR, { recursive: true });
    st.updatedAt = new Date().toISOString();
    fs.writeFileSync(SERVER_PICKER_JSON, Buffer.from(JSON.stringify(st, null, 2), 'utf8'));
  } catch (_) {}
  return st;
}

function pingHostQuick(host) {
  return new Promise((resolve) => {
    execFile('ping.exe', ['-n', '1', '-w', '650', host], { timeout: 1200, windowsHide: true }, (err, stdout) => {
      const txt = String(stdout || '');
      const m = txt.match(/(?:time|Zeit)[=<]\s*(\d+)\s*ms/i);
      resolve(m ? Number(m[1]) : (err ? null : 1));
    });
  });
}

function ensureDashboardLockCfg() {
  const lockText = [
    '// =============================================================================',
    '// LΞΞ7ΞÐ™ R14 PRO v1.33.7.014[beta] — DASHBOARD-LOCK SOLLZUSTAND',
    '// Wird von LEETED Dashboard / 3x-Regel Auto-Promote verwaltet!',
    '// EINFG (INS) laedt diese Datei + R14_REFRESH.cfg + host_writeconfig',
    '// =============================================================================',
    '//#info (cfg/leeted/R14_DASHBOARD_LOCK.cfg | EINFG stellt exakt den LEETED-Dashboard-Stand wieder her)',
    '//#info (user/user_start_crosshairs.cfg | Start-Crosshairs aus Dashboard)',
    'exec user/user_start_crosshairs.cfg',
    '//#info (user/user_alt_crosshairs.cfg | Spezial+ATTAX-Schalter & 7 alternative User-Crosshairs)',
    'exec user/user_alt_crosshairs.cfg',
    '//#info (user/user_options.cfg | Aktive Dashboard-Optionen & Schalter)',
    'exec user/user_options.cfg',
    '//#info (user/user_sens_stages.cfg | 3-Stufen Sensitivity Dashboard-Stand)',
    'exec user/user_sens_stages.cfg',
    '//#info (user/user_rate_live.cfg | Aktive Live-Rate & lorate/midrate/highrate/lanrate)',
    'exec user/user_rate_live.cfg',
    '//#info (Echo | Dashboard-Lock aktiv)',
    'echo >>> [EINFG: LEETED DASHBOARD-LOCK WIEDERHERGESTELLT & PER host_writeconfig GESICHERT] <<<',
    ''
  ].join('\n');
  const written = [];
  for (const fp of [STAGING_DASHBOARD_LOCK_CFG, LIVE_DASHBOARD_LOCK_CFG]) {
    try {
      const parent = path.dirname(fp);
      if (fs.existsSync(parent)) {
        fs.writeFileSync(fp, Buffer.from(lockText, 'utf8'));
        written.push(fp);
      }
    } catch (_) {}
  }
  return written;
}

function safeAutoGitCommit(commitMsg, relFiles) {
  return new Promise((resolve) => {
    try {
      if (!fs.existsSync(path.join(DEVKITZ_ROOT_DIR, '.git'))) {
        return resolve({ ok: false, skipped: true, reason: 'no .git dir' });
      }
      const files = Array.isArray(relFiles) ? relFiles.filter(Boolean) : [];
      if (!files.length) return resolve({ ok: false, skipped: true, reason: 'no files' });
      execFile('git', ['add', '--', ...files], { cwd: DEVKITZ_ROOT_DIR, timeout: 6000, windowsHide: true }, (addErr) => {
        if (addErr) return resolve({ ok: false, skipped: true, reason: addErr.message });
        execFile('git', ['commit', '--no-verify', '-m', String(commitMsg || 'chore(leeted): dashboard sync').slice(0, 120)], { cwd: DEVKITZ_ROOT_DIR, timeout: 8000, windowsHide: true }, (cErr, stdout, stderr) => {
          resolve({
            ok: !cErr,
            stdout: String(stdout || '').trim().slice(0, 240),
            stderr: String(stderr || '').trim().slice(0, 240)
          });
        });
      });
    } catch (e) {
      resolve({ ok: false, skipped: true, reason: e.message });
    }
  });
}

function saveCrosshairs5(patchOrPayload, opts) {
  const cur = loadCrosshairs5();
  const payload = (patchOrPayload && typeof patchOrPayload === 'object') ? patchOrPayload : {};
  const srcSlots = (payload.slots && typeof payload.slots === 'object') ? payload.slots : payload;
  for (const k of CROSSHAIR_SLOTS) {
    if (srcSlots[k]) cur.slots[k] = sanitizeSlotData(srcSlots[k], cur.slots[k]);
  }
  if (typeof payload.specialAttaxOff === 'boolean') {
    cur.specialAttaxOff = payload.specialAttaxOff;
  }
  if (payload.altSlots && typeof payload.altSlots === 'object') {
    if (!cur.altSlots) cur.altSlots = getDefaultAltCrosshairs7();
    for (const ak of ALT_CROSSHAIR_SLOTS) {
      if (payload.altSlots[ak]) cur.altSlots[ak] = sanitizeSlotData(payload.altSlots[ak], cur.altSlots[ak]);
    }
  }
  cur.version = VERSION;
  cur.updatedAt = new Date().toISOString();
  const skipDisk = Boolean(opts && opts.skipDisk);
  const jsonTargets = skipDisk ? [] : [START_CROSSHAIRS_JSON];
  const cfgTargets = (opts && opts.cfgTargets) || (skipDisk ? [] : (HAS_STAGING_CFG ? [STAGING_START_CROSS_CFG, LIVE_START_CROSS_CFG] : [LIVE_START_CROSS_CFG]));
  const altCfgTargets = (opts && opts.altCfgTargets) || (skipDisk ? [] : (HAS_STAGING_CFG ? [STAGING_ALT_CROSS_CFG, LIVE_ALT_CROSS_CFG] : [LIVE_ALT_CROSS_CFG]));
  try {
    if (jsonTargets.length) {
      if (!fs.existsSync(USER_VAULT_DIR)) fs.mkdirSync(USER_VAULT_DIR, { recursive: true });
      fs.writeFileSync(START_CROSSHAIRS_JSON, Buffer.from(JSON.stringify(cur, null, 2), 'utf8'));
    }
  } catch (_) {}
  const cfgText = generateStartCrosshairsCfg(cur);
  const altCfgText = generateAltCrosshairsCfg(cur);
  const writtenCfg = [];
  for (const fp of cfgTargets) {
    try {
      if (fs.existsSync(path.dirname(fp))) {
        fs.writeFileSync(fp, Buffer.from(cfgText, 'utf8'));
        writtenCfg.push(fp);
      }
    } catch (_) {}
  }
  for (const fp of altCfgTargets) {
    try {
      if (fs.existsSync(path.dirname(fp))) {
        fs.writeFileSync(fp, Buffer.from(altCfgText, 'utf8'));
        writtenCfg.push(fp);
      }
    } catch (_) {}
  }
  const lockWritten = (opts && opts.skipLock) ? [] : ensureDashboardLockCfg();
  const tabletWritten = (opts && opts.skipLock) ? [] : writeTabletLiveCfg();
  return {
    ok: true,
    data: cur,
    writtenCfg,
    lockWritten,
    tabletWritten,
    byteSize: Buffer.byteLength(cfgText, 'utf8'),
    altByteSize: Buffer.byteLength(altCfgText, 'utf8')
  };
}

function resolveAdaptiveStateFile(bodyOrParams) {
  const custom = bodyOrParams && bodyOrParams.stateFile ? String(bodyOrParams.stateFile) : '';
  if (custom && path.isAbsolute(custom) && custom.toLowerCase().endsWith('.json')) {
    return custom;
  }
  return ADAPTIVE_3X_JSON;
}

function loadAdaptive3x(filePath) {
  const fp = filePath || ADAPTIVE_3X_JSON;
  const def = {
    version: VERSION,
    updatedAt: new Date().toISOString(),
    threshold: 3,
    baseline: {
      opt_extra_tick: 1,
      opt_ragdolls_kills: 1,
      opt_sneak_space_info: 1,
      opt_kontrast_verdeckung: 1,
      opt_nvidia_reflex: 2,
      videoPreset: 'ULTIMATE',
      ratePreset: 'LOW',
      targetFreq: 999
    },
    streaks: {},
    promotedHistory: []
  };
  try {
    if (fs.existsSync(fp)) {
      const parsed = JSON.parse(fs.readFileSync(fp, 'utf8').replace(/^\uFEFF/, ''));
      if (parsed && typeof parsed === 'object') {
        return {
          ...def,
          ...parsed,
          baseline: { ...def.baseline, ...(parsed.baseline || {}) },
          streaks: (parsed.streaks && typeof parsed.streaks === 'object') ? parsed.streaks : {},
          promotedHistory: Array.isArray(parsed.promotedHistory) ? parsed.promotedHistory : []
        };
      }
    }
  } catch (_) {}
  return def;
}

function saveAdaptive3x(state, filePath) {
  const fp = filePath || ADAPTIVE_3X_JSON;
  try {
    const dir = path.dirname(fp);
    if (!fs.existsSync(dir)) fs.mkdirSync(dir, { recursive: true });
    state.updatedAt = new Date().toISOString();
    fs.writeFileSync(fp, Buffer.from(JSON.stringify(state, null, 2), 'utf8'));
    return true;
  } catch (_) {
    return false;
  }
}

async function applyAdaptivePromotion(key, val, stateFile) {
  const isProdState = path.resolve(stateFile) === path.resolve(ADAPTIVE_3X_JSON);
  if (!isProdState) return { appliedToProd: false, git: { ok: false, skipped: true, reason: 'isolated stateFile' } };
  if (/^opt_[a-z0-9_]+$/i.test(key)) {
    writeCfgOptionsMap({ [key]: val });
    ensureDashboardLockCfg();
  } else if (['videoPreset', 'ratePreset', 'targetFreq', 'playerContrast', 'reflexMode', 'cs2ExtraTick', 'cs2KillRagdolls'].includes(key)) {
    await updateLiveSettings({ [key]: val });
  }
  const gitRes = await safeAutoGitCommit(`feat(adaptive-3x): auto-promote ${key}=${val} after 3x`, [
    '01_PROJECTS/LEETED_R14_STAGING/cfg/user/user_options.cfg',
    '01_PROJECTS/LEETED_R14_STAGING/cfg/leeted/R14_DASHBOARD_LOCK.cfg'
  ]);
  return { appliedToProd: true, git: gitRes };
}

async function observeAdaptive3x(body) {
  const fp = resolveAdaptiveStateFile(body);
  const state = loadAdaptive3x(fp);
  const threshold = Number(state.threshold) >= 2 ? Number(state.threshold) : 3;
  const changes = Array.isArray(body.changes)
    ? body.changes
    : (body.key !== undefined ? [{ key: body.key, value: body.value }] : []);
  const promoted = [];

  for (const item of changes) {
    const key = String((item && item.key) || '').trim().replace(/[^A-Za-z0-9_.\-]/g, '');
    if (!key) continue;
    const val = item.value;
    const valStr = JSON.stringify(val);
    const hasBase = Object.prototype.hasOwnProperty.call(state.baseline, key);
    const baseStr = hasBase ? JSON.stringify(state.baseline[key]) : null;

    if (hasBase && valStr === baseStr) {
      delete state.streaks[key];
      continue;
    }
    const prev = state.streaks[key];
    if (prev && JSON.stringify(prev.value) === valStr) {
      prev.count = Number(prev.count || 0) + 1;
      prev.lastSeen = new Date().toISOString();
    } else {
      state.streaks[key] = { value: val, count: 1, firstSeen: new Date().toISOString(), lastSeen: new Date().toISOString() };
    }
    if (state.streaks[key].count >= threshold) {
      const oldBase = state.baseline[key];
      state.baseline[key] = val;
      const promoRes = await applyAdaptivePromotion(key, val, fp);
      const entry = {
        key,
        oldValue: oldBase !== undefined ? oldBase : null,
        newValue: val,
        promotedAt: new Date().toISOString(),
        appliedToProd: promoRes.appliedToProd,
        git: promoRes.git
      };
      state.promotedHistory.unshift(entry);
      state.promotedHistory = state.promotedHistory.slice(0, 30);
      delete state.streaks[key];
      promoted.push(entry);
    }
  }
  saveAdaptive3x(state, fp);
  return { ok: true, stateFile: fp, promoted, state };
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
  if (ext === '.md' || ext === '.txt') return 'text/plain; charset=utf-8';
  if (ext === '.pdf') return 'application/pdf';
  if (ext === '.mp4') return 'video/mp4';
  if (ext === '.webp') return 'image/webp';
  if (ext === '.svg') return 'image/svg+xml';
  if (ext === '.png') return 'image/png';
  return 'application/octet-stream';
}

function resolveHandbookFile(rawRel) {
  let cleanRel = '';
  try { cleanRel = decodeURIComponent(String(rawRel || '')); } catch (_) { return null; }
  cleanRel = cleanRel.replace(/\\/g, '/').replace(/^\/+/, '');
  if (!cleanRel || cleanRel.includes('..') || cleanRel.includes('\0')) return null;
  for (const base of HANDBOOKS_DIRS) {
    if (!fs.existsSync(base)) continue;
    const resolvedBase = path.resolve(base);
    const full = path.resolve(path.join(resolvedBase, cleanRel));
    if (!full.startsWith(resolvedBase + path.sep) && full !== resolvedBase) continue;
    if (fs.existsSync(full) && fs.statSync(full).isFile()) return full;
  }
  return null;
}

function listHandbooksCatalog() {
  const seenPdfs = new Set();
  const seenCh = new Set();
  const seenVid = new Set();
  const pdfs = [];
  const chapters = [];
  const videos = [];
  for (const base of HANDBOOKS_DIRS) {
    if (!fs.existsSync(base)) continue;
    for (const f of fs.readdirSync(base)) {
      const fp = path.join(base, f);
      if (fs.statSync(fp).isFile() && /\.(pdf|html)$/i.test(f) && !seenPdfs.has(f)) {
        seenPdfs.add(f);
        pdfs.push({ file: f, url: `/handbooks/${encodeURIComponent(f)}`, sizeBytes: fs.statSync(fp).size });
      }
    }
    const chDir = path.join(base, 'chapters');
    if (fs.existsSync(chDir)) {
      for (const f of fs.readdirSync(chDir).sort()) {
        if (/\.md$/i.test(f) && !seenCh.has(f)) {
          seenCh.add(f);
          chapters.push({ file: `chapters/${f}`, name: f, url: `/handbooks/chapters/${encodeURIComponent(f)}` });
        }
      }
    }
    const vDir = path.join(base, 'videos');
    if (fs.existsSync(vDir)) {
      for (const f of fs.readdirSync(vDir).sort()) {
        if (/\.mp4$/i.test(f) && !seenVid.has(f)) {
          seenVid.add(f);
          videos.push({ file: `videos/${f}`, name: f, url: `/handbooks/videos/${encodeURIComponent(f)}` });
        }
      }
    }
  }
  return { ok: true, dirs: HANDBOOKS_DIRS.filter((d) => fs.existsSync(d)), docs: pdfs, chapters, videos };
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
        const lanIps = getLanIps();
        const lanIp = lanIps[0] || getLanIp();
        const snap = buildSettingsSnapshot(reg);
        return sendJson(res, 200, {
          ok: true,
          brand: `${BRAND_LOGO} · LEETERM[WEB]™*`,
          logo: BRAND_LOGO,
          version: VERSION,
          releaseTarget: RELEASE_TARGET,
          port,
          loopback: isLoopback(req),
          lanControlAllowed: isTrustedLanOrLoopback(req),
          lanIps,
          syncKey: 'F12 (links neben DRUCK) / ROLLEN',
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
        if (!isTrustedLanOrLoopback(req)) {
          return sendJson(res, 403, { ok: false, error: 'LAN / Loopback only' });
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

        if (act === 'rollback') {
          const id = String(body.id || '');
          const versionId = String(body.versionId || '');
          const found = store.profiles.find((p) => p.id === id);
          if (!found) {
            return sendJson(res, 404, { ok: false, error: `Profile '${id}' not found` });
          }
          const hist = Array.isArray(found.history) ? found.history : [];
          const ver = hist.find((h) => h.versionId === versionId) || hist[0];
          if (!ver || !ver.settings) {
            return sendJson(res, 404, { ok: false, error: 'Version snapshot not found' });
          }
          found.settings = { ...ver.settings, activeProfile: found.id };
          found.updatedAt = new Date().toISOString();
          saveSetupProfiles(store);
          const appliedRes = await updateLiveSettings({ ...found.settings, activeProfile: found.id });
          return sendJson(res, 200, {
            ok: true,
            activeProfile: found.id,
            rolledBackTo: ver.versionId,
            settings: appliedRes.settings,
            profile: found,
            profiles: store.profiles
          });
        }

        const liveNow = buildSettingsSnapshot(reg);
        const cleanName = String(body.name || 'Mein Setup Profil').trim().slice(0, 48) || 'Mein Setup Profil';
        const rawId = body.id ? String(body.id) : `USR_${cleanName.toUpperCase().replace(/[^A-Z0-9]+/g, '_').replace(/^_|_$/g, '').slice(0, 24) || Date.now()}`;
        const profId = rawId.replace(/[^A-Za-z0-9_\-.]/g, '_');
        const nextSettings = { ...liveNow, ...(body.settings || {}), activeProfile: profId };
        const existingIdx = store.profiles.findIndex((p) => p.id === profId);
        const existing = existingIdx >= 0 ? store.profiles[existingIdx] : null;
        const prevHist = (existing && Array.isArray(existing.history)) ? existing.history.slice(0, 14) : [];
        const versionId = `v${prevHist.length + 1}-${Date.now().toString(36)}`;
        const snapEntry = {
          versionId,
          savedAt: new Date().toISOString(),
          note: String(body.note || (existing ? 'Update' : 'Initial')).slice(0, 64),
          settings: nextSettings
        };
        const entry = {
          id: profId,
          name: cleanName,
          builtin: Boolean(existing && existing.builtin),
          updatedAt: snapEntry.savedAt,
          versionId,
          history: [snapEntry, ...prevHist].slice(0, 15),
          settings: nextSettings
        };
        if (existingIdx >= 0) store.profiles[existingIdx] = entry;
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
        if (!isTrustedLanOrLoopback(req)) {
          return sendJson(res, 403, { ok: false, error: 'LAN / Loopback only' });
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

      if (pathname === '/api/focus' && req.method === 'POST') {
        if (!isLoopback(req)) {
          return sendJson(res, 403, { ok: false, error: 'Loopback only' });
        }
        if (typeof opts.onAction === 'function') {
          await Promise.resolve(opts.onAction('focus', {}));
        }
        return sendJson(res, 200, { ok: true, focused: true });
      }

      if (pathname === '/api/gamemode-guard' && (req.method === 'GET' || req.method === 'POST')) {
        if (req.method === 'POST' && !isTrustedLanOrLoopback(req)) {
          return sendJson(res, 403, { ok: false, error: 'LAN / Loopback only' });
        }
        const psArgs = req.method === 'GET' ? ['-Mode', 'gamemode_guard', '-ReadOnlyGuard'] : ['-Mode', 'gamemode_guard'];
        const r = await runEngineFile(psArgs, 15000);
        let parsed = null;
        if (r.stdout) {
          const lines = r.stdout.split(/\r?\n/).filter(Boolean);
          for (let i = lines.length - 1; i >= 0; i--) {
            try {
              const obj = JSON.parse(lines[i]);
              if (obj && obj.type === 'gamemode_guard') { parsed = obj; break; }
            } catch (_) {}
          }
        }
        if (parsed) return sendJson(res, 200, parsed);
        return sendJson(res, 500, { ok: false, error: 'Guard check failed', raw: r.stdout.slice(0, 400) });
      }

      if (pathname === '/api/autoupdate' && req.method === 'GET') {
        if (reqUrl.searchParams.get('check') === '1') {
          const chk = await autoUpdater.checkForUpdates();
          return sendJson(res, chk.ok ? 200 : 502, chk);
        }
        return sendJson(res, 200, Object.assign({ ok: true }, autoUpdater.loadState()));
      }

      if (pathname === '/api/autoupdate' && req.method === 'POST') {
        if (!isLoopback(req)) {
          return sendJson(res, 403, { ok: false, error: 'Loopback only' });
        }
        const body = await parseJsonBody(req);
        const act = String(body.action || 'check').toLowerCase();
        if (act === 'set_auto') {
          return sendJson(res, 200, autoUpdater.setAutoUpdateEnabled(Boolean(body.enabled)));
        }
        if (act === 'sync') {
          const syncRes = await autoUpdater.syncFromGitHub({ force: Boolean(body.force) });
          if (syncRes.ok && syncRes.updated && syncRes.updated.length && typeof opts.onAutoUpdateApplied === 'function') {
            opts.onAutoUpdateApplied(syncRes);
          }
          return sendJson(res, syncRes.ok ? 200 : 502, syncRes);
        }
        const chk = await autoUpdater.checkForUpdates();
        return sendJson(res, chk.ok ? 200 : 502, chk);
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

      if (pathname === '/api/crosshairs' && req.method === 'GET') {
        const data = loadCrosshairs5();
        return sendJson(res, 200, { ok: true, ...data, cfgFile: STAGING_START_CROSS_CFG });
      }

      if (pathname === '/api/crosshairs' && req.method === 'POST') {
        if (!isTrustedLanOrLoopback(req)) {
          return sendJson(res, 403, { ok: false, error: 'LAN / Loopback only' });
        }
        const body = await parseJsonBody(req);
        let patch = body;
        if (body && body.quickApply && body.quickApply.preset) {
          const ts = body.quickApply.targetSlot;
          if (ALT_CROSSHAIR_SLOTS.includes(ts)) {
            patch = { altSlots: { [ts]: body.quickApply.preset } };
          } else {
            const targetSlot = CROSSHAIR_SLOTS.includes(ts) ? ts : 'normal';
            patch = { slots: { [targetSlot]: body.quickApply.preset } };
          }
        }
        const resSave = saveCrosshairs5(patch, {
          skipDisk: Boolean(body.dryRun),
          skipLock: Boolean(body.dryRun)
        });
        let gitRes = { ok: false, skipped: true };
        if (!body.dryRun && body.autoGit !== false) {
          gitRes = await safeAutoGitCommit('feat(crosshairs): update 5+7 crosshairs via UI/tablet', [
            '01_PROJECTS/LEETED_R14_STAGING/cfg/user/user_start_crosshairs.cfg',
            '01_PROJECTS/LEETED_R14_STAGING/cfg/user/user_alt_crosshairs.cfg',
            '01_PROJECTS/LEETED_R14_STAGING/cfg/user/user_tablet_live.cfg',
            '01_PROJECTS/LEETED_R14_STAGING/cfg/leeted/R14_DASHBOARD_LOCK.cfg'
          ]);
        }
        return sendJson(res, 200, { ...resSave, syncKey: 'F12 / ROLLEN', git: gitRes });
      }

      if (pathname === '/api/sens-profiles' && req.method === 'GET') {
        return sendJson(res, 200, { ok: true, ...loadSensStages(), cfgFile: STAGING_SENS_STAGES_CFG });
      }

      if (pathname === '/api/sens-profiles' && req.method === 'POST') {
        if (!isTrustedLanOrLoopback(req)) {
          return sendJson(res, 403, { ok: false, error: 'LAN / Loopback only' });
        }
        const body = await parseJsonBody(req);
        const rSens = saveSensStages(body, { skipDisk: Boolean(body.dryRun) });
        return sendJson(res, 200, { ...rSens, syncKey: 'F12 / ROLLEN' });
      }

      if (pathname === '/api/server-picker' && req.method === 'GET') {
        const spState = loadServerPickerState();
        const doPing = reqUrl.searchParams.get('ping') === '1';
        const regions = await Promise.all(CS2_SDR_REGIONS.map(async (reg) => ({
          ...reg,
          pingMs: doPing ? await pingHostQuick(reg.host) : null,
          selected: spState.selected.includes(reg.id),
          blocked: spState.blocked.includes(reg.id)
        })));
        return sendJson(res, 200, {
          ok: true,
          exeExists: fs.existsSync(SERVER_PICKER_EXE),
          state: spState,
          regions
        });
      }

      if (pathname === '/api/server-picker' && req.method === 'POST') {
        if (!isTrustedLanOrLoopback(req)) {
          return sendJson(res, 403, { ok: false, error: 'LAN / Loopback only' });
        }
        const body = await parseJsonBody(req);
        if (body.action === 'open_app') {
          const r = runStandaloneAction('server_picker', body);
          return sendJson(res, r.ok ? 200 : 400, r);
        }
        const cur = loadServerPickerState();
        if (Array.isArray(body.selected)) cur.selected = body.selected.map(String);
        if (Array.isArray(body.blocked)) cur.blocked = body.blocked.map(String);
        saveServerPickerState(cur);
        return sendJson(res, 200, { ok: true, state: cur });
      }

      if (pathname === '/api/adaptive-3x' && req.method === 'GET') {
        const sf = resolveAdaptiveStateFile({ stateFile: reqUrl.searchParams.get('stateFile') || '' });
        const st = loadAdaptive3x(sf);
        return sendJson(res, 200, { ok: true, stateFile: sf, state: st });
      }

      if (pathname === '/api/adaptive-3x' && req.method === 'POST') {
        if (!isTrustedLanOrLoopback(req)) {
          return sendJson(res, 403, { ok: false, error: 'LAN / Loopback only' });
        }
        const body = await parseJsonBody(req);
        const act = String(body.action || 'observe').toLowerCase();
        const sf = resolveAdaptiveStateFile(body);
        if (act === 'reset_ein_fg') {
          const st = loadAdaptive3x(sf);
          st.streaks = {};
          st.lastEinFgReset = new Date().toISOString();
          saveAdaptive3x(st, sf);
          const isProd = path.resolve(sf) === path.resolve(ADAPTIVE_3X_JSON);
          const lockWritten = isProd ? ensureDashboardLockCfg() : [];
          return sendJson(res, 200, { ok: true, action: 'reset_ein_fg', stateFile: sf, lockWritten, state: st });
        }
        const obsRes = await observeAdaptive3x(body);
        return sendJson(res, 200, obsRes);
      }

      if (pathname === '/api/cfg-options' && req.method === 'GET') {
        const st = readCfgOptionsMap();
        return sendJson(res, 200, { ok: true, ...st });
      }

      if (pathname === '/api/cfg-options' && req.method === 'POST') {
        if (!isTrustedLanOrLoopback(req)) {
          return sendJson(res, 403, { ok: false, error: 'LAN / Loopback only' });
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
            opt_sneak_space_info: 1,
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
        writeTabletLiveCfg();
        if (patch.opt_extra_tick !== undefined || patch.opt_ragdolls_kills !== undefined) {
          await updateLiveSettings({
            cs2ExtraTick: patch.opt_extra_tick,
            cs2KillRagdolls: patch.opt_ragdolls_kills
          });
        }
        const st = readCfgOptionsMap();
        return sendJson(res, 200, { ok: true, writeResult: wRes, ...st });
      }

      if (pathname === '/api/handbooks' && req.method === 'GET') {
        return sendJson(res, 200, listHandbooksCatalog());
      }

      if (pathname.startsWith('/handbooks/') && (req.method === 'GET' || req.method === 'HEAD')) {
        const hbFile = resolveHandbookFile(pathname.slice('/handbooks/'.length));
        if (!hbFile) {
          res.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8', 'Access-Control-Allow-Origin': '*' });
          return res.end(`${BRAND_LOGO} · Handbook file not found`);
        }
        const st = fs.statSync(hbFile);
        const total = st.size;
        const mime = mimeFor(hbFile);
        const range = req.headers && req.headers.range;
        if (range && /^bytes=/i.test(range)) {
          const m = range.match(/bytes=(\d*)-(\d*)/i);
          let start = m && m[1] ? parseInt(m[1], 10) : 0;
          let end = m && m[2] ? parseInt(m[2], 10) : Math.min(total - 1, start + 1024 * 1024 * 4 - 1);
          if (!Number.isFinite(start) || start < 0) start = 0;
          if (!Number.isFinite(end) || end >= total) end = total - 1;
          if (start > end || start >= total) {
            res.writeHead(416, { 'Content-Range': `bytes */${total}` });
            return res.end();
          }
          res.writeHead(206, {
            'Content-Type': mime,
            'Content-Range': `bytes ${start}-${end}/${total}`,
            'Accept-Ranges': 'bytes',
            'Content-Length': (end - start) + 1,
            'Access-Control-Allow-Origin': '*',
            'Cache-Control': 'no-cache'
          });
          if (req.method === 'HEAD') return res.end();
          return fs.createReadStream(hbFile, { start, end }).pipe(res);
        }
        res.writeHead(200, {
          'Content-Type': mime,
          'Content-Length': total,
          'Accept-Ranges': 'bytes',
          'Access-Control-Allow-Origin': '*',
          'Cache-Control': 'no-cache'
        });
        if (req.method === 'HEAD') return res.end();
        return fs.createReadStream(hbFile).pipe(res);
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
