// ============================================================================
// LEETED SETUP v1.33.7.77 PRO — Electron Main — LEETED™ | Eine DkZ™ Entwicklung.
// - DkZ_LEETED Standard-Design v4.0 (Dunkel · Hell · Matrix Neon-Lime #b6ff00)
// - Grafisches Rechtsklick-Menü unten in der Startleiste (System Tray) im DkZ_LEETED Look!
// - Startet beim PC-Start als Administrator (+ Steam im Autostart)
// - Klick auf X schließt NICHT, sondern minimiert unzerstörbar in die Taskleiste unten rechts (System Tray)
// - Live Mid-Match Bandbreite (Rate) & Live TTL-Kalibrierung im UI + Grafischen Tray-Menü
// - Stecknadel (Pin: FIXIERT / Permanent vs. TEMPORÄR / Match-Only + Always-On-Top)
// - 4-Sekunden Kernel Mouse 1:1 Watchdog (Mausbeschleunigung geht NIE WIEDER an!)
// - Direktverweise (CS2 CFG, Userdata 52645/730, practice.cfg, taktik.html, NotebookLM)
// - Programme & Tools Menü (Ausgegraut wenn nicht installiert -> 1-Klick Client-Install via GitHub/npm)
// ============================================================================
const { app, BrowserWindow, ipcMain, Tray, nativeImage, shell, screen } = require('electron');
const { spawn, execSync, exec } = require('child_process');
const path = require('path');
const fs = require('fs');
const os = require('os');
const http = require('http');

// Zero-GPU / 0 MB VRAM für die Desktop-Suite (volle RTX 2060 SUPER Leistung für CS2!)
app.disableHardwareAcceleration();

// ============================================================================
// SINGLE-INSTANCE CROSS-INTEGRITY FOCUS + AUTO-ADMIN ELEVATION (NUR wxr.on1!)
// ============================================================================
function tryFocusRunningInstanceSync() {
  try {
    const out = execSync('tasklist /FI "IMAGENAME eq LEETED_wxr.on1.exe" /FO CSV /NH', {
      encoding: 'utf8',
      stdio: ['ignore', 'pipe', 'ignore'],
      windowsHide: true
    });
    const myPid = String(process.pid);
    const otherPids = out.split(/\r?\n/)
      .map(l => l.trim())
      .filter(Boolean)
      .map(l => l.split(',').map(c => c.replace(/^"|"$/g, '')))
      .filter(cols => cols[0] && cols[0].toLowerCase() === 'leeted_wxr.on1.exe' && cols[1] && cols[1] !== myPid);
    if (otherPids.length === 0) return false;
    // Zweite Instanz erkannt -> bestehendes Fenster per Loopback /api/focus aktivieren und sofort beenden
    try {
      const req = http.request({
        hostname: '127.0.0.1',
        port: 1337,
        path: '/api/focus',
        method: 'POST',
        timeout: 600,
        headers: { 'Content-Length': 0 }
      }, () => { app.exit(0); });
      req.on('error', () => { app.exit(0); });
      req.on('timeout', () => { req.destroy(); app.exit(0); });
      req.end();
      setTimeout(() => app.exit(0), 650);
    } catch {
      app.exit(0);
    }
    return true;
  } catch {
    return false;
  }
}

function isRunningAsAdmin() {
  try {
    execSync('net session', { stdio: 'ignore', windowsHide: true });
    return true;
  } catch {
    return false;
  }
}

function ensureAdminOrRelaunch() {
  if (process.env.LEETED_NO_ELEVATE === '1') return true;
  if (tryFocusRunningInstanceSync()) return false;
  if (isRunningAsAdmin()) return true;
  try {
    // 1. Versuch: Über den EINZIGEN registrierten Highest-RunLevel Scheduled Task (wxr.on1)
    execSync('schtasks /run /tn "DEVKiTZ_LEETED_wxr_on1_Admin_Boot"', { stdio: 'ignore', windowsHide: true });
    app.exit(0);
    return false;
  } catch {
    try {
      // 2. Fallback: UAC RunAs Elevation auf die eigene Exe (niemals auf eine Alt-Version!)
      const exe = process.execPath;
      const cwd = path.dirname(exe);
      spawn('powershell.exe', [
        '-NoProfile', '-WindowStyle', 'Hidden', '-Command',
        `Start-Process -FilePath '${exe.replace(/'/g, "''")}' -WorkingDirectory '${cwd.replace(/'/g, "''")}' -Verb RunAs`
      ], { detached: true, stdio: 'ignore', windowsHide: true }).unref();
      app.exit(0);
      return false;
    } catch {
      return true;
    }
  }
}

if (!ensureAdminOrRelaunch()) {
  setTimeout(() => process.exit(0), 750);
}

let win = null;
let tray = null;
let trayWin = null;
let currentRate = 'LOW';
let currentTTL = 58;
let currentThreads = 7;
let isPinFixed = true;
let isAlwaysOnTop = false;
let currentTheme = 'dark';
let currentLang = 'de';
let currentHealth = 100;
let watchdogRunning = false;
let discordWin = null;
let gameModeWin = null;
let leetermWebWin = null;
let gameModeAllowClose = false;
let isAppQuitting = false;
let leetermServerHandle = null;
let cs2WatchTimer = null;
let cs2AutoMinimized = false;
let gmGuardTimer = null;
let cleanLaunchBusyUntil = 0;

function sendToUI(obj) {
  if (win && !win.isDestroyed()) {
    win.webContents.send('engine', obj);
  }
  if (gameModeWin && !gameModeWin.isDestroyed()) {
    gameModeWin.webContents.send('engine', obj);
  }
}

function focusPrimaryWindow() {
  if (gameModeWin && !gameModeWin.isDestroyed()) {
    if (gameModeWin.isMinimized()) gameModeWin.restore();
    gameModeWin.show();
    gameModeWin.focus();
    return;
  }
  if (win && !win.isDestroyed()) {
    if (win.isMinimized()) win.restore();
    win.show();
    win.focus();
  }
}

function runAutoUpdateCycle(isManual = false) {
  try {
    const updCandidates = [
      path.join(__dirname, 'scripts', 'leeted-autoupdate.js'),
      path.join(process.resourcesPath || '', 'scripts', 'leeted-autoupdate.js')
    ];
    const updFile = updCandidates.find(p => p && fs.existsSync(p));
    if (!updFile) return;
    const upd = require(updFile);
    const st = upd.loadState();
    if (!isManual && !st.autoUpdateEnabled) return;
    upd.syncFromGitHub({ force: false }).then((res) => {
      sendToUI({ type: 'autoupdate', ...res });
      if (res && res.ok && res.updated && res.updated.length > 0 && res.rendererReload) {
        if (win && !win.isDestroyed()) win.webContents.reloadIgnoringCache();
        if (gameModeWin && !gameModeWin.isDestroyed()) gameModeWin.webContents.reloadIgnoringCache();
        if (trayWin && !trayWin.isDestroyed()) trayWin.webContents.reloadIgnoringCache();
      }
    }).catch(() => {});
  } catch (_) {}
}

function launchCleanCs2(withGameMode = false) {
  const now = Date.now();
  if (now < cleanLaunchBusyUntil) {
    sendToUI({ type: 'raw', text: (currentLang === 'en' ? '[CLEAN + CS2] Already starting...' : '[CLEAN + CS2] Start läuft bereits...') });
    return false;
  }
  const ps1 = resolveCleanStartPs1();
  if (!ps1) {
    sendToUI({ type: 'warn', text: '[CLEAN + CS2 FEHLT] dkz-cs2-clean-start.ps1 wurde nicht gefunden!' });
    return false;
  }
  cleanLaunchBusyUntil = now + 6000;
  const args = ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ps1];
  if (withGameMode) args.push('-GameMode');
  const ps = spawn('powershell.exe', args, { windowsHide: true });
  sendToUI({
    type: 'raw',
    text: (withGameMode
      ? (currentLang === 'en' ? '[GAME MODE + CS2] Starting clean non-elevated launch (App 730)...' : '[GAME MODE + CS2] Starte Clean-Launch im User-Token (App 730)...')
      : (currentLang === 'en' ? '[CLEAN + CS2] Starting clean non-elevated launch (App 730)...' : '[CLEAN + CS2] Starte Clean-Launch im User-Token (App 730)...'))
  });
  ps.stdout.on('data', d => {
    d.toString().split(/\r?\n/).map(l => l.trim()).filter(Boolean).forEach(line => {
      try {
        const parsed = JSON.parse(line);
        sendToUI(parsed);
      } catch {
        sendToUI({ type: 'raw', text: line });
      }
    });
  });
  ps.stderr.on('data', d => {
    const t = d.toString().trim();
    if (t) sendToUI({ type: 'warn', text: t });
  });
  ps.on('close', code => {
    cleanLaunchBusyUntil = 0;
    sendToUI({ type: 'raw', text: `[CLEAN + CS2] Abschluss (Exit ${code}).` });
  });
  return true;
}

function stopGameModeGuardLoop() {
  if (gmGuardTimer) {
    clearInterval(gmGuardTimer);
    gmGuardTimer = null;
  }
}

function startGameModeGuardLoop() {
  stopGameModeGuardLoop();
  gmGuardTimer = setInterval(() => {
    if (!gameModeWin || gameModeWin.isDestroyed()) {
      stopGameModeGuardLoop();
      return;
    }
    exec('tasklist /FI "IMAGENAME eq cs2.exe" /NH', { windowsHide: true }, (err, stdout) => {
      if (!err && stdout && String(stdout).toLowerCase().includes('cs2.exe')) return;
      runEngine('gamemode_guard', '', currentRate);
    });
  }, 45000);
}

