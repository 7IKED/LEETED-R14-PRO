'use strict';

const https = require('https');
const crypto = require('crypto');
const fs = require('fs');
const path = require('path');
const os = require('os');
const vm = require('vm');
const { execFile } = require('child_process');

const leetedPaths = require('./leeted-paths');

const REPO_OWNER = '7IKED';
const REPO_NAME = 'LEETED-R14-PRO';
const REPO_BRANCH = 'main';
const REPO_URL = `https://github.com/${REPO_OWNER}/${REPO_NAME}`;
const STATE_DIR = leetedPaths.resolveUserVaultDir();
const STATE_FILE = path.join(STATE_DIR, 'AUTOUPDATE_STATE.json');
const BACKUPS_ROOT = path.join(os.homedir(), 'Documents', 'LEETED_BACKUPS');

const WXR_ROOT = leetedPaths.resolveWxrRoot();
const WXR_APP = path.join(WXR_ROOT, 'resources', 'app');
const WXR_SCRIPTS = path.join(WXR_ROOT, 'scripts');
const STAGING_ROOT = 'C:\\DEVKiTZ\\01_PROJECTS\\LEETED_R14_STAGING';
const LEETERM_ROOT = 'C:\\DEVKiTZ\\01_PROJECTS\\LEETERM_WEB_TM';
const CSGO_CFG = leetedPaths.resolveCsgoCfgDir();
const STARTUP_SYS = 'C:\\DEVKiTZ\\04_SYSTEM\\startup';

const CORE_FALLBACK_FILES = [
  'desktop-app/main.js',
  'desktop-app/preload.js',
  'desktop-app/package.json',
  'desktop-app/renderer/index.html',
  'desktop-app/renderer/gamemode.html',
  'desktop-app/renderer/tray.html',
  'desktop-app/renderer/dkz-feature-toggles.js',
  'desktop-app/renderer/dkz-leeterm-drawer.js',
  'desktop-app/scripts/leeterm-server.js',
  'desktop-app/scripts/leeted-autoupdate.js',
  'desktop-app/scripts/leeted-paths.js',
  'desktop-app/scripts/LEETED_Engine.ps1',
  'startup/BOOTSTRAP_LEETED.ps1',
  'startup/dkz-cs2-clean-start.ps1',
  'startup/dkz-cs2-pro-restore.ps1'
];

function isProtectedRepoPath(repoPath) {
  const p = String(repoPath || '').replace(/\\/g, '/').replace(/^\/+/, '');
  if (!p || p.includes('..')) return true;
  if (p.startsWith('cfg/user/')) return true;
  if (p === 'cfg/leeted/R14_DASHBOARD_LOCK.cfg') return true;
  if (p.includes('LEETED_USER_VAULTS') || p.includes('LEETED_BACKUPS')) return true;
  return false;
}

function mapRepoPathToTargets(repoPath) {
  const p = String(repoPath || '').replace(/\\/g, '/').replace(/^\/+/, '');
  if (isProtectedRepoPath(p)) return [];
  if (p.startsWith('desktop-app/')) {
    const rel = p.slice('desktop-app/'.length);
    if (!rel) return [];
    const targets = [path.join(WXR_APP, rel)];
    if (fs.existsSync(path.join(STAGING_ROOT, 'app'))) {
      targets.push(path.join(STAGING_ROOT, 'app', rel));
    }
    if (['renderer/gamemode.html', 'renderer/dkz-feature-toggles.js', 'renderer/dkz-leeterm-drawer.js'].includes(rel) && fs.existsSync(LEETERM_ROOT)) {
      targets.push(path.join(LEETERM_ROOT, path.basename(rel)));
    }
    return targets;
  }
  if (p.startsWith('startup/')) {
    const rel = p.slice('startup/'.length);
    if (!rel) return [];
    const targets = [path.join(WXR_SCRIPTS, rel), path.join(WXR_APP, 'scripts', rel)];
    if (fs.existsSync(STARTUP_SYS)) targets.push(path.join(STARTUP_SYS, rel));
    if (fs.existsSync(path.join(STAGING_ROOT, 'startup'))) targets.push(path.join(STAGING_ROOT, 'startup', rel));
    return targets;
  }
  if (p === 'cfg/valve.rc' || p.startsWith('cfg/leeted/')) {
    const rel = p.slice('cfg/'.length);
    const targets = [path.join(CSGO_CFG, rel)];
    if (fs.existsSync(path.join(STAGING_ROOT, 'cfg'))) targets.push(path.join(STAGING_ROOT, 'cfg', rel));
    return targets;
  }
  return [];
}

