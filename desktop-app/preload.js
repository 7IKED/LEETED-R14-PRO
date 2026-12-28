const { contextBridge, ipcRenderer, webFrame } = require('electron');

// Sofort beim Laden des Preload-Skripts jeden gespeicherten STRG - / STRG + ZoomLevel auf 0 zurücksetzen!
try {
  webFrame.setZoomLevel(0);
  webFrame.setVisualZoomLevelLimits(1, 1);
} catch {}

contextBridge.exposeInMainWorld('leeted', {
  run: (mode, include, rate, extra) => ipcRenderer.send('run', { mode, include, rate, ...(extra || {}) }),
  win: (cmd, val) => ipcRenderer.send('win', { cmd, val }),
  openDirect: (target) => ipcRenderer.send('open-direct', target),
  displaySwitch: (mode) => ipcRenderer.send('display-switch', mode),
  getTools: () => ipcRenderer.invoke('get-tools'),
  launchTool: (id) => ipcRenderer.send('launch-tool', id),
  installTool: (id) => ipcRenderer.send('install-tool', id),
  readHandbookMd: (rel) => ipcRenderer.invoke('read-handbook-md', rel),
  openHandbookExternal: (rel) => ipcRenderer.send('open-handbook-external', rel),
  vaultAction: (action, extra) => ipcRenderer.send('vault-action', { action, ...(extra || {}) }),
  syncUIState: (state) => ipcRenderer.send('sync-ui-state', state),
  trayAction: (action, payload) => ipcRenderer.send('tray-action', { action, ...(payload || {}) }),
  openDiscordPiP: () => ipcRenderer.send('open-discord-pip'),
  teamSpeakAction: () => ipcRenderer.send('teamspeak-action'),
  openServerPicker: () => ipcRenderer.send('open-server-picker'),
  gameMode: (enable, withCs2) => ipcRenderer.send('game-mode-toggle', { enable: Boolean(enable), withCs2: Boolean(withCs2) }),
  minimizeGameMode: () => ipcRenderer.send('game-mode-toggle', { minimize: true }),
  openLeetermWeb: (route) => ipcRenderer.send('open-leeterm-web', route || ''),
  onEngine: cb => ipcRenderer.on('engine', (_, msg) => cb(msg)),
  onExit: cb => ipcRenderer.on('engine-exit', (_, code) => cb(code)),
  onToolsUpdated: cb => ipcRenderer.on('tools-updated', (_, list) => cb(list)),
  onTrayState: cb => ipcRenderer.on('tray-state', (_, state) => cb(state))
});