app.on('before-quit', () => {
  isAppQuitting = true;
  gameModeAllowClose = true;
});

const gotLock = app.requestSingleInstanceLock();
if (!gotLock) {
  app.quit();
} else {
  app.on('second-instance', () => {
    focusPrimaryWindow();
  });
}

function enginePath() {
  const pApp = path.join(__dirname, 'scripts', 'LEETED_Engine.ps1');
  if (fs.existsSync(pApp)) return pApp;
  return path.join(process.resourcesPath || '', 'scripts', 'LEETED_Engine.ps1');
}

function displayEnginePath() {
  const p1 = path.join(process.resourcesPath || '', 'scripts', '_display_engine.ps1');
  if (fs.existsSync(p1)) return p1;
  return path.join(__dirname, 'scripts', '_display_engine.ps1');
}

function gitVaultPath() {
  const p1 = path.join(__dirname, 'scripts', 'LEETED_GitVault.ps1');
  if (fs.existsSync(p1)) return p1;
  return path.join(process.resourcesPath || '', 'scripts', 'LEETED_GitVault.ps1');
}

function runGitVault(action = 'status', extra = {}) {
  const args = ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', gitVaultPath(), '-Action', action];
  if (extra.commitHash) args.push('-CommitHash', String(extra.commitHash));
  if (extra.accountId) args.push('-AccountId', String(extra.accountId));
  if (extra.debugNote) args.push('-DebugNote', String(extra.debugNote));
  if (extra.stateJson) args.push('-StateJson', String(extra.stateJson));
  const ps = spawn('powershell.exe', args, { windowsHide: true });
  ps.stdout.on('data', d => {
    d.toString().split(/\r?\n/).filter(Boolean).forEach(line => {
      try {
        const parsed = JSON.parse(line);
        sendToUI(parsed);
      } catch {}
    });
  });
}

function getTrayStatePayload() {
  return {
    rate: currentRate,
    ttl: currentTTL,
    threads: currentThreads,
    pinned: isPinFixed,
    alwaysOnTop: isAlwaysOnTop,
    theme: currentTheme,
    lang: currentLang,
    health: currentHealth
  };
}

function broadcastTrayState() {
  if (tray) {
    const pinLbl = currentLang === 'en'
      ? (isPinFixed ? 'PINNED' : 'TEMPORARY')
      : (isPinFixed ? 'FIXIERT' : 'TEMPORÄR');
    tray.setToolTip(`LEETED v1.33.7.77 PRO · Rate: ${currentRate} · TTL: ${currentTTL} · ${pinLbl} · Mouse 1:1 Watchdog`);
    tray.setImage(createLeetedTrayIcon(currentTheme));
  }
  if (trayWin && !trayWin.isDestroyed()) {
    trayWin.webContents.send('tray-state', getTrayStatePayload());
  }
}

function runEngine(mode, include, rate, extra = {}) {
  if (rate) currentRate = rate;
  if (String(mode || '').startsWith('backup')) {
    const bScript = [
      path.join(__dirname, 'scripts', 'LEETED_Backup.ps1'),
      path.join(process.resourcesPath || '', 'scripts', 'LEETED_Backup.ps1'),
      'C:\\DEVKiTZ\\01_PROJECTS\\LEETED_R14_STAGING\\app\\scripts\\LEETED_Backup.ps1'
    ].find(p => p && fs.existsSync(p));
    if (bScript) {
      const bMode = mode === 'backup' ? (extra.backupMode || 'backup_fast') : mode.replace(/^backup_?/, '') || 'backup_fast';
      const bArgs = ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', bScript, '-Mode', bMode];
      if (extra.fixName) bArgs.push('-FixName', String(extra.fixName));
      if (extra.areas) bArgs.push('-Areas', String(extra.areas));
      const bps = spawn('powershell.exe', bArgs, { windowsHide: true });
      bps.stdout.on('data', d => {
        d.toString().split(/\r?\n/).filter(Boolean).forEach(line => {
          try { sendToUI(JSON.parse(line)); } catch { sendToUI({ type: 'raw', text: line }); }
        });
      });
      bps.stderr.on('data', d => sendToUI({ type: 'warn', text: d.toString().trim() }));
      bps.on('close', code => { if (win && !win.isDestroyed()) win.webContents.send('engine-exit', code); });
    }
    return;
  }
  const args = ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', enginePath(), '-Mode', mode];
  if (include) args.push('-Include', include);
  if (currentRate) args.push('-Rate', currentRate);
  if (extra.customTTL) args.push('-CustomTTL', String(extra.customTTL));
  if (extra.threads) args.push('-Threads', String(extra.threads));
  if (typeof extra.pinned === 'number') args.push('-Pinned', String(extra.pinned));
  if (extra.toolId) args.push('-ToolId', String(extra.toolId));
  if (typeof extra.skipTtlClean === 'number') args.push('-SkipTtlClean', String(extra.skipTtlClean));
  if (extra.launchOptions) args.push('-LaunchOptions', String(extra.launchOptions));
  if (extra.resolution) args.push('-Resolution', String(extra.resolution));
  if (extra.displayMode) args.push('-DisplayMode', String(extra.displayMode));
  if (extra.videoPreset) args.push('-VideoPreset', String(extra.videoPreset));
  if (typeof extra.playerContrast === 'number') args.push('-PlayerContrast', String(extra.playerContrast));
  if (typeof extra.reflexMode === 'number') args.push('-ReflexMode', String(extra.reflexMode));
  if (typeof extra.extraTick === 'number') args.push('-ExtraTick', String(extra.extraTick));
  if (typeof extra.killRagdolls === 'number') args.push('-KillRagdolls', String(extra.killRagdolls));
  if (extra.calibAdapter) args.push('-CalibAdapter', String(extra.calibAdapter));

  if (mode === 'mouse_watchdog') {
    if (watchdogRunning) return;
    watchdogRunning = true;
  }
  const ps = spawn('powershell.exe', args, { windowsHide: true });
  ps.stdout.on('data', d => {
    d.toString().split(/\r?\n/).filter(Boolean).forEach(line => {
      try {
        const parsed = JSON.parse(line);
        if (parsed.type === 'sysinfo') {
          if (parsed.savedRate) currentRate = parsed.savedRate;
          if (parsed.optTtl) currentTTL = parsed.optTtl;
          if (parsed.launchThreads) currentThreads = parsed.launchThreads;
          if (typeof parsed.pinned === 'boolean') isPinFixed = parsed.pinned;
          broadcastTrayState();
        } else if (parsed.type === 'rate_updated') {
          currentRate = parsed.rate;
          broadcastTrayState();
        } else if (parsed.type === 'gamemode' && parsed.ratePreset) {
          currentRate = parsed.ratePreset;
          broadcastTrayState();
        } else if (parsed.type === 'ttl_updated') {
          currentTTL = parsed.ttl;
          broadcastTrayState();
        } else if (parsed.type === 'pin_updated') {
          isPinFixed = parsed.pinned;
          broadcastTrayState();
        } else if (parsed.type === 'threads_updated') {
          currentThreads = parsed.threads;
          broadcastTrayState();
        } else if (parsed.type === 'health') {
          currentHealth = parsed.score;
          broadcastTrayState();
        } else if (parsed.type === 'tool_installed') {
          if (win && !win.isDestroyed()) {
            win.webContents.send('tools-updated', getToolsCatalog());
          }
        }
        sendToUI(parsed);
      } catch {
        sendToUI({ type: 'raw', text: line });
      }
    });
  });
  ps.stderr.on('data', d => sendToUI({ type: 'warn', text: d.toString().trim() }));
  ps.on('close', code => {
    if (mode === 'mouse_watchdog') watchdogRunning = false;
    if (win && !win.isDestroyed() && mode !== 'mouse_watchdog') {
      win.webContents.send('engine-exit', code);
    }
  });
}