function loadState() {
  const def = {
    repo: `${REPO_OWNER}/${REPO_NAME}`,
    branch: REPO_BRANCH,
    repoUrl: REPO_URL,
    autoUpdateEnabled: true,
    lastRemoteSha: '',
    lastCheckedAt: '',
    lastSyncedAt: '',
    lastError: '',
    changedCount: 0,
    changedFiles: [],
    updatedFiles: [],
    inSync: false,
    requiresMainRestart: false
  };
  try {
    if (fs.existsSync(STATE_FILE)) {
      const parsed = JSON.parse(fs.readFileSync(STATE_FILE, 'utf8').replace(/^\uFEFF/, ''));
      if (parsed && typeof parsed === 'object') return Object.assign(def, parsed);
    }
  } catch (_) {}
  return def;
}

function saveState(st) {
  try {
    if (!fs.existsSync(STATE_DIR)) fs.mkdirSync(STATE_DIR, { recursive: true });
    fs.writeFileSync(STATE_FILE, Buffer.from(JSON.stringify(st, null, 2), 'utf8'));
  } catch (_) {}
}

function gitBlobSha(buf) {
  const h = crypto.createHash('sha1');
  h.update(`blob ${buf.length}\0`);
  h.update(buf);
  return h.digest('hex');
}

function localFileMatchesBlobSha(filePath, targetSha) {
  if (!fs.existsSync(filePath)) return false;
  try {
    const raw = fs.readFileSync(filePath);
    if (gitBlobSha(raw) === targetSha) return true;
    const textUtf8 = raw.toString('utf8');
    const noBom = textUtf8.replace(/^\uFEFF/, '');
    const lf = noBom.replace(/\r\n/g, '\n');
    const crlf = lf.replace(/\n/g, '\r\n');
    if (gitBlobSha(Buffer.from(noBom, 'utf8')) === targetSha) return true;
    if (gitBlobSha(Buffer.from(lf, 'utf8')) === targetSha) return true;
    if (gitBlobSha(Buffer.from(crlf, 'utf8')) === targetSha) return true;
    const withBomLf = Buffer.concat([Buffer.from([0xEF, 0xBB, 0xBF]), Buffer.from(lf, 'utf8')]);
    const withBomCrlf = Buffer.concat([Buffer.from([0xEF, 0xBB, 0xBF]), Buffer.from(crlf, 'utf8')]);
    if (gitBlobSha(withBomLf) === targetSha) return true;
    if (gitBlobSha(withBomCrlf) === targetSha) return true;
    return false;
  } catch (_) {
    return false;
  }
}

function httpsGetBuffer(url, timeoutMs = 8000, redirects = 0) {
  return new Promise((resolve, reject) => {
    if (redirects > 4) return reject(new Error('Too many redirects'));
    const req = https.get(url, {
      timeout: timeoutMs,
      headers: {
        'User-Agent': 'LEETED-R14-AutoUpdater/1.33.7.014',
        'Accept': 'application/vnd.github+json'
      }
    }, (res) => {
      if (res.statusCode >= 300 && res.statusCode < 400 && res.headers.location) {
        res.resume();
        return httpsGetBuffer(res.headers.location, timeoutMs, redirects + 1).then(resolve).catch(reject);
      }
      if (res.statusCode !== 200) {
        res.resume();
        return reject(new Error(`HTTP ${res.statusCode} for ${url}`));
      }
      const chunks = [];
      res.on('data', (c) => chunks.push(c));
      res.on('end', () => resolve(Buffer.concat(chunks)));
    });
    req.on('timeout', () => { req.destroy(new Error(`Timeout after ${timeoutMs}ms`)); });
    req.on('error', reject);
  });
}

