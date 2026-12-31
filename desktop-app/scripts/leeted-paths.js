'use strict';

const fs = require('fs');
const path = require('path');
const os = require('os');
const { execSync } = require('child_process');

let cachedSteamRoot = null;
let cachedCs2Root = null;
let cachedCsgoCfgDir = null;
let cachedSteamUserId = null;
let cachedUserVaultDir = null;

function regQueryValue(keyPath, valueName) {
  try {
    const out = execSync(`reg query "${keyPath}" /v "${valueName}"`, {
      encoding: 'utf8',
      stdio: ['ignore', 'pipe', 'ignore'],
      windowsHide: true,
      timeout: 3000
    });
    const re = new RegExp(`^\\s*${valueName}\\s+REG_\\S+\\s+(.+)$`, 'im');
    const m = out.match(re);
    return m ? m[1].trim() : '';
  } catch (_) {
    return '';
  }
}

function resolveSteamRoot() {
  if (cachedSteamRoot) return cachedSteamRoot;
  const regVal = regQueryValue('HKCU\\Software\\Valve\\Steam', 'SteamPath');
  if (regVal) {
    const norm = path.normalize(regVal.replace(/\//g, '\\'));
    if (fs.existsSync(norm)) {
      cachedSteamRoot = norm;
      return cachedSteamRoot;
    }
  }
  const cands = [
    'C:\\Program Files (x86)\\Steam',
    'C:\\Program Files\\Steam',
    'D:\\Steam',
    'E:\\Steam',
    'D:\\SteamLibrary'
  ];
  cachedSteamRoot = cands.find((p) => fs.existsSync(p)) || 'C:\\Program Files (x86)\\Steam';
  return cachedSteamRoot;
}

function listSteamLibraryRoots(steamRoot) {
  const root = steamRoot || resolveSteamRoot();
  const libs = [root];
  const vdf = path.join(root, 'steamapps', 'libraryfolders.vdf');
  try {
    if (fs.existsSync(vdf)) {
      const raw = fs.readFileSync(vdf, 'utf8');
      const re = /"path"\s+"([^"]+)"/g;
      let m;
      while ((m = re.exec(raw)) !== null) {
        const lib = path.normalize(m[1].replace(/\\\\/g, '\\'));
        if (lib && !libs.some((x) => x.toLowerCase() === lib.toLowerCase())) {
          libs.push(lib);
        }
      }
    }
  } catch (_) {}
  return libs;
}

function resolveCs2Root(steamRoot) {
  if (cachedCs2Root) return cachedCs2Root;
  const root = steamRoot || resolveSteamRoot();
  const libs = listSteamLibraryRoots(root);
  for (const lib of libs) {
    const cand = path.join(lib, 'steamapps', 'common', 'Counter-Strike Global Offensive');
    if (fs.existsSync(path.join(cand, 'game', 'csgo', 'cfg')) || fs.existsSync(path.join(cand, 'game', 'bin', 'win64', 'cs2.exe'))) {
      cachedCs2Root = cand;
      return cachedCs2Root;
    }
  }
  cachedCs2Root = path.join(root, 'steamapps', 'common', 'Counter-Strike Global Offensive');
  return cachedCs2Root;
}

function resolveCsgoCfgDir(steamRoot) {
  if (cachedCsgoCfgDir) return cachedCsgoCfgDir;
  cachedCsgoCfgDir = path.join(resolveCs2Root(steamRoot), 'game', 'csgo', 'cfg');
  return cachedCsgoCfgDir;
}

function resolveSteamUserId(steamRoot) {
  if (cachedSteamUserId) return cachedSteamUserId;
  const root = steamRoot || resolveSteamRoot();
  const udDir = path.join(root, 'userdata');
  const activeRaw = regQueryValue('HKCU\\Software\\Valve\\Steam\\ActiveProcess', 'ActiveUser');
  if (activeRaw) {
    const activeNum = activeRaw.startsWith('0x') ? parseInt(activeRaw, 16) : parseInt(activeRaw, 10);
    if (Number.isFinite(activeNum) && activeNum > 0) {
      const idStr = String(activeNum);
      if (fs.existsSync(path.join(udDir, idStr))) {
        cachedSteamUserId = idStr;
        return cachedSteamUserId;
      }
    }
  }
  if (fs.existsSync(path.join(udDir, '52645'))) {
    cachedSteamUserId = '52645';
    return cachedSteamUserId;
  }
  try {
    if (fs.existsSync(udDir)) {
      const dirs = fs.readdirSync(udDir)
        .filter((n) => /^\d+$/.test(n))
        .map((n) => {
          const full = path.join(udDir, n);
          const has730 = fs.existsSync(path.join(full, '730', 'local', 'cfg'));
          const hasVdf = fs.existsSync(path.join(full, 'config', 'localconfig.vdf'));
          let mtime = 0;
          try { mtime = fs.statSync(full).mtimeMs; } catch (_) {}
          return { n, score: (has730 ? 2 : 0) + (hasVdf ? 1 : 0), mtime };
        })
        .filter((d) => d.score > 0)
        .sort((a, b) => (b.score - a.score) || (b.mtime - a.mtime));
      if (dirs.length) {
        cachedSteamUserId = dirs[0].n;
        return cachedSteamUserId;
      }
    }
  } catch (_) {}
  cachedSteamUserId = '52645';
  return cachedSteamUserId;
}

function resolveUserVaultDir() {
  if (cachedUserVaultDir) return cachedUserVaultDir;
  if (fs.existsSync('C:\\DEVKiTZ\\04_SYSTEM\\LEETED_USER_VAULTS') || fs.existsSync('C:\\DEVKiTZ\\04_SYSTEM')) {
    cachedUserVaultDir = 'C:\\DEVKiTZ\\04_SYSTEM\\LEETED_USER_VAULTS';
  } else {
    const base = process.env.LOCALAPPDATA || path.join(os.homedir(), 'AppData', 'Local');
    cachedUserVaultDir = path.join(base, 'LEETED', 'USER_VAULTS');
  }
  try {
    if (!fs.existsSync(cachedUserVaultDir)) fs.mkdirSync(cachedUserVaultDir, { recursive: true });
  } catch (_) {}
  return cachedUserVaultDir;
}

function resolveWxrRoot() {
  const std = 'C:\\Program Files\\leeted\\wxr.on1';
  if (fs.existsSync(std)) return std;
  return path.resolve(__dirname, '..', '..', '..');
}

module.exports = {
  resolveSteamRoot,
  listSteamLibraryRoots,
  resolveCs2Root,
  resolveCsgoCfgDir,
  resolveSteamUserId,
  resolveUserVaultDir,
  resolveWxrRoot
};