// Direktverweise Map (Ordner, Configs, User-Ordner, leeted-Ordner, Dashboards, Cloud-Vaults)
const DIRECT_TARGETS = {
  cs2_cfg: 'C:\\Program Files (x86)\\Steam\\steamapps\\common\\Counter-Strike Global Offensive\\game\\csgo\\cfg',
  leeted_dir: 'C:\\Program Files (x86)\\Steam\\steamapps\\common\\Counter-Strike Global Offensive\\game\\csgo\\cfg\\leeted',
  user_dir: 'C:\\Program Files (x86)\\Steam\\steamapps\\common\\Counter-Strike Global Offensive\\game\\csgo\\cfg\\user',
  user_options: 'C:\\Program Files (x86)\\Steam\\steamapps\\common\\Counter-Strike Global Offensive\\game\\csgo\\cfg\\user\\user_options.cfg',
  user_crosshairs: 'C:\\Program Files (x86)\\Steam\\steamapps\\common\\Counter-Strike Global Offensive\\game\\csgo\\cfg\\user\\user_crosshairs.cfg',
  user_moddleview: 'C:\\Program Files (x86)\\Steam\\steamapps\\common\\Counter-Strike Global Offensive\\game\\csgo\\cfg\\user\\moddleview\\user_modelview.cfg',
  autoexec: 'C:\\Program Files (x86)\\Steam\\steamapps\\common\\Counter-Strike Global Offensive\\game\\csgo\\cfg\\valve.rc',
  valve_rc: 'C:\\Program Files (x86)\\Steam\\steamapps\\common\\Counter-Strike Global Offensive\\game\\csgo\\cfg\\valve.rc',
  leeted_r14: 'C:\\Program Files (x86)\\Steam\\steamapps\\common\\Counter-Strike Global Offensive\\game\\csgo\\cfg\\leeted\\R14_STATE.cfg',
  leeted_r14_help: 'C:\\Program Files (x86)\\Steam\\steamapps\\common\\Counter-Strike Global Offensive\\game\\csgo\\cfg\\leeted\\R14_HELP.cfg',
  leeted_r13: 'C:\\Program Files (x86)\\Steam\\steamapps\\common\\Counter-Strike Global Offensive\\game\\csgo\\cfg\\leeted\\R14_STATE.cfg',
  leeted_r12: 'C:\\Program Files (x86)\\Steam\\steamapps\\common\\Counter-Strike Global Offensive\\game\\csgo\\cfg\\leeted\\R14_STATE.cfg',
  infoconsole: 'C:\\Program Files (x86)\\Steam\\steamapps\\common\\Counter-Strike Global Offensive\\game\\csgo\\cfg\\leeted\\infoconsole.cfg',
  practice: 'C:\\Program Files (x86)\\Steam\\steamapps\\common\\Counter-Strike Global Offensive\\game\\csgo\\cfg\\leeted\\practice.cfg',
  taktik_html: 'C:\\Program Files (x86)\\Steam\\steamapps\\common\\Counter-Strike Global Offensive\\game\\csgo\\cfg\\taktik.html',
  leeterm_web: 'http://127.0.0.1:1337',
  userdata_cfg: 'C:\\Program Files (x86)\\Steam\\userdata\\52645\\730\\local\\cfg',
  localconfig_vdf: 'C:\\Program Files (x86)\\Steam\\userdata\\52645\\config',
  notebooklm_cs2: 'https://notebooklm.link.google/GA3g6H3I86qK',
  scopegg: 'https://app.scope.gg',
  stratbook: 'https://stratbook.pro',
  leetify: 'https://leetify.com',
  startup_monitor: 'C:\\DEVKiTZ\\04_SYSTEM\\startup\\dkz-startup-status.html',
  nlm_master_30x: 'C:\\DEVKiTZ\\01_PROJECTS\\DkZ_NLM_Master_30x_V2\\index.html',
  deepkeep_zipblock: 'C:\\DEVKiTZ\\[DEEPKEEP]\\[ZIPBLOCK]',
  gdrive_sync: 'C:\\DEVKiTZ\\04_SYSTEM\\GDRIVE_SYNC_ROOT',
  user_vaults: 'C:\\DEVKiTZ\\04_SYSTEM\\LEETED_USER_VAULTS',
  acc_52645_vault: 'C:\\DEVKiTZ\\04_SYSTEM\\LEETED_USER_VAULTS\\steam_acc_52645',
  acc_52645_pack: 'C:\\DEVKiTZ\\04_SYSTEM\\LEETED_USER_VAULTS\\LEETED_ACCOUNT_52645_PORTABLE_PACK.zip',
  clean_start_cs2: 'C:\\DEVKiTZ\\04_SYSTEM\\startup\\dkz-cs2-clean-start.bat',
  pro_reboot: 'C:\\DEVKiTZ\\04_SYSTEM\\startup\\dkz-cs2-pro-reboot-button.bat',
  nvidia_inspector: 'C:\\Users\\BAZE²\\Desktop\\LEETED_Setup_v1.33.7.77\\tools\\NvidiaProfileInspector\\nvidiaProfileInspector.exe',
  backups_dir: path.join(os.homedir(), 'Documents', 'LEETED_BACKUPS'),
  backup_bat: path.join(os.homedir(), 'Documents', 'LEETED_BACKUPS', 'GameFeeling_Backup_Restore.bat')
};

function resolveStartupScript(fileName) {
  const cands = [
    path.join(__dirname, 'scripts', fileName),
    path.join('C:\\Program Files\\leeted\\wxr.on1\\scripts', fileName),
    path.join('C:\\DEVKiTZ\\04_SYSTEM\\startup', fileName),
    path.join('C:\\DEVKiTZ\\01_PROJECTS\\LEETED_R14_STAGING\\startup', fileName)
  ];
  return cands.find(p => fs.existsSync(p)) || null;
}

function resolveCleanStartPs1() {
  return resolveStartupScript('dkz-cs2-clean-start.ps1');
}

function openDirectTarget(key) {
  if (key === 'backups_dir' && !fs.existsSync(DIRECT_TARGETS.backups_dir)) {
    try { fs.mkdirSync(DIRECT_TARGETS.backups_dir, { recursive: true }); } catch (_) {}
  }
  if (key === 'clean_start_cs2') {
    launchCleanCs2(false);
    return;
  }
  if (key === 'pro_reboot') {
    const bat = resolveStartupScript('dkz-cs2-pro-reboot-button.bat');
    if (bat) {
      shell.openPath(bat);
      sendToUI({ type: 'raw', text: '[PRO-REBOOT] Gestartet: ' + bat });
    } else {
      sendToUI({ type: 'warn', text: '[PRO-REBOOT FEHLT] dkz-cs2-pro-reboot-button.bat wurde nicht gefunden!' });
    }
    return;
  }
  const t = DIRECT_TARGETS[key] || key;
  if (!t) return;
  if (t.startsWith('http://') || t.startsWith('https://')) {
    shell.openExternal(t);
    sendToUI({ type: 'raw', text: (currentLang === 'en' ? '[DIRECT LINK] Opened: ' : '[DIREKTVERWEIS] Geöffnet: ') + t });
  } else if (fs.existsSync(t)) {
    shell.openPath(t);
    sendToUI({ type: 'raw', text: (currentLang === 'en' ? '[DIRECT LINK] Opened: ' : '[DIREKTVERWEIS] Geöffnet: ') + t });
  } else {
    sendToUI({ type: 'warn', text: (currentLang === 'en' ? '[DIRECT LINK MISSING] ' : '[DIREKTVERWEIS FEHLT] ') + t });
  }
}