async function httpsGetJson(url, timeoutMs = 8000) {
  const buf = await httpsGetBuffer(url, timeoutMs);
  return JSON.parse(buf.toString('utf8'));
}

function isCs2Running() {
  return new Promise((resolve) => {
    execFile('tasklist', ['/FI', 'IMAGENAME eq cs2.exe', '/NH'], { timeout: 2500, windowsHide: true }, (err, stdout) => {
      resolve(Boolean(!err && stdout && String(stdout).toLowerCase().includes('cs2.exe')));
    });
  });
}

function getRemoteShaViaGit() {
  return new Promise((resolve) => {
    execFile('git', ['ls-remote', `${REPO_URL}.git`, `refs/heads/${REPO_BRANCH}`], { timeout: 6000, windowsHide: true }, (err, stdout) => {
      if (err || !stdout) return resolve('');
      const m = String(stdout).trim().match(/^([0-9a-f]{40})\s+/i);
      return resolve(m ? m[1] : '');
    });
  });
}

function validateDownloadedFile(repoPath, buf) {
  if (!buf || buf.length === 0) return { ok: false, reason: 'empty' };
  const ext = path.extname(repoPath).toLowerCase();
  const txt = buf.toString('utf8').replace(/^\uFEFF/, '');
  if (ext === '.json') {
    try { JSON.parse(txt); } catch (e) { return { ok: false, reason: `invalid json: ${e.message}` }; }
  } else if (ext === '.js') {
    try { new vm.Script(txt, { filename: repoPath }); } catch (e) { return { ok: false, reason: `invalid js: ${e.message}` }; }
  } else if (ext === '.html') {
    if (!/<\/html>/i.test(txt)) return { ok: false, reason: 'incomplete html (missing </html>)' };
  }
  return { ok: true };
}

function normalizeBufferForWrite(repoPath, buf) {
  const ext = path.extname(repoPath).toLowerCase();
  if (ext === '.ps1') {
    if (buf.length >= 3 && buf[0] === 0xEF && buf[1] === 0xBB && buf[2] === 0xBF) return buf;
    return Buffer.concat([Buffer.from([0xEF, 0xBB, 0xBF]), buf]);
  }
  if (ext === '.cfg' || ext === '.rc') {
    if (buf.length >= 3 && buf[0] === 0xEF && buf[1] === 0xBB && buf[2] === 0xBF) return buf.slice(3);
  }
  return buf;
}

async function checkForUpdates() {
  const st = loadState();
  const checkedAt = new Date().toISOString();
  try {
    let remoteSha = '';
    let changed = [];
    let method = 'github_api';

    try {
      const commit = await httpsGetJson(`https://api.github.com/repos/${REPO_OWNER}/${REPO_NAME}/commits/${REPO_BRANCH}`, 7000);
      remoteSha = String((commit && commit.sha) || '').trim();
      const treeRes = await httpsGetJson(`https://api.github.com/repos/${REPO_OWNER}/${REPO_NAME}/git/trees/${remoteSha || REPO_BRANCH}?recursive=1`, 9000);
      const tree = Array.isArray(treeRes && treeRes.tree) ? treeRes.tree : [];
      for (const node of tree) {
        if (!node || node.type !== 'blob') continue;
        const targets = mapRepoPathToTargets(node.path);
        if (!targets.length) continue;
        const primary = targets[0];
        if (!localFileMatchesBlobSha(primary, node.sha)) {
          changed.push({ path: node.path, sha: node.sha, primary });
        }
      }
    } catch (apiErr) {
      method = 'raw_fallback';
      remoteSha = await getRemoteShaViaGit();
      for (const rel of CORE_FALLBACK_FILES) {
        const targets = mapRepoPathToTargets(rel);
        if (!targets.length) continue;
        try {
          const buf = await httpsGetBuffer(`https://raw.githubusercontent.com/${REPO_OWNER}/${REPO_NAME}/${REPO_BRANCH}/${rel}`, 5000);
          const remoteBlob = gitBlobSha(buf);
          if (!localFileMatchesBlobSha(targets[0], remoteBlob)) {
            changed.push({ path: rel, sha: remoteBlob, primary: targets[0] });
          }
        } catch (_) {}
      }
      if (!remoteSha) throw apiErr;
    }

    const next = Object.assign({}, st, {
      lastRemoteSha: remoteSha,
      lastCheckedAt: checkedAt,
      lastError: '',
      method,
      changedCount: changed.length,
      changedFiles: changed.map((c) => c.path),
      inSync: changed.length === 0
    });
    saveState(next);
    return Object.assign({ ok: true, changed }, next);
  } catch (err) {
    const next = Object.assign({}, st, {
      lastCheckedAt: checkedAt,
      lastError: err ? String(err.message || err) : 'network error'
    });
    saveState(next);
    return Object.assign({ ok: false, error: next.lastError, changed: [] }, next);
  }
}

async function syncFromGitHub(opts = {}) {
  if (!opts.force && (await isCs2Running())) {
    const st = loadState();
    return Object.assign({ ok: true, deferred: true, reason: 'cs2_running', updated: [] }, st);
  }
  const chk = await checkForUpdates();
  if (!chk.ok) return Object.assign({ ok: false, updated: [] }, chk);
  if (!chk.changed || chk.changed.length === 0) {
    return Object.assign({ ok: true, updated: [], rendererReload: false, requiresMainRestart: false }, loadState());
  }

  const stamp = new Date().toISOString().replace(/[-:]/g, '').replace(/\..+$/, '').replace('T', '_');
  const bkBase = path.join(BACKUPS_ROOT, `AutoUpdate_${stamp}`);
  const updated = [];
  const skipped = [];
  let requiresMainRestart = false;
  let rendererReload = false;

  for (const item of chk.changed) {
    const targets = mapRepoPathToTargets(item.path);
    if (!targets.length) continue;
    try {
      const rawBuf = await httpsGetBuffer(`https://raw.githubusercontent.com/${REPO_OWNER}/${REPO_NAME}/${REPO_BRANCH}/${item.path}`, 9000);
      const val = validateDownloadedFile(item.path, rawBuf);
      if (!val.ok) {
        skipped.push({ path: item.path, reason: val.reason });
        continue;
      }
      const outBuf = normalizeBufferForWrite(item.path, rawBuf);
      for (const tPath of targets) {
        if (fs.existsSync(tPath)) {
          const bkRel = path.join(bkBase, item.path.replace(/\//g, path.sep));
          fs.mkdirSync(path.dirname(bkRel), { recursive: true });
          if (!fs.existsSync(bkRel)) fs.copyFileSync(tPath, bkRel);
        }
        fs.mkdirSync(path.dirname(tPath), { recursive: true });
        const tmp = `${tPath}.tmp_upd`;
        fs.writeFileSync(tmp, outBuf);
        fs.renameSync(tmp, tPath);
      }
      updated.push(item.path);
      if (item.path === 'desktop-app/main.js' || item.path === 'desktop-app/preload.js' || item.path.startsWith('desktop-app/scripts/leeterm-server.js')) {
        requiresMainRestart = true;
      }
      if (item.path.startsWith('desktop-app/renderer/')) {
        rendererReload = true;
      }
    } catch (e) {
      skipped.push({ path: item.path, reason: String(e.message || e) });
    }
  }

  const next = Object.assign({}, loadState(), {
    lastSyncedAt: new Date().toISOString(),
    updatedFiles: updated,
    changedCount: skipped.length,
    changedFiles: skipped.map((s) => s.path),
    inSync: skipped.length === 0,
    requiresMainRestart
  });
  saveState(next);
  return Object.assign({ ok: true, updated, skipped, backupDir: updated.length ? bkBase : '', rendererReload }, next);
}

function setAutoUpdateEnabled(enabled) {
  const st = loadState();
  st.autoUpdateEnabled = Boolean(enabled);
  saveState(st);
  return Object.assign({ ok: true }, st);
}

module.exports = {
  REPO_URL,
  REPO_OWNER,
  REPO_NAME,
  REPO_BRANCH,
  STATE_FILE,
  loadState,
  checkForUpdates,
  syncFromGitHub,
  setAutoUpdateEnabled,
  isProtectedRepoPath,
  mapRepoPathToTargets,
  isCs2Running
};