// Katalog der empfohlenen Programme & Tools (zweisprachig DE/EN + live Existenz-Check)
function getToolsCatalog() {
  const baseOpt = 'C:\\Users\\BAZE²\\Desktop\\CS2-ProGaming-Optimizer';
  const baseV1337 = 'C:\\Users\\BAZE²\\Desktop\\LEETED_Setup_v1.33.7.77';
  const cs2Tools = 'C:\\DEVKiTZ\\01_PROJECTS\\cs2-tools';
  const wxrTools = 'C:\\Program Files\\leeted\\wxr.on1\\tools\\leeted-v1.01.1_18';
  const wxrHb = 'C:\\Program Files\\leeted\\wxr.on1\\handbooks';
  const dlDir = 'C:\\Users\\BAZE²\\Downloads';

  const items = [
    {
      id: 'leeted_config_manager_18',
      name: 'LEETED Config Manager Portable v1.01.1_18',
      nameEn: 'LEETED Config Manager Portable v1.01.1_18',
      cat: 'LEETED v1.01.1_18',
      desc: 'Neueste portable Desktop-Suite (<24h): R14/R13 Engine-Prüfung, Tasten-Editor, LEETED Pad, Skript-Builder & Konten.',
      descEn: 'Newest portable desktop suite (<24h): R14/R13 engine audit, key editor, LEETED Pad, script builder & accounts.',
      checkPaths: [path.join(wxrTools, 'LEETED-Config-Manager-Portable-v1.01.1_18.exe'), path.join(dlDir, 'LEETED-Config-Manager-Portable-v1.01.1_18.exe')],
      installVia: 'LEETED wxr.on1 Bundle',
      handbook: { pdf: 'LEETED-Config-Manager-Handbuch-v1.01.1_19.pdf', page: 3, md: 'chapters/01-ueberblick.md', video: 'videos/01-erster-start.mp4', chapterLabel: 'KAP. 01–18 · S. 3', title: 'LEETED Config Manager Handbuch v1.01.1_19 (65 S.)' }
    },
    {
      id: 'leeted_serverpicker_smart_18',
      name: 'LEETED ServerPicker Smart v1.01.1_18 (Top 5 → 1–3 Frei)',
      nameEn: 'LEETED ServerPicker Smart v1.01.1_18 (Top 5 → 1–3 Open)',
      cat: 'LEETED GADGET _18',
      desc: 'Neuestes Firewall-Gadget (<24h): Misst alle Valve-Relays, erlaubt 1–3 Best-Ping-Standorte & erkennt Ingame-Server im Tray.',
      descEn: 'Newest firewall gadget (<24h): Measures Valve relays, allows 1–3 lowest-ping hubs & detects live server in tray.',
      checkPaths: [path.join(wxrTools, 'LEETED-ServerPicker-Smart-v1.01.1_18.exe'), path.join(dlDir, 'LEETED-ServerPicker-Smart-v1.01.1_18.exe')],
      installVia: 'LEETED Gadget _18',
      handbook: { pdf: 'LEETED-Config-Manager-Handbuch-v1.01.1_19.pdf', page: 37, md: 'chapters/12-serverpicker.md', video: 'videos/12-serverpicker-smart.mp4', chapterLabel: 'KAP. 12 · S. 37', title: 'Gadget: ServerPicker Smart (Kap. 12)' }
    },
    {
      id: 'leeted_serverpicker_18',
      name: 'LEETED ServerPicker Classic v1.01.1_18 (Karten-Filter)',
      nameEn: 'LEETED ServerPicker Classic v1.01.1_18 (Map Filter)',
      cat: 'LEETED GADGET _18',
      desc: 'Neueste Classic-Fassung (<24h): Valve SDR Regionen einzeln per Karte und Vorlagen blockieren (LEETED_SP_ Regeln).',
      descEn: 'Newest classic edition (<24h): Block individual Valve SDR regions by map and presets (LEETED_SP_ rules).',
      checkPaths: [path.join(wxrTools, 'LEETED-ServerPicker-v1.01.1_18.exe'), path.join(dlDir, 'LEETED-ServerPicker-v1.01.1_18.exe')],
      installVia: 'LEETED Gadget _18',
      handbook: { pdf: 'LEETED-Config-Manager-Handbuch-v1.01.1_19.pdf', page: 37, md: 'chapters/12-serverpicker.md', video: 'videos/12-serverpicker-smart.mp4', chapterLabel: 'KAP. 12 · S. 37', title: 'Gadget: ServerPicker Classic (Kap. 12)' }
    },
    {
      id: 'leeted_netcode_18',
      name: 'LEETED Netcode Gadget v1.01.1_18 (MTU / TCP / .spg)',
      nameEn: 'LEETED Netcode Gadget v1.01.1_18 (MTU / TCP / .spg)',
      cat: 'LEETED GADGET _18',
      desc: 'Neuestes Netcode-Gadget (<24h): Path-MTU Messung, netsh TCP-Global, Registry, .spg Import/Export & Restore-.bat.',
      descEn: 'Newest netcode gadget (<24h): Path-MTU probe, netsh TCP global, registry tweaks, .spg import/export & restore .bat.',
      checkPaths: [path.join(wxrTools, 'LEETED-Netcode-v1.01.1_18.exe'), path.join(dlDir, 'LEETED-Netcode-v1.01.1_18.exe')],
      installVia: 'LEETED Gadget _18',
      handbook: { pdf: 'LEETED-Config-Manager-Handbuch-v1.01.1_19.pdf', page: 35, md: 'chapters/11-mousefix-netcode.md', video: 'videos/11-mousefix-netcode.mp4', chapterLabel: 'KAP. 11 · S. 35', title: 'Gadget: Netcode & MTU (Kap. 11)' }
    },
    {
      id: 'leeted_mousefix_18',
      name: 'LEETED MouseFix Gadget v1.01.1_18 (1:1 Kurve & Puffer)',
      nameEn: 'LEETED MouseFix Gadget v1.01.1_18 (1:1 Curve & Queue)',
      cat: 'LEETED GADGET _18',
      desc: 'Frisch aus dem <24h Go-Quellcode kompiliert: MarkC/LEETED PRO 1:1 Linear-Kurve, MouseDataQueueSize 32, Feel-Tester & .bat.',
      descEn: 'Compiled fresh from <24h Go source: MarkC/LEETED PRO 1:1 linear curve, MouseDataQueueSize 32, feel tester & .bat.',
      checkPaths: [path.join(wxrTools, 'LEETED-MouseFix-v1.01.1_18.exe'), path.join(wxrTools, 'LEETED-MouseFix-v1.01.1_13.exe'), path.join(dlDir, '_', 'LEETED-MouseFix-v1.01.1_13.exe')],
      installVia: 'Go Build v1.01.1_18',
      handbook: { pdf: 'LEETED-Config-Manager-Handbuch-v1.01.1_19.pdf', page: 34, md: 'chapters/11-mousefix-netcode.md', video: 'videos/11-mousefix-netcode.mp4', chapterLabel: 'KAP. 11 · S. 34', title: 'Gadget: MouseFix 1:1 (Kap. 11)' }
    },
    {
      id: 'leeted_check_18',
      name: 'LEETED Check v1.01.1_18 (Terminal CFG-Prüfer)',
      nameEn: 'LEETED Check v1.01.1_18 (Terminal CFG Auditor)',
      cat: 'LEETED CLI _18',
      desc: 'Neuester Read-Only Terminal-Prüfer (<24h): Prüft deinen cfg-Ordner interaktiv gegen R14 PRO & R13 PRO ohne Änderungen.',
      descEn: 'Newest read-only terminal auditor (<24h): Checks your cfg folder interactively against R14 PRO & R13 PRO.',
      checkPaths: [path.join(wxrTools, 'LEETED-Check-v1.01.1_18.exe'), path.join(dlDir, 'LEETED-Check-v1.01.1_18.exe')],
      installVia: 'LEETED CLI _18',
      handbook: { pdf: 'LEETED-Config-Manager-Handbuch-v1.01.1_19.pdf', page: 44, md: 'chapters/14-zusatz.md', video: 'videos/14-zusatz.mp4', chapterLabel: 'KAP. 14 · S. 44', title: 'Terminal leeted-check & Zusatzpakete (Kap. 14)' }
    },
    {
      id: 'leeted_bundle_18',
      name: 'LEETED Update-Bundle & Quellcode (v1.01.1_17 → _18)',
      nameEn: 'LEETED Update Bundle & Source (v1.01.1_17 → _18)',
      cat: 'LEETED BUNDLE _18',
      desc: 'Git-Bundle + vollständiges Quellcode-ZIP (<24h) inkl. 18 Kapitel-Texte, Gadgets-Source & Tasten-Editor.',
      descEn: 'Git bundle + complete source archive (<24h) incl. 18 chapter texts, gadget source & key editor.',
      checkPaths: [path.join(wxrTools, 'bundle'), path.join(wxrTools, 'bundle', 'LEETED-Config-Manager-UPDATE-v1.01.1_17-bis-v1.01.1_18.bundle'), path.join(dlDir, 'LEETED-Config-Manager-UPDATE-v1.01.1_17-bis-v1.01.1_18.bundle')],
      installVia: 'LEETED Bundle _18',
      handbook: { pdf: 'LEETED-Config-Manager-Handbuch-v1.01.1_19.pdf', page: 52, md: 'chapters/16-daten.md', video: 'videos/16-daten.mp4', chapterLabel: 'KAP. 16 · S. 52', title: 'Bundle, Git-Quellcode & Sicherung (Kap. 16)' }
    },
    {
      id: 'r14_master_presentation',
      name: 'R14 PRO Master Presentation & Binds-Handbuch (v1.33.7.013)',
      nameEn: 'R14 PRO Master Presentation & Binds Manual (v1.33.7.013)',
      cat: 'R14 PRO DOCS',
      desc: '16-Frame Hyperframe-Präsentation (Dunkel/Hell/Matrix, animierter Canvas) + komplettes R14-Binds-PDF inkl. ALT 1..7.',
      descEn: '16-frame presentation (Dark/Light/Matrix, animated canvas) + complete R14 binds PDF incl. ALT 1..7.',
      checkPaths: [path.join(wxrHb, 'LEETED_R14_MASTER_PRESENTATION_v1.33.7.013.html'), 'C:\\DEVKiTZ\\01_PROJECTS\\LEETED_R14_STAGING\\docs\\LEETED_R14_MASTER_PRESENTATION_v1.33.7.013.html'],
      installVia: 'R14 Docs v013',
      handbook: { html: 'LEETED_R14_MASTER_PRESENTATION_v1.33.7.013.html', pdf: 'LEETED_R14_PRO_BINDS_KOMBOS_HANDBUCH_v1.33.7.013.pdf', page: 1, chapterLabel: '16 FRAMES + PDF', title: 'R14 PRO v1.33.7.013 Master Presentation & Binds' }
    },
    {
      id: 'server_picker',
      name: 'CS2 Server Picker (EU/Frankfurt Ping Filter)',
      nameEn: 'CS2 Server Picker (EU/Frankfurt Ping Filter)',
      cat: 'LEETED CORE',
      desc: 'Blockiert High-Ping Valve SDR Relays per Firewall und erzwingt Best-Ping EU-Server.',
      descEn: 'Blocks high-ping Valve SDR relays via firewall and forces lowest-ping EU servers.',
      checkPaths: [path.join(baseV1337, 'assets', 'CS2ServerPicker.exe'), path.join(baseOpt, 'assets', 'CS2ServerPicker.exe')],
      installVia: 'LEETED Core',
      handbook: { pdf: 'LEETED-Config-Manager-Handbuch-v1.01.1_19.pdf', page: 37, md: 'chapters/12-serverpicker.md', video: 'videos/12-serverpicker-smart.mp4', chapterLabel: 'KAP. 12 · S. 37', title: 'ServerPicker Handbuch (Kap. 12)' }
    },
    {
      id: 'msi_util',
      name: 'MSI Mode Utility v3 (GPU Interrupt Latency)',
      nameEn: 'MSI Mode Utility v3 (GPU Interrupt Latency)',
      cat: 'LEETED CORE',
      desc: 'Schaltet RTX 2060 SUPER & PCIe-Controller auf Message Signaled Interrupts (MSI High).',
      descEn: 'Switches RTX 2060 SUPER & PCIe controllers to Message Signaled Interrupts (MSI High).',
      checkPaths: [path.join(baseV1337, 'MSI_util_v3.exe'), path.join(baseOpt, 'MSI_util_v3.exe')],
      installVia: 'LEETED Core',
      handbook: { pdf: 'LEETED_R14_PRO_BINDS_KOMBOS_HANDBUCH_v1.33.7.013.pdf', page: 1, chapterLabel: 'R14 SYSTEM', title: 'R14 PRO System & Binds Handbuch' }
    },
    {
      id: 'multimonitor',
      name: 'MultiMonitorTool (BenQ 143Hz Stretch / Samsung Switch)',
      nameEn: 'MultiMonitorTool (BenQ 143Hz Stretch / Samsung Switch)',
      cat: 'LEETED CORE',
      desc: 'Schaltet punktgenau Samsung AUS & BenQ 143Hz 4:3 Stretched AN ohne Reboot.',
      descEn: 'Toggles Samsung OFF & BenQ 143Hz 4:3 Stretched ON instantaneously without reboot.',
      checkPaths: [path.join(baseV1337, 'tools', 'MultiMonitorTool.exe'), path.join(baseOpt, 'LEETED_DisplayModes_v1.01.1_Session01_Step12', 'tools', 'MultiMonitorTool.exe')],
      installVia: 'NirSoft Portable'
    },
    {
      id: 'ooshutup',
      name: 'O&O ShutUp10++ (Windows Telemetry Killer)',
      nameEn: 'O&O ShutUp10++ (Windows Telemetry Killer)',
      cat: 'LEETED CORE',
      desc: 'Deaktiviert Windows-Telemetrie, Hintergrund-Sync und Bandbreiten-Diebe.',
      descEn: 'Disables Windows telemetry, background cloud sync and bandwidth hogs.',
      checkPaths: [path.join(baseV1337, 'tools', 'OOSU10.exe'), path.join(baseOpt, 'LEETED_Optimizer_v1.01.1_Session01_Step13', 'scripts', 'tools', 'OOSU10.exe')],
      installVia: 'O&O Portable'
    },
    {
      id: 'jarvis_warmup',
      name: 'DkZ JARVIS · CS2 Fast-Warmup Fusion v1.01.2',
      nameEn: 'DkZ JARVIS · CS2 Fast-Warmup Fusion v1.01.2',
      cat: 'DEVKiTZ™ SUITE',
      desc: 'Startet CS2 direkt in Fast-Warmup Bot-Training (Workshop 3083320026) + CFG-Control.',
      descEn: 'Launches CS2 directly into Fast-Warmup Bot Training (Workshop 3083320026) + CFG Control.',
      checkPaths: [path.join(baseOpt, 'DKZ_JARVIS_CS2_FAST_WARMUP_v1.01.2_06', 'START_ALL.bat')],
      installVia: 'DEVKiTZ™ Local'
    },
    {
      id: 'cs2_cfg_studio',
      name: 'L33TSTAR CS2 CFG Studio & Crosshair Generator',
      nameEn: 'L33TSTAR CS2 CFG Studio & Crosshair Generator',
      cat: 'DEVKiTZ™ SUITE',
      desc: 'Visueller CS2 Config- & Autoexec-Baukasten (CS2_CFG-main).',
      descEn: 'Visual CS2 Config & Autoexec Builder (CS2_CFG-main).',
      checkPaths: [path.join(baseOpt, 'L33TSTAR_DEVKiTZ_Source_Collection', 'projects', 'CS2_CFG-main', 'index.html')],
      installVia: 'DEVKiTZ™ Local'
    },
    {
      id: 'taktik_overlay',
      name: 'In-Game Steam Overlay Taktik-Board (taktik.html)',
      nameEn: 'In-Game Steam Overlay Tactical Board (taktik.html)',
      cat: 'NLM BLUEPRINT',
      desc: 'Single-File HTML Taktik-Matrix (0 FPS-Verlust, anpinnbar mit 50% Opazität via Shift+Tab).',
      descEn: 'Single-file HTML tactical matrix (0 FPS cost, pinnable at 50% opacity via Shift+Tab).',
      checkPaths: ['C:\\Program Files (x86)\\Steam\\steamapps\\common\\Counter-Strike Global Offensive\\game\\csgo\\cfg\\taktik.html'],
      installVia: 'NotebookLM Blueprint',
      handbook: { pdf: 'LEETED_R14_PRO_BINDS_KOMBOS_HANDBUCH_v1.33.7.013.pdf', page: 1, chapterLabel: 'R14 TAKTIK', title: 'R14 PRO Binds & Taktik Handbuch' }
    },
    {
      id: 'sync_3d_guides',
      name: 'CSAFAP 3D-Guides Sync (18 Maps / 1.158 Lineups)',
      nameEn: 'CSAFAP 3D Guides Sync (18 Maps / 1,158 Lineups)',
      cat: 'DEVKiTZ™ SUITE',
      desc: 'Synchronisiert & verifiziert alle 18 3D-Annotation-Guides nach game\\csgo\\annotations\\local\\ (SHA256 + access_level 2).',
      descEn: 'Syncs and verifies all 18 3D annotation guides into game\\csgo\\annotations\\local\\ (SHA256 + access_level 2).',
      checkPaths: ['C:\\DEVKiTZ\\01_PROJECTS\\LEETED_R14_STAGING\\SYNC_CSAFAP_3D_GUIDES.bat'],
      installVia: 'PowerShell Sync-Engine',
      handbook: { pdf: 'LEETED-Config-Manager-Handbuch-v1.01.1_19.pdf', page: 31, md: 'chapters/10-spiel-werkstatt.md', video: 'videos/10-spiel-werkstatt.mp4', chapterLabel: 'KAP. 10 · S. 31', title: 'Spiel-Werkstatt & Lineups (Kap. 10)' }
    },
    {
      id: 'npi',
      name: 'NVIDIA Profile Inspector (BIG Clan / se0rFPS + 999 FPS Tuning)',
      nameEn: 'NVIDIA Profile Inspector (BIG Clan / se0rFPS + 999 FPS Tuning)',
      cat: 'GITHUB / PORTABLE',
      desc: 'Low-Level NVIDIA Treiber-Profile (BIG Clan se0rFPS, Turing/RTX-Tune, Threaded Opt, 999 FPS Uncapped).',
      descEn: 'Low-level NVIDIA driver profiles (BIG Clan se0rFPS, GPU auto-tune, Threaded Opt, 999 FPS Uncapped).',
      checkPaths: [path.join(baseV1337, 'tools', 'NvidiaProfileInspector', 'nvidiaProfileInspector.exe'), path.join(baseV1337, 'tools', 'NvidiaProfileInspector', 'leeted-bigclan-cs2.nip')],
      installVia: 'GitHub Release (Orbmu2k/nvidiaProfileInspector)',
      handbook: { pdf: 'LEETED_R14_PRO_BINDS_KOMBOS_HANDBUCH_v1.33.7.013.pdf', page: 1, chapterLabel: 'R14 GPU', title: 'R14 PRO System & NVIDIA Tuning' }
    },
    {
      id: 'quickcpu',
      name: 'QuickCPU (Core Unparking & Frequency Scaling)',
      nameEn: 'QuickCPU (Core Unparking & Frequency Scaling)',
      cat: 'CLIENT INSTALL',
      desc: 'Echtzeit-Kontrolle über alle 12 Threads des i7-8700K (Core Parking 0%, Turbo Boost).',
      descEn: 'Real-time control over all 12 i7-8700K threads (0% Core Parking, Turbo Boost).',
      checkPaths: [path.join(baseV1337, 'tools', 'QuickCPU', 'QuickCpuSetup64.msi'), path.join(baseV1337, 'tools', 'QuickCPU', 'QuickCPU_Launcher.bat'), 'C:\\Program Files\\CoderBag\\QuickCPU\\QuickCPU.exe'],
      installVia: 'Official Client Installer'
    },
    {
      id: 'cs2_mcp',
      name: 'cs2-mcp (Valve GSI Live Telemetry & MCP Server)',
      nameEn: 'cs2-mcp (Valve GSI Live Telemetry & MCP Server)',
      cat: 'GITHUB / NPM',
      desc: 'Empfängt Live-Spieldaten (Bomben-Timer, Loss-Bonus, HP) über Port 13377 ohne FPS-Verlust.',
      descEn: 'Receives live match telemetry (bomb timer, loss bonus, HP) on port 13377 with zero FPS cost.',
      checkPaths: [path.join(cs2Tools, 'cs2-mcp', 'START_CS2_MCP.bat')],
      installVia: 'npm / Node.js Local Server'
    },
    {
      id: 'csgo_sharecode',
      name: 'akiver/csgo-sharecode (CS2 Crosshair Code Codec)',
      nameEn: 'akiver/csgo-sharecode (CS2 Crosshair Code Codec)',
      cat: 'GITHUB / NPM',
      desc: 'Dekodiert und generiert moderne cs2-v1 Fadenkreuz-Sharecodes für das Warmup-Lab.',
      descEn: 'Decodes and generates modern cs2-v1 crosshair sharecodes for the warmup lab.',
      checkPaths: [path.join(cs2Tools, 'csgo-sharecode', 'node_modules', 'csgo-sharecode', 'package.json'), path.join(cs2Tools, 'csgo-sharecode', 'START_SHARECODE.bat')],
      installVia: 'npm install csgo-sharecode',
      handbook: { pdf: 'LEETED-Config-Manager-Handbuch-v1.01.1_19.pdf', page: 31, md: 'chapters/10-spiel-werkstatt.md', video: 'videos/10-spiel-werkstatt.mp4', chapterLabel: 'KAP. 10 · S. 31', title: 'Crosshair Sharecode Codec (Kap. 10)' }
    },
    {
      id: 'cs_script_sdk',
      name: 'Source2ZE/cs_script_boilerplate (Workshop point_script SDK)',
      nameEn: 'Source2ZE/cs_script_boilerplate (Workshop point_script SDK)',
      cat: 'GITHUB REPO',
      desc: 'TypeScript/JavaScript SDK für CS2 Workshop-Karten (point_script & custom_hud_layout).',
      descEn: 'TypeScript/JavaScript SDK for CS2 Workshop maps (point_script & custom_hud_layout).',
      checkPaths: [path.join(cs2Tools, 'cs_script_boilerplate', 'README_LEETED.md')],
      installVia: 'git clone Source2ZE/cs_script_boilerplate'
    },
    {
      id: 'openprefire',
      name: 'lengran/OpenPrefirePrac (Anubis 7 Routes / 199 Bot Angles)',
      nameEn: 'lengran/OpenPrefirePrac (Anubis 7 Routes / 199 Bot Angles)',
      cat: 'GITHUB REPO',
      desc: 'Open-Source Prefire-Routen & Bot-Koordinaten (Referenz aus dem NotebookLM Blueprint).',
      descEn: 'Open-source prefire routes & bot coordinates (referenced in the NotebookLM blueprint).',
      checkPaths: [path.join(cs2Tools, 'OpenPrefirePrac', 'README_LEETED.md')],
      installVia: 'git clone lengran/OpenPrefirePrac'
    },
    {
      id: 'psa_lab',
      name: 'Adiru3/PSA-Source-Engine (Mathematisches Sens-Labor)',
      nameEn: 'Adiru3/PSA-Source-Engine (Mathematical Sensitivity Lab)',
      cat: 'GITHUB REPO',
      desc: 'Objektive Bestimmung der perfekten Maus-Sensitivität (cm/360°) & Tracking-Analyse.',
      descEn: 'Objective calculation of optimal mouse sensitivity (cm/360°) & tracking analysis.',
      checkPaths: [path.join(cs2Tools, 'PSA-Source-Engine', 'README_LEETED.md')],
      installVia: 'git clone Adiru3/PSA-Source-Engine'
    },
    {
      id: 'vrf_viewer',
      name: 'ValveResourceFormat / Source 2 Viewer (.vpk Decompiler)',
      nameEn: 'ValveResourceFormat / Source 2 Viewer (.vpk Decompiler)',
      cat: 'GITHUB REPO',
      desc: 'Inspektion und Dekompilierung von CS2 .vpk Paketen und .vmap_c Karten.',
      descEn: 'Inspection and decompilation of CS2 .vpk packages and .vmap_c maps.',
      checkPaths: [path.join(cs2Tools, 'ValveResourceFormat', 'README_LEETED.md')],
      installVia: 'git clone ValveResourceFormat'
    }
  ];

  return items.map(it => {
    const foundPath = it.checkPaths.find(p => fs.existsSync(p)) || null;
    return {
      id: it.id,
      name: it.name,
      nameEn: it.nameEn,
      cat: it.cat,
      desc: it.desc,
      descEn: it.descEn,
      installed: Boolean(foundPath),
      path: foundPath,
      installVia: it.installVia,
      handbook: it.handbook || null
    };
  });
}

// Erzeuge scharfes 32x32 System-Tray Icon passend zum Theme (Dunkel/Hell Crimson #fa1e4e, Matrix Neon-Lime #b6ff00)
function createLeetedTrayIcon(theme = 'dark') {
  const acc = theme === 'matrix' ? '#b6ff00' : '#fa1e4e';
  const bg  = theme === 'light'  ? '#f6f6f7' : '#08080b';
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32">
    <polygon points="5,1 27,1 31,5 31,27 27,31 5,31 1,27 1,5" fill="${bg}" stroke="${acc}" stroke-width="2.5"/>
    <circle cx="24.5" cy="7.5" r="3.5" fill="#00D084"/>
    <path d="M9 7 L9 24 L23 24" fill="none" stroke="${acc}" stroke-width="4" stroke-linecap="square"/>
  </svg>`;
  const dataUrl = 'data:image/svg+xml;base64,' + Buffer.from(svg).toString('base64');
  let img = nativeImage.createFromDataURL(dataUrl);
  if (img.isEmpty()) {
    const pngBase64 = 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAAAAtSURBVDhPY/hPBAwYqhgYGP4T48D/R48e/ScmHjBg1IBRA0YNGDVgOAwAAAwA794f4b1R9sAAAAAASUVORK5CYII=';
    img = nativeImage.createFromDataURL('data:image/png;base64,' + pngBase64);
  }
  return img;
}

// Deaktiviert STRG + / STRG - / STRG 0 / Pinch-Zoom auf einem BrowserWindow & setzt gespeicherten Chromium-Zoomlevel sofort auf 0 zurück!
function lockKeyboardAndPinchZoom(bw) {
  if (!bw || bw.isDestroyed()) return;
  bw.webContents.setZoomLevel(0);
  bw.webContents.setVisualZoomLevelLimits(1, 1).catch(() => {});
  bw.webContents.on('before-input-event', (event, input) => {
    if (input.control || input.meta) {
      const k = (input.key || '').toLowerCase();
      const c = (input.code || '');
      if (
        k === '+' || k === '-' || k === '=' || k === '_' || k === '0' ||
        c === 'Equal' || c === 'Minus' || c === 'Digit0' ||
        c === 'NumpadAdd' || c === 'NumpadSubtract' || c === 'Numpad0'
      ) {
        event.preventDefault();
      }
    }
  });
  bw.webContents.on('zoom-changed', (event) => {
    event.preventDefault();
  });
}

// Passt die Darstellung des Hauptfensters automatisch an die Fenstergröße an (und überschreibt jeden alten STRG - Zoom!)
function autoScaleMainWindow() {
  if (!win || win.isDestroyed()) return;
  const [w, h] = win.getContentSize();
  if (!w || !h) return;
  // Jeden in Chromium gespeicherten per-host ZoomLevel (von früherem STRG -) auf 0 zurücksetzen!
  win.webContents.setZoomLevel(0);
  // Ab 1020x660 füllt das fluide CSS-Grid (100vw x 100vh) das gesamte Fenster 1:1 scharf aus;
  // nur bei extrem kleinen Fenstern (< 1020x660) wird proportional herunterskaliert.
  let factor = 1.0;
  if (w < 1020 || h < 660) {
    factor = Math.max(0.76, Math.min(1.0, Number(Math.min(w / 1020, h / 660).toFixed(3))));
  }
  win.webContents.setZoomFactor(factor);
}

// Erstellt das grafische DkZ_LEETED Tray-Popup-Fenster unten rechts in der Startleiste
function ensureGraphicalTrayWindow() {
  if (trayWin && !trayWin.isDestroyed()) return trayWin;
  trayWin = new BrowserWindow({
    width: 396,
    height: 615,
    frame: false,
    resizable: false,
    movable: false,
    minimizable: false,
    maximizable: false,
    skipTaskbar: true,
    alwaysOnTop: true,
    show: false,
    backgroundColor: '#060608',
    webPreferences: {
      preload: path.join(__dirname, 'preload.js'),
      contextIsolation: true,
      nodeIntegration: false
    }
  });
  lockKeyboardAndPinchZoom(trayWin);
  trayWin.loadFile(path.join(__dirname, 'renderer', 'tray.html'));
  trayWin.on('blur', () => {
    if (trayWin && !trayWin.isDestroyed() && trayWin.isVisible()) {
      trayWin.hide();
    }
  });
  trayWin.webContents.on('did-finish-load', () => {
    trayWin.webContents.setZoomFactor(1.0);
    broadcastTrayState();
  });
  return trayWin;
}

function showGraphicalTrayMenu() {
  const tw = ensureGraphicalTrayWindow();
  const cursor = screen.getCursorScreenPoint();
  const display = screen.getDisplayNearestPoint(cursor);
  const wa = display.workArea;
  const [w, h] = tw.getSize();

  // Positioniere direkt über der Startleiste am Mauszeiger / Tray-Icon
  let x = Math.round(cursor.x - w + 28);
  let y = Math.round(cursor.y - h - 10);
  if (x < wa.x + 8) x = wa.x + 8;
  if (x + w > wa.x + wa.width - 8) x = wa.x + wa.width - w - 8;
  if (y < wa.y + 8) y = wa.y + 8;
  if (y + h > wa.y + wa.height - 6) y = wa.y + wa.height - h - 6;

  tw.setPosition(x, y, false);
  broadcastTrayState();
  tw.show();
  tw.focus();
}

function triggerDisplaySwitch(modeNum) {
  const script = displayEnginePath();
  if (fs.existsSync(script)) {
    spawn('powershell.exe', ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', script, modeNum], { windowsHide: false });
    sendToUI({ type: 'raw', text: `[DISPLAY-SWITCH] Modus ${modeNum === '1' ? 'GAMING (Nur BenQ 143Hz Stretch)' : 'ARBEIT (Beide Monitore)'} ausgeführt.` });
  }
}

function startLeetermWebServer() {
  if (leetermServerHandle) return;
  try {
    const candidates = [
      path.join(__dirname, 'scripts', 'leeterm-server.js'),
      path.join(process.resourcesPath || '', 'scripts', 'leeterm-server.js')
    ];
    const srvFile = candidates.find(p => p && fs.existsSync(p));
    if (!srvFile) return;
    const { startServer } = require(srvFile);
    startServer({
      port: 1337,
      onAction: (target, payload) => {
        if (target === 'focus') { focusPrimaryWindow(); return 'focused'; }
        if (target === 'discord_pip') { openDiscordPiP(); return 'Discord PiP opened'; }
        if (target === 'teamspeak') { runEngine('teamspeak_action', '', currentRate); return 'TeamSpeak action started'; }
        if (target === 'server_picker') { return openServerPicker(); }
        if (target === 'cs2_clean') { launchCleanCs2(false); return 'CS2 Clean Start launched'; }
        if (target === 'npi_open') { runEngine('npi_open', '', currentRate); return 'NVIDIA Profile Inspector opened'; }
        if (target === 'npi_apply') { runEngine('npi_apply', '', currentRate); return 'NVIDIA Profile Inspector BIG Clan NIP applied'; }
        if (target === 'gamemode') {
          handleGameModeToggle(Boolean(payload && payload.active), Boolean(payload && payload.withCs2));
          return payload && payload.active ? 'GAME MODE activated' : 'GAME MODE deactivated';
        }
        return null;
      },
      onAutoUpdateApplied: (res) => {
        sendToUI({ type: 'autoupdate', ...res });
        if (res && res.rendererReload) {
          if (win && !win.isDestroyed()) win.webContents.reloadIgnoringCache();
          if (gameModeWin && !gameModeWin.isDestroyed()) gameModeWin.webContents.reloadIgnoringCache();
          if (trayWin && !trayWin.isDestroyed()) trayWin.webContents.reloadIgnoringCache();
        }
      }
    }).then((res) => {
      leetermServerHandle = res;
      if (res && !res.error) {
        sendToUI({ type: 'raw', text: '[LEETERM[WEB]™*] Server aktiv auf http://127.0.0.1:1337' });
      }
    });
  } catch (_) {}
}

function openDiscordPiP() {
  if (discordWin && !discordWin.isDestroyed()) {
    if (discordWin.isMinimized()) discordWin.restore();
    discordWin.show();
    discordWin.focus();
    return;
  }
  discordWin = new BrowserWindow({
    width: 430,
    height: 700,
    minWidth: 340,
    minHeight: 460,
    alwaysOnTop: true,
    autoHideMenuBar: true,
    backgroundColor: '#060608',
    title: 'LEETED™ Discord PiP',
    webPreferences: {
      partition: 'persist:leeted_discord',
      contextIsolation: true,
      nodeIntegration: false
    }
  });
  discordWin.setMenu(null);
  discordWin.loadURL('https://discord.com/app');
  discordWin.on('close', (e) => {
    if (!isAppQuitting) {
      e.preventDefault();
      discordWin.minimize();
    }
  });
  sendToUI({ type: 'raw', text: '[DISCORD PiP] Always-On-Top Fenster geoeffnet (Klick auf X minimiert nur!).' });
}

function openServerPicker() {
  const candidates = [
    'C:\\Program Files\\leeted\\wxr.on1\\tools\\leeted-v1.01.1_18\\LEETED-ServerPicker-Smart-v1.01.1_18.exe',
    'C:\\Program Files\\leeted\\wxr.on1\\tools\\leeted-v1.01.1_18\\LEETED-ServerPicker-v1.01.1_18.exe',
    'C:\\Users\\BAZE²\\Downloads\\LEETED-ServerPicker-Smart-v1.01.1_18.exe',
    path.join('C:\\Users\\BAZE²\\Desktop\\LEETED_Setup_v1.33.7.77\\assets', 'CS2ServerPicker.exe'),
    path.join('C:\\Users\\BAZE²\\Desktop\\CS2-ProGaming-Optimizer\\assets', 'CS2ServerPicker.exe'),
    path.join('C:\\Users\\BAZE²\\Desktop\\server-picker-x-main', 'CS2ServerPicker.exe'),
    'C:\\Users\\BAZE²\\Desktop\\server-picker-x-main'
  ];
  const found = candidates.find(p => fs.existsSync(p));
  if (found) {
    shell.openPath(found);
    sendToUI({ type: 'raw', text: '[SERVER PICKER] Gestartet: ' + found });
    return 'Server Picker launched: ' + found;
  }
  sendToUI({ type: 'raw', text: '[SERVER PICKER] Nicht gefunden unter assets/server-picker-x-main.' });
  return 'Not found';
}

function openLeetermWeb(route = '') {
  const cleanRoute = route && route.startsWith('/') ? route : (route ? '/' + route : '');
  const targetUrl = 'http://127.0.0.1:1337' + cleanRoute;
  if (gameModeWin && !gameModeWin.isDestroyed()) {
    if (leetermWebWin && !leetermWebWin.isDestroyed()) {
      leetermWebWin.loadURL(targetUrl);
      leetermWebWin.show();
      leetermWebWin.focus();
      return;
    }
    leetermWebWin = new BrowserWindow({
      width: 1180,
      height: 760,
      autoHideMenuBar: true,
      backgroundColor: '#060608',
      title: 'LEETERM[WEB]™* (:1337)',
      webPreferences: { contextIsolation: true, nodeIntegration: false }
    });
    leetermWebWin.setMenu(null);
    leetermWebWin.loadURL(targetUrl);
    leetermWebWin.on('closed', () => { leetermWebWin = null; });
    return;
  }
  shell.openExternal(targetUrl);
}

function stopCs2AutoMinimizeWatch() {
  if (cs2WatchTimer) {
    clearInterval(cs2WatchTimer);
    cs2WatchTimer = null;
  }
  cs2AutoMinimized = false;
}

function startCs2AutoMinimizeWatch() {
  stopCs2AutoMinimizeWatch();
  cs2WatchTimer = setInterval(() => {
    if (!gameModeWin || gameModeWin.isDestroyed()) {
      stopCs2AutoMinimizeWatch();
      return;
    }
    exec('tasklist /FI "IMAGENAME eq cs2.exe" /NH', { windowsHide: true }, (err, stdout) => {
      if (err || !stdout) return;
      if (String(stdout).toLowerCase().includes('cs2.exe') && !cs2AutoMinimized) {
        cs2AutoMinimized = true;
        if (gameModeWin && !gameModeWin.isDestroyed() && !gameModeWin.isMinimized()) {
          gameModeWin.minimize();
        }
        stopCs2AutoMinimizeWatch();
      }
    });
  }, 2000);
}

function handleGameModeToggle(enable, withCs2) {
  if (enable) {
    gameModeAllowClose = false;
    if (withCs2) {
      launchCleanCs2(true);
    } else {
      runEngine('gamemode_on', '', currentRate);
    }
    if (gameModeWin && !gameModeWin.isDestroyed()) {
      gameModeWin.show();
      gameModeWin.focus();
    } else {
      gameModeWin = new BrowserWindow({
        fullscreen: true,
        frame: false,
        alwaysOnTop: false,
        closable: false,
        minimizable: true,
        backgroundColor: '#060608',
        title: 'LEETED™ GAME MODE',
        webPreferences: {
          preload: path.join(__dirname, 'preload.js'),
          contextIsolation: true,
          nodeIntegration: false
        }
      });
      gameModeWin.setMenu(null);
      gameModeWin.loadFile(path.join(__dirname, 'renderer', 'gamemode.html'), { query: { v: '1.33.7.014' } });
      gameModeWin.on('close', (e) => {
        if (!gameModeAllowClose && !isAppQuitting) {
          e.preventDefault();
        }
      });
      gameModeWin.on('closed', () => {
        stopCs2AutoMinimizeWatch();
        stopGameModeGuardLoop();
        gameModeWin = null;
      });
    }
    startCs2AutoMinimizeWatch();
    startGameModeGuardLoop();
    sendToUI({ type: 'gamemode', active: true, text: 'GAME MODE gestartet (Explorer & Browser beendet, Whitelist + Hardware-Guard aktiv).' });
  } else {
    stopCs2AutoMinimizeWatch();
    stopGameModeGuardLoop();
    gameModeAllowClose = true;
    runEngine('gamemode_off', '', currentRate);
    if (leetermWebWin && !leetermWebWin.isDestroyed()) {
      leetermWebWin.destroy();
      leetermWebWin = null;
    }
    if (gameModeWin && !gameModeWin.isDestroyed()) {
      try { gameModeWin.setClosable(true); } catch (_) {}
      gameModeWin.destroy();
      gameModeWin = null;
    }
    if (win && !win.isDestroyed()) {
      win.show();
      win.focus();
    }
    sendToUI({ type: 'gamemode', active: false, text: 'GAME MODE beendet (Windows Explorer wiederhergestellt).' });
  }
}

app.whenReady().then(() => {
  startLeetermWebServer();
  const primaryWa = screen.getPrimaryDisplay().workAreaSize;
  const initW = Math.min(1280, Math.max(980, Math.round(primaryWa.width * 0.88)));
  const initH = Math.min(840, Math.max(660, Math.round(primaryWa.height * 0.88)));

  win = new BrowserWindow({
    width: initW,
    height: initH,
    minWidth: 860,
    minHeight: 560,
    frame: false,
    show: false,
    backgroundColor: '#060608',
    title: 'LEETED R14 PRO wxr.on1 [v1.33.7.014[beta]] — LEETED™ | Eine DkZ™ Entwicklung.',
    webPreferences: {
      preload: path.join(__dirname, 'preload.js'),
      contextIsolation: true,
      nodeIntegration: false
    }
  });

  // Entferne Standard-Menü (damit Electron keine ZoomIn/ZoomOut Accelerators auf STRG +/- registriert)
  win.setMenu(null);
  lockKeyboardAndPinchZoom(win);
  win.on('resize', () => autoScaleMainWindow());
  win.on('maximize', () => setTimeout(autoScaleMainWindow, 30));
  win.on('unmaximize', () => setTimeout(autoScaleMainWindow, 30));
  win.webContents.on('did-finish-load', () => {
    autoScaleMainWindow();
  });
  win.once('ready-to-show', () => {
    win.show();
    win.maximize();
    win.focus();
    autoScaleMainWindow();
  });

  win.loadFile(path.join(__dirname, 'renderer', 'index.html'));
  win.show();
  win.maximize();
  ensureGraphicalTrayWindow();

  // UNZERSTÖRBAR: Klick auf X oder Alt+F4 schließt NICHT, sondern legt es rechts unten in den System-Tray!
  win.on('close', (e) => {
    e.preventDefault();
    win.hide();
    if (tray) {
      tray.displayBalloon({
        title: currentLang === 'en' ? 'LEETED Setup v1.33.7.77 PRO (System Tray Active)' : 'LEETED Setup v1.33.7.77 PRO (Taskleiste Aktiv)',
        content: currentLang === 'en'
          ? 'Running unclosably in the background! Right-click the tray icon for the graphical DkZ_LEETED quick menu.'
          : 'Läuft unzerstörbar im Hintergrund! Rechtsklick auf das Tray-Icon öffnet das grafische DkZ_LEETED Schnellmenü.'
      });
    }
  });

  tray = new Tray(createLeetedTrayIcon(currentTheme));
  // Linksklick: Hauptfenster zeigen/fokussieren
  tray.on('click', () => {
    if (!win) return;
    if (win.isVisible()) {
      win.focus();
    } else {
      win.show();
      win.focus();
    }
  });
  // Rechtsklick: Grafisches DkZ_LEETED Menü unten in der Startleiste öffnen!
  tray.on('right-click', () => {
    showGraphicalTrayMenu();
  });
  broadcastTrayState();

  // Starte automatische System-Analyse & Crash-Safe Git-Vault Resume beim Start
  setTimeout(() => {
    runGitVault('status');
    runEngine('analyze', '', currentRate);
  }, 800);

  // Zero-Storm Kernel Mouse 1:1 Watchdog: 1x beim Boot, danach nur alle 60s & NIEMALS waehrend cs2.exe laeuft!
  function runWatchdogIfNotInGame() {
    exec('tasklist /FI "IMAGENAME eq cs2.exe" /NH', { windowsHide: true }, (err, stdout) => {
      if (!err && stdout && String(stdout).toLowerCase().includes('cs2.exe')) return;
      runEngine('mouse_watchdog', '', currentRate);
    });
  }
  setTimeout(() => runWatchdogIfNotInGame(), 1500);
  setInterval(runWatchdogIfNotInGame, 60000);

  // GitHub Auto-Update & Repo-Abgleich (7IKED/LEETED-R14-PRO main — pausiert waehrend cs2.exe laeuft!)
  setTimeout(() => runAutoUpdateCycle(false), 6000);
  setInterval(() => runAutoUpdateCycle(false), 30 * 60 * 1000);
});

ipcMain.on('vault-action', (_, payload) => {
  runGitVault((payload && payload.action) || 'status', payload || {});
});

ipcMain.on('run', (_, payload) => {
  runEngine(payload.mode, payload.include || '', payload.rate || currentRate, payload);
});

ipcMain.on('sync-ui-state', (_, st) => {
  if (!st) return;
  if (st.theme && st.theme !== currentTheme) {
    currentTheme = st.theme;
  }
  if (st.lang && st.lang !== currentLang) {
    currentLang = st.lang;
  }
  broadcastTrayState();
  if (win && !win.isDestroyed() && st.fromTray) {
    win.webContents.send('engine', { type: 'ui_sync', theme: currentTheme, lang: currentLang });
  }
});

ipcMain.on('tray-action', (_, payload) => {
  if (!payload) return;
  const act = payload.action;
  if (act === 'open-main') {
    if (trayWin && !trayWin.isDestroyed()) trayWin.hide();
    if (win) { win.show(); win.focus(); }
  } else if (act === 'close-tray') {
    if (trayWin && !trayWin.isDestroyed()) trayWin.hide();
  } else if (act === 'set-rate') {
    currentRate = payload.rate || 'LOW';
    runEngine('rate_live', '', currentRate);
    broadcastTrayState();
  } else if (act === 'calibrate-ttl') {
    runEngine('ttl_calibrate', '', currentRate);
  } else if (act === 'set-ttl') {
    currentTTL = Number(payload.ttl || 58);
    runEngine('ttl_set', '', currentRate, { customTTL: currentTTL });
    broadcastTrayState();
  } else if (act === 'set-threads') {
    currentThreads = Number(payload.threads || 12);
    runEngine('threads_set', '', currentRate, { threads: currentThreads });
    broadcastTrayState();
  } else if (act === 'set-pin') {
    isPinFixed = Boolean(payload.pinned);
    runEngine('pin_set', '', currentRate, { pinned: isPinFixed ? 1 : 0 });
    broadcastTrayState();
  } else if (act === 'toggle-aot') {
    isAlwaysOnTop = !isAlwaysOnTop;
    if (win) win.setAlwaysOnTop(isAlwaysOnTop, 'screen-saver');
    sendToUI({ type: 'window_pin', alwaysOnTop: isAlwaysOnTop });
    broadcastTrayState();
  } else if (act === 'display-switch') {
    triggerDisplaySwitch(String(payload.mode || '1'));
    if (trayWin && !trayWin.isDestroyed()) trayWin.hide();
  } else if (act === 'open-direct') {
    openDirectTarget(payload.target);
    if (trayWin && !trayWin.isDestroyed()) trayWin.hide();
  } else if (act === 'pure-clean') {
    runEngine('pure_clean', '', currentRate);
    if (trayWin && !trayWin.isDestroyed()) trayWin.hide();
  } else if (act === 'set-theme') {
    currentTheme = payload.theme || 'dark';
    broadcastTrayState();
    sendToUI({ type: 'ui_sync', theme: currentTheme, lang: currentLang });
  } else if (act === 'set-lang') {
    currentLang = payload.lang || 'de';
    broadcastTrayState();
    sendToUI({ type: 'ui_sync', theme: currentTheme, lang: currentLang });
  }
});

ipcMain.on('win', (_, payload) => {
  if (!win) return;
  const cmd = typeof payload === 'string' ? payload : payload.cmd;
  if (cmd === 'min') win.minimize();
  else if (cmd === 'max') win.isMaximized() ? win.unmaximize() : win.maximize();
  else if (cmd === 'close') {
    win.hide();
    if (tray) {
      tray.displayBalloon({
        title: currentLang === 'en' ? 'LEETED v1.33.7.77 PRO — Docked in System Tray' : 'LEETED v1.33.7.77 PRO — Im System-Tray verankert',
        content: currentLang === 'en'
          ? 'Right-click the LEETED tray icon to open the graphical DkZ_LEETED control menu!'
          : 'Rechtsklick unten rechts auf das LEETED-Icon öffnet das grafische DkZ_LEETED Steuerungs-Menü!'
      });
    }
  } else if (cmd === 'aot') {
    isAlwaysOnTop = !isAlwaysOnTop;
    win.setAlwaysOnTop(isAlwaysOnTop, 'screen-saver');
    sendToUI({ type: 'window_pin', alwaysOnTop: isAlwaysOnTop });
    broadcastTrayState();
  } else if (cmd === 'opacity') {
    const op = Math.max(0.35, Math.min(1.0, Number(payload.val || 1)));
    win.setOpacity(op);
  }
});

ipcMain.on('open-direct', (_, target) => openDirectTarget(target));
ipcMain.on('display-switch', (_, mode) => triggerDisplaySwitch(mode));
ipcMain.handle('get-tools', async () => getToolsCatalog());
function resolveHandbookFile(rawRel) {
  const cleanRel = String(rawRel || '').replace(/\\/g, '/').replace(/^\/+/, '');
  if (!cleanRel || cleanRel.includes('..') || cleanRel.includes('\0')) return null;
  const bases = [
    'C:\\Program Files\\leeted\\wxr.on1\\handbooks',
    path.join(__dirname, 'handbooks'),
    'C:\\DEVKiTZ\\01_PROJECTS\\LEETED_R14_STAGING\\docs'
  ];
  for (const base of bases) {
    if (!fs.existsSync(base)) continue;
    const rb = path.resolve(base);
    const full = path.resolve(path.join(rb, cleanRel));
    if (!full.startsWith(rb + path.sep) && full !== rb) continue;
    if (fs.existsSync(full) && fs.statSync(full).isFile()) return full;
  }
  return null;
}

ipcMain.handle('read-handbook-md', async (_, relPath) => {
  const fp = resolveHandbookFile(relPath);
  if (!fp) return { ok: false, text: '', error: 'Handbuch-Datei nicht gefunden.' };
  try {
    return { ok: true, file: fp, text: fs.readFileSync(fp, 'utf8') };
  } catch (e) {
    return { ok: false, text: '', error: e.message };
  }
});

ipcMain.on('open-handbook-external', (_, relPath) => {
  const fp = resolveHandbookFile(relPath);
  if (fp) shell.openPath(fp);
});

ipcMain.on('launch-tool', (_, id) => {
  if (id === 'npi') {
    runEngine('npi_open', '', currentRate);
    sendToUI({ type: 'raw', text: (currentLang === 'en' ? '[PROGRAMS] NVIDIA Profile Inspector (BIG Clan / 999 FPS) opened.' : '[PROGRAMME] NVIDIA Profile Inspector (BIG Clan / 999 FPS) geoeffnet.') });
    return;
  }
  const list = getToolsCatalog();
  const found = list.find(x => x.id === id);
  if (found && found.installed && found.path) {
    if (id === 'leeted_check_18' && found.path.toLowerCase().endsWith('.exe')) {
      spawn('cmd.exe', ['/c', 'start', 'LEETED Check v1.01.1_18', found.path], { detached: true, stdio: 'ignore', windowsHide: true }).unref();
    } else {
      shell.openPath(found.path);
    }
    sendToUI({ type: 'raw', text: (currentLang === 'en' ? '[PROGRAMS] Launched: ' : '[PROGRAMME] Gestartet: ') + found.name + ' (' + found.path + ')' });
  }
});
ipcMain.on('install-tool', (_, id) => {
  runEngine('install_tool', '', currentRate, { toolId: id });
});
ipcMain.on('open-discord-pip', () => openDiscordPiP());
ipcMain.on('teamspeak-action', () => runEngine('teamspeak_action', '', currentRate));
ipcMain.on('open-server-picker', () => openServerPicker());
ipcMain.on('open-leeterm-web', (_, route) => openLeetermWeb(route));
ipcMain.on('game-mode-toggle', (_, payload) => {
  const p = payload || {};
  if (p.minimize) {
    if (gameModeWin && !gameModeWin.isDestroyed()) gameModeWin.minimize();
    return;
  }
  handleGameModeToggle(Boolean(p.enable), Boolean(p.withCs2));
});

// Niemals beim Schließen des Fensters beenden — bleibt im System-Tray!
app.on('window-all-closed', (e) => {
  if (e && e.preventDefault) e.preventDefault();
});

