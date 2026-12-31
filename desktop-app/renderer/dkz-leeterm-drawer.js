(() => {
  'use strict';

  if (window.DkZLeetermDrawer) return;

  const API_BASE = window.location.protocol === 'file:' ? 'http://127.0.0.1:1337' : '';
  const PEEK_H = 185;
  const MIN_H = 128;

  function esc(s) {
    return String(s == null ? '' : s)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
  }

  const style = document.createElement('style');
  style.id = 'dkz-leeterm-drawer-css';
  style.textContent = `
    .ltdev-dock-hint {
      position: fixed;
      left: 50%;
      bottom: 0;
      transform: translateX(-50%);
      z-index: 82;
      height: 20px;
      padding: 0 14px;
      display: inline-flex;
      align-items: center;
      gap: 8px;
      background: color-mix(in srgb, var(--surface-2, #15151a) 94%, #000);
      color: var(--fg-2, #c9c9d0);
      font-family: 'JetBrains Mono', monospace;
      font-size: 10px;
      letter-spacing: .06em;
      cursor: ns-resize;
      clip-path: polygon(8px 0, calc(100% - 8px) 0, 100% 100%, 0 100%);
      box-shadow: inset 0 1px 0 var(--border-2, rgba(250,30,78,.5));
      user-select: none;
      transition: opacity .18s ease, color .18s ease;
    }
    .ltdev-dock-hint:hover { color: var(--accent, #fa1e4e); }
    .ltdev-dock-hint.hidden { opacity: 0; pointer-events: none; }

    .ltdev-drawer {
      position: fixed;
      left: 0;
      right: 0;
      bottom: 0;
      height: ${PEEK_H}px;
      z-index: 88;
      display: flex;
      flex-direction: column;
      background: color-mix(in srgb, var(--surface-1, #0e0e10) 97%, #000);
      box-shadow: inset 0 1px 0 var(--accent, #fa1e4e), 0 -14px 44px rgba(0, 0, 0, .82);
      transform: translateY(calc(100% + 12px));
      transition: transform .2s cubic-bezier(.22, 1, .36, 1);
      font-family: 'JetBrains Mono', monospace;
      color: var(--fg-1, #f6f6f7);
    }
    .ltdev-drawer.open { transform: translateY(0); }
    .ltdev-drawer.dragging { transition: none; user-select: none; }

    .ltdev-grip {
      height: 14px;
      flex-shrink: 0;
      cursor: ns-resize;
      display: flex;
      align-items: center;
      justify-content: center;
      background: linear-gradient(90deg, transparent, rgba(250, 30, 78, .16), transparent);
      border-bottom: 1px solid var(--border-1, rgba(255,255,255,.1));
      user-select: none;
      touch-action: none;
    }
    [data-theme="matrix"] .ltdev-grip {
      background: linear-gradient(90deg, transparent, rgba(182, 255, 0, .2), transparent);
    }
    .ltdev-grip-pill {
      width: 84px;
      height: 4px;
      background: var(--accent, #fa1e4e);
      opacity: .85;
    }

    .ltdev-head {
      display: flex;
      flex-wrap: wrap;
      align-items: center;
      justify-content: space-between;
      gap: 8px;
      padding: 6px 14px;
      background: var(--surface-2, #15151a);
      border-bottom: 1px solid var(--border-1, rgba(255,255,255,.1));
      font-size: 11px;
    }
    .ltdev-title {
      display: flex;
      align-items: center;
      gap: 9px;
      font-weight: 700;
      color: var(--accent-ink, var(--accent, #fa1e4e));
    }
    .ltdev-dot {
      width: 7px;
      height: 7px;
      border-radius: 50%;
      background: var(--ok, #00d084);
      box-shadow: 0 0 8px var(--ok, #00d084);
    }
    .ltdev-dot.off {
      background: var(--warn, #ffb800);
      box-shadow: 0 0 8px var(--warn, #ffb800);
    }
    .ltdev-actions {
      display: flex;
      flex-wrap: wrap;
      align-items: center;
      gap: 5px;
    }
    .ltdev-btn {
      border: 0;
      cursor: pointer;
      padding: 4px 8px;
      font-family: 'JetBrains Mono', monospace;
      font-size: 10px;
      font-weight: 700;
      text-transform: uppercase;
      background: var(--surface-1, #0e0e10);
      color: var(--fg-2, #c9c9d0);
      clip-path: polygon(5px 0, 100% 0, 100% calc(100% - 5px), calc(100% - 5px) 100%, 0 100%, 0 5px);
      box-shadow: inset 0 0 0 1px var(--border-1, rgba(255,255,255,.12));
    }
    .ltdev-btn:hover {
      color: var(--fg-1, #f6f6f7);
      box-shadow: inset 0 0 0 1px var(--accent, #fa1e4e);
    }
    .ltdev-btn.pri {
      background: var(--accent, #fa1e4e);
      color: #060608;
    }

    .ltdev-log {
      flex: 1;
      min-height: 0;
      overflow-y: auto;
      padding: 9px 14px;
      font-size: 11.5px;
      line-height: 1.48;
      color: var(--fg-2, #c9c9d0);
      background: var(--bg, #060608);
      white-space: pre-wrap;
      word-break: break-word;
      user-select: text;
    }
    .ltdev-ln-acc { color: var(--accent-ink, var(--accent, #fa1e4e)); font-weight: 600; }
    .ltdev-ln-ok  { color: var(--ok, #00d084); }
    .ltdev-ln-err { color: var(--err, #ff3b5c); }
    .ltdev-ln-dim { color: var(--fg-3, #828290); }
    .ltdev-ln-inf { color: var(--info, #4dabf7); }
    .ltdev-ln-warn { color: var(--warn, #ffb800); }
    .ltdev-tabs { display: flex; gap: 4px; align-items: center; }
    .ltdev-tab.on { background: var(--accent, #fa1e4e); color: #060608; box-shadow: none; }
    .ltdev-pane { display: none; flex: 1; min-height: 0; flex-direction: column; }
    .ltdev-pane.on { display: flex; }
    .ltdev-sync-box { padding: 12px 14px; overflow-y: auto; flex: 1; display: grid; gap: 8px; font-size: 11.5px; color: var(--fg-2, #c9c9d0); }

    .ltdev-form {
      display: flex;
      align-items: center;
      gap: 8px;
      padding: 7px 14px;
      background: var(--surface-1, #0e0e10);
      border-top: 1px solid var(--border-1, rgba(255,255,255,.1));
      flex-shrink: 0;
    }
    .ltdev-cwd {
      color: var(--ok, #00d084);
      font-size: 11.5px;
      font-weight: 700;
      white-space: nowrap;
      max-width: 34vw;
      overflow: hidden;
      text-overflow: ellipsis;
    }
    .ltdev-input {
      flex: 1;
      background: transparent;
      border: 0;
      outline: none;
      color: var(--fg-1, #f6f6f7);
      font-family: 'JetBrains Mono', monospace;
      font-size: 12px;
    }
  `;
  document.head.appendChild(style);

  const dockHint = document.createElement('div');
  dockHint.className = 'ltdev-dock-hint';
  dockHint.id = 'ltdevDockHint';
  dockHint.title = 'Klicken oder ziehen zum Hochziehen der LΞΞ7ΞÐ™ Entwicklerkonsole ([ESC])';
  dockHint.innerHTML = '<span>◆ LΞΞ7ΞÐ™ · [ESC] CMD.EXE · LIVE-LOG · TABLET-SYNC · ZIEHEN ZUM OEFFNEN</span>';

  const drawer = document.createElement('section');
  drawer.className = 'ltdev-drawer';
  drawer.id = 'ltdevDrawer';
  drawer.setAttribute('aria-label', 'LΞΞ7ΞÐ™ LEETERM Entwicklerkonsole');
  drawer.innerHTML = `
    <div class="ltdev-grip" id="ltdevGrip" title="Am oberen Rand ziehen zum Hochziehen / Skalieren">
      <div class="ltdev-grip-pill"></div>
    </div>
    <div class="ltdev-head">
      <div class="ltdev-title">
        <span class="ltdev-dot" id="ltdevConnDot"></span>
        <span>LΞΞ7ΞÐ™ · LEETERM[ESC]</span>
        <div class="ltdev-tabs" role="tablist">
          <button type="button" class="ltdev-btn ltdev-tab on" data-ltdev-tab="cmd">[1] CMD.EXE</button>
          <button type="button" class="ltdev-btn ltdev-tab" data-ltdev-tab="log">[2] LIVE-LOG</button>
          <button type="button" class="ltdev-btn ltdev-tab" data-ltdev-tab="sync">[3] TABLET / QR</button>
        </div>
        <span style="color:var(--fg-3,#828290);font-weight:400;" id="ltdevBridgeStat">LEETED.EXE (:1337) ↔ CMD.EXE</span>
      </div>
      <div class="ltdev-actions">
        <button type="button" class="ltdev-btn" data-ltdev-snap="peek">Spalt 185px</button>
        <button type="button" class="ltdev-btn" data-ltdev-snap="half">Split 50%</button>
        <button type="button" class="ltdev-btn" data-ltdev-snap="max">Max 85%</button>
        <button type="button" class="ltdev-btn pri" id="ltdevOpenNativeCmd" title="Lokales Windows cmd.exe Fenster direkt in diesem Pfad oeffnen">CMD.EXE Fenster →</button>
        <button type="button" class="ltdev-btn" id="ltdevBtnClear">Clear</button>
        <button type="button" class="ltdev-btn" id="ltdevBtnClose">ESC ×</button>
      </div>
    </div>
    <div class="ltdev-pane on" id="ltdevPaneCmd">
      <div class="ltdev-log" id="ltdevLog"></div>
      <form class="ltdev-form" id="ltdevForm">
        <span class="ltdev-cwd" id="ltdevCwd">C:\\DEVKiTZ&gt;</span>
        <input type="text" class="ltdev-input" id="ltdevInput" autocomplete="off" spellcheck="false"
          placeholder="Lokaler cmd.exe Befehl (dir, cd, ipconfig, git status) oder: help | status | npi | gamemode cs2 | freq 999 | test">
        <button type="submit" class="ltdev-btn pri">EXEC</button>
      </form>
    </div>
    <div class="ltdev-pane" id="ltdevPaneLog">
      <div class="ltdev-log" id="ltdevLiveFeedLog"></div>
    </div>
    <div class="ltdev-pane" id="ltdevPaneSync">
      <div class="ltdev-sync-box">
        <div><b style="color:var(--ok,#00d084);">TABLET / SMARTPHONE COMPANION (LIVE LAN :1337)</b></div>
        <div id="ltdevSyncUrl">LAN-URL: wird geladen ...</div>
        <div>Ingame Live-Sync Taste: <b style="color:var(--accent,#fa1e4e);">[F12] (links neben DRUCK)</b> oder <b style="color:var(--accent,#fa1e4e);">[ROLLEN]</b> → führt <code>exec user/user_tablet_live.cfg</code> in &lt; 1 ms aus!</div>
        <div style="display:flex;gap:6px;flex-wrap:wrap;margin-top:4px;">
          <button type="button" class="ltdev-btn pri" id="ltdevOpenQrModalBtn">QR-CODE MODAL ÖFFNEN</button>
          <button type="button" class="ltdev-btn" id="ltdevRefreshSyncBtn">STATUS PRÜFEN</button>
        </div>
      </div>
    </div>
  `;

  document.body.appendChild(dockHint);
  document.body.appendChild(drawer);

  const logEl = document.getElementById('ltdevLog');
  const liveFeedEl = document.getElementById('ltdevLiveFeedLog');
  const syncUrlEl = document.getElementById('ltdevSyncUrl');
  const inputEl = document.getElementById('ltdevInput');
  const cwdEl = document.getElementById('ltdevCwd');
  const dotEl = document.getElementById('ltdevConnDot');
  const statEl = document.getElementById('ltdevBridgeStat');
  const gripEl = document.getElementById('ltdevGrip');

  let activeTab = 'cmd';
  function switchTab(name) {
    activeTab = ['cmd', 'log', 'sync'].includes(name) ? name : 'cmd';
    drawer.querySelectorAll('[data-ltdev-tab]').forEach((b) => b.classList.toggle('on', b.getAttribute('data-ltdev-tab') === activeTab));
    document.getElementById('ltdevPaneCmd').classList.toggle('on', activeTab === 'cmd');
    document.getElementById('ltdevPaneLog').classList.toggle('on', activeTab === 'log');
    document.getElementById('ltdevPaneSync').classList.toggle('on', activeTab === 'sync');
    if (activeTab === 'log') renderLiveFeedMirror();
    if (activeTab === 'sync') probeBridge();
    if (activeTab === 'cmd') inputEl.focus();
  }
  drawer.querySelectorAll('[data-ltdev-tab]').forEach((b) => {
    b.addEventListener('click', () => switchTab(b.getAttribute('data-ltdev-tab')));
  });
  function appendFeedMirrorLine(entry) {
    if (!liveFeedEl || !entry) return;
    const div = document.createElement('div');
    const c = String(entry.cls || '');
    div.className = c === 'ok' ? 'ltdev-ln-ok' : (c === 'err' ? 'ltdev-ln-err' : (c === 'inf' ? 'ltdev-ln-inf' : (c === 'warn' ? 'ltdev-ln-warn' : '')));
    div.innerHTML = esc(`${entry.ts ? '[' + entry.ts + '] ' : ''}→ ${entry.txt || ''}`);
    liveFeedEl.appendChild(div);
    while (liveFeedEl.childElementCount > 250) liveFeedEl.firstElementChild.remove();
    liveFeedEl.scrollTop = liveFeedEl.scrollHeight;
  }
  function renderLiveFeedMirror() {
    if (!liveFeedEl) return;
    liveFeedEl.innerHTML = '';
    let list = Array.isArray(window.__leetedFeedRing) ? window.__leetedFeedRing : null;
    if (!list) {
      try { list = JSON.parse(localStorage.getItem('leeted_feed_ring_v010') || '[]'); } catch (_) { list = []; }
    }
    if (!list.length) {
      appendFeedMirrorLine({ ts: '', txt: 'Noch keine Live-Protokoll-Eintraege erfasst.', cls: 'inf' });
      return;
    }
    list.forEach(appendFeedMirrorLine);
  }
  window.addEventListener('leeted:feed-log', (ev) => {
    if (ev && ev.detail) appendFeedMirrorLine(ev.detail);
  });
  const qrBtn = document.getElementById('ltdevOpenQrModalBtn');
  if (qrBtn) qrBtn.addEventListener('click', () => {
    setOpen(false, false);
    if (typeof window.openTabletQrModal === 'function') window.openTabletQrModal();
  });
  const rfSyncBtn = document.getElementById('ltdevRefreshSyncBtn');
  if (rfSyncBtn) rfSyncBtn.addEventListener('click', () => probeBridge());

  let isOpen = false;
  let currentHeight = Number(localStorage.getItem('ltdev_height')) || PEEK_H;
  if (currentHeight < MIN_H || currentHeight > window.innerHeight * 0.88) currentHeight = PEEK_H;
  const cmdHistory = [];
  let histIdx = -1;
  let connected = false;

  function applyHeight(px) {
    const maxH = Math.max(240, Math.round(window.innerHeight * 0.88));
    currentHeight = Math.max(MIN_H, Math.min(maxH, Math.round(px)));
    drawer.style.height = `${currentHeight}px`;
    localStorage.setItem('ltdev_height', String(currentHeight));
  }
  applyHeight(currentHeight);

  function printLine(text, cls) {
    const div = document.createElement('div');
    if (cls) div.className = cls;
    div.innerHTML = esc(text);
    logEl.appendChild(div);
    logEl.scrollTop = logEl.scrollHeight;
  }

  async function probeBridge() {
    try {
      const res = await fetch(`${API_BASE}/api/status`, { cache: 'no-store' });
      if (!res.ok) throw new Error('offline');
      const st = await res.json();
      connected = Boolean(st.ok);
      dotEl.classList.toggle('off', !connected);
      if (st.cwd) cwdEl.textContent = `${st.cwd}>`;
      const s = st.settings || {};
      statEl.textContent = st.loopback
        ? `VERBUNDEN: LEETED.EXE (:1337) ↔ CMD.EXE · ${s.videoPreset || 'ULTIMATE'} · ${s.targetFreq || 999} Hz`
        : (st.lanControlAllowed ? `TABLET LAN (:1337) · ${s.videoPreset || 'ULTIMATE'} · ${s.targetFreq || 999} Hz` : `LAN READ-ONLY (:1337)`);
      if (syncUrlEl && st.urls) {
        syncUrlEl.textContent = `LAN-URL: ${st.urls.lan || 'http://192.168.2.69:1337'} · Version: ${st.version || ''}`;
      }
      return st;
    } catch (_) {
      connected = false;
      dotEl.classList.add('off');
      statEl.textContent = 'OFFLINE (Starte LEETED Setup v1.33.7.77.exe fuer cmd.exe Bridge :1337)';
      return null;
    }
  }

  function setOpen(next, peekReset) {
    isOpen = typeof next === 'boolean' ? next : !isOpen;
    if (isOpen && peekReset) {
      applyHeight(PEEK_H);
    }
    drawer.classList.toggle('open', isOpen);
    dockHint.classList.toggle('hidden', isOpen);
    if (isOpen) {
      probeBridge();
      setTimeout(() => inputEl.focus(), 50);
    }
  }

  // Drag-to-pull-up & resize
  let dragStartY = 0;
  let dragStartH = PEEK_H;
  let dragging = false;

  function beginDrag(clientY, fromClosed) {
    dragging = true;
    if (fromClosed && !isOpen) {
      applyHeight(MIN_H);
      setOpen(true, false);
    }
    dragStartY = clientY;
    dragStartH = currentHeight;
    drawer.classList.add('dragging');
  }

  gripEl.addEventListener('pointerdown', (e) => {
    e.preventDefault();
    gripEl.setPointerCapture(e.pointerId);
    beginDrag(e.clientY, false);
  });

  gripEl.addEventListener('pointermove', (e) => {
    if (!dragging) return;
    const delta = dragStartY - e.clientY;
    applyHeight(dragStartH + delta);
  });

  gripEl.addEventListener('pointerup', () => {
    if (!dragging) return;
    dragging = false;
    drawer.classList.remove('dragging');
    if (currentHeight <= MIN_H + 6 && dragStartH > MIN_H + 30) {
      // keep open at min height unless closed via ESC/button
    }
  });

  dockHint.addEventListener('click', () => setOpen(true, true));
  dockHint.addEventListener('pointerdown', (e) => {
    if (e.button !== 0) return;
    beginDrag(e.clientY, true);
    const onMove = (ev) => {
      if (!dragging) return;
      applyHeight(MIN_H + (dragStartY - ev.clientY));
    };
    const onUp = () => {
      dragging = false;
      drawer.classList.remove('dragging');
      window.removeEventListener('pointermove', onMove);
      window.removeEventListener('pointerup', onUp);
    };
    window.addEventListener('pointermove', onMove);
    window.addEventListener('pointerup', onUp);
  });

  drawer.querySelectorAll('[data-ltdev-snap]').forEach((b) => {
    b.addEventListener('click', () => {
      const mode = b.getAttribute('data-ltdev-snap');
      if (mode === 'peek') applyHeight(PEEK_H);
      else if (mode === 'half') applyHeight(Math.round(window.innerHeight * 0.5));
      else if (mode === 'max') applyHeight(Math.round(window.innerHeight * 0.85));
      if (!isOpen) setOpen(true, false);
      inputEl.focus();
    });
  });

  document.getElementById('ltdevBtnClose').addEventListener('click', () => setOpen(false, false));
  document.getElementById('ltdevBtnClear').addEventListener('click', () => {
    if (activeTab === 'log' && liveFeedEl) liveFeedEl.innerHTML = '';
    else logEl.innerHTML = '';
  });

  document.getElementById('ltdevOpenNativeCmd').addEventListener('click', async () => {
    try {
      const res = await fetch(`${API_BASE}/api/open-cmd`, { method: 'POST' });
      const j = await res.json();
      if (j.ok) printLine(`✓ ${j.msg}`, 'ltdev-ln-ok');
      else printLine(`× ${j.error || 'Fehler beim Oeffnen von cmd.exe'}`, 'ltdev-ln-err');
    } catch (_) {
      printLine('× Server :1337 nicht erreichbar (LEETED Setup v1.33.7.77.exe starten).', 'ltdev-ln-err');
    }
  });

  // Global ESC key handler across Landingpage, GameMode Landingpage & Taktik-Page
  window.addEventListener('keydown', (e) => {
    if (e.key !== 'Escape') return;
    const ham = document.getElementById('hamDrawer');
    if (ham && ham.classList.contains('open')) {
      ham.classList.remove('open');
      const bd = document.getElementById('hamBackdrop');
      if (bd) bd.classList.remove('open');
      e.preventDefault();
      e.stopPropagation();
      return;
    }
    const guide = document.getElementById('guideOverlay');
    if (guide && guide.classList.contains('open')) {
      guide.classList.remove('open');
      e.preventDefault();
      e.stopPropagation();
      return;
    }
    const openModal = document.querySelector('.modal-scrim.open');
    if (openModal) {
      openModal.classList.remove('open');
      e.preventDefault();
      e.stopPropagation();
      return;
    }
    e.preventDefault();
    e.stopPropagation();
    if (!isOpen) {
      // Opens bottom window split slightly (185px peek) ready to pull up!
      setOpen(true, true);
    } else {
      setOpen(false, false);
    }
  }, true);

  inputEl.addEventListener('keydown', (e) => {
    if (e.key === 'ArrowUp') {
      if (!cmdHistory.length) return;
      e.preventDefault();
      if (histIdx < cmdHistory.length - 1) histIdx++;
      inputEl.value = cmdHistory[cmdHistory.length - 1 - histIdx] || '';
    } else if (e.key === 'ArrowDown') {
      if (!cmdHistory.length) return;
      e.preventDefault();
      if (histIdx > 0) {
        histIdx--;
        inputEl.value = cmdHistory[cmdHistory.length - 1 - histIdx] || '';
      } else {
        histIdx = -1;
        inputEl.value = '';
      }
    }
  });

  async function runInternalOrCmd(raw) {
    const trimmed = raw.trim();
    if (!trimmed) return;
    cmdHistory.push(trimmed);
    histIdx = -1;
    printLine(`${cwdEl.textContent} ${trimmed}`, 'ltdev-ln-acc');

    const parts = trimmed.split(/\s+/);
    const lc = parts[0].toLowerCase();
    const arg1 = (parts[1] || '').toLowerCase();

    if (lc === 'clear' || lc === 'cls') {
      logEl.innerHTML = '';
      return;
    }
    if (lc === 'help' || lc === '@help') {
      printLine(
        [
          '◆ LΞΞ7ΞÐ™ LEETERM[DEV-CMD] — LOKALE CMD.EXE + ENGINE BEFEHLE:',
          '  <jeder cmd Befehl>       -> Direkt in lokaler Windows cmd.exe ausfuehren (z.B. dir, cd .., ipconfig, git status, where cs2)',
          '  status                   -> Aktuellen LΞΞ7ΞÐ™ R14 PRO, 999 Hz, ULTIMATE & Netcode Status anzeigen',
          '  freq 999 | freq 143      -> Frequenz-Standard live umschalten (999 Hz Standard / 143 Hz Optional)',
          '  preset ultimate|leeted|std|boost -> NVIDIA & CS2 Video-Preset live setzen',
          '  debug on | debug off     -> CS2 Konsolen Debug-Modus (opt_debug_mode_0/1) umschalten',
          '  npi | npi apply          -> NVIDIA Profile Inspector (BIG Clan / 999 FPS) oeffnen oder anwenden',
          '  gamemode on|off|cs2      -> Game Mode Isolation aktivieren/beenden oder mit CS2 (App 730) starten',
          '  test                     -> 86-Datei R14 PRO CFG Stress-Test (162 Keys + BOM + Cbuf) starten',
          '  duck <suche|url|!bang>  -> DUCK SEARCH (DuckDuckGo Websuche / !bang / URL oeffnen)',
          '  cat <suchbegriff>        -> R14 PRO Katalog durchsuchen (z.B. cat defuse, cat ultimate)',
          '  cmd                      -> Natives Windows cmd.exe Fenster oeffnen',
          '  landing | taktik | gamemode -> Direkt zwischen den 3 Seiten wechseln'
        ].join('\n'),
        'ltdev-ln-ok'
      );
      return;
    }
    if (lc === 'landing') { window.location.href = `${API_BASE || '.'}/index.html`; return; }
    if (lc === 'taktik')  { window.location.href = `${API_BASE || '.'}/taktik.html`; return; }
    if (lc === 'gamemode' && !arg1) { window.location.href = `${API_BASE || '.'}/gamemode.html`; return; }
    if (lc === 'cmd') { document.getElementById('ltdevOpenNativeCmd').click(); return; }

    if (lc === 'status') {
      const st = await probeBridge();
      if (!st) {
        printLine('× Lokaler Server :1337 offline.', 'ltdev-ln-err');
        return;
      }
      const s = st.settings || {};
      printLine(
        `✓ ${st.logo || 'LΞΞ7ΞÐ™'} ${st.version} · Preset=${s.videoPreset} · Freq=${s.targetFreq}Hz · Reflex=${s.reflexMode} · Kontrast=${s.playerContrast} · Debug=${s.debugMode} · Rate=${s.ratePreset}(${s.rateValue}) · MTU=${s.targetMtu}`,
        'ltdev-ln-ok'
      );
      printLine(`  LaunchOptions: ${s.launchOptions}`, 'ltdev-ln-dim');
      return;
    }

    if (lc === 'freq' && (arg1 === '999' || arg1 === '143')) {
      const r = await fetch(`${API_BASE}/api/settings`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ targetFreq: Number(arg1) })
      }).then((x) => x.json()).catch(() => null);
      if (r && r.ok) {
        printLine(`✓ Frequenz gesetzt auf ${arg1} Hz (${r.settings.launchOptions})`, 'ltdev-ln-ok');
        window.dispatchEvent(new CustomEvent('leeted:settings-updated', { detail: r.settings }));
        probeBridge();
      } else {
        printLine('× Frequenz-Update fehlgeschlagen (nur lokal auf 127.0.0.1 verfuegbar).', 'ltdev-ln-err');
      }
      return;
    }

    if (lc === 'preset' && ['ultimate', 'leeted', 'std', 'boost'].includes(arg1)) {
      const r = await fetch(`${API_BASE}/api/settings`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ videoPreset: arg1.toUpperCase() })
      }).then((x) => x.json()).catch(() => null);
      if (r && r.ok) {
        printLine(`✓ Video-Preset gesetzt auf ${r.settings.videoPreset} (Reflex=${r.settings.reflexMode} · Kontrast=${r.settings.playerContrast} · ${r.settings.targetFreq}Hz)`, 'ltdev-ln-ok');
        window.dispatchEvent(new CustomEvent('leeted:settings-updated', { detail: r.settings }));
        probeBridge();
      } else {
        printLine('× Preset-Update fehlgeschlagen.', 'ltdev-ln-err');
      }
      return;
    }

    if (lc === 'debug' && (arg1 === 'on' || arg1 === 'off' || arg1 === '1' || arg1 === '0')) {
      const dm = (arg1 === 'on' || arg1 === '1') ? 1 : 0;
      const r = await fetch(`${API_BASE}/api/settings`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ debugMode: dm })
      }).then((x) => x.json()).catch(() => null);
      if (r && r.ok) {
        printLine(`✓ CS2 Konsolen Debug-Modus -> ${dm === 1 ? 'EIN (opt_debug_mode_1 · Volle Laufzeit)' : 'AUS (opt_debug_mode_0 · Saubere User-Konsole)'}`, 'ltdev-ln-ok');
        window.dispatchEvent(new CustomEvent('leeted:settings-updated', { detail: r.settings }));
      } else {
        printLine('× Debug-Update fehlgeschlagen.', 'ltdev-ln-err');
      }
      return;
    }

    if (lc === 'duck') {
      const q = parts.slice(1).join(' ').trim();
      const targetUrl = !q
        ? 'https://duckduckgo.com/'
        : (/^https?:\/\//i.test(q) ? q : (/^[^\s]+\.[a-z]{2,}(\/.*)?$/i.test(q) ? `https://${q}` : `https://duckduckgo.com/?q=${encodeURIComponent(q)}`));
      printLine(`DUCK SEARCH -> ${targetUrl}`, 'ltdev-ln-ok');
      try { window.open(targetUrl, '_blank', 'noopener'); } catch (_) {}
      return;
    }

    if (lc === 'cat' || lc === 'duckdb') {
      const q = parts.slice(1).join(' ');
      try {
        const res = await fetch(`${API_BASE}/api/duckdb?q=${encodeURIComponent(q)}`, { cache: 'no-store' });
        const db = await res.json();
        printLine(`R14 KATALOG (${db.count} Treffer · ${db.elapsedMs}ms):`, 'ltdev-ln-ok');
        (db.rows || []).slice(0, 10).forEach((row) => {
          printLine(`  [${row.cat}] ${row.key} = ${row.val} · ${row.desc}`);
        });
      } catch (_) {
        printLine('× Katalog-Endpunkt nicht erreichbar.', 'ltdev-ln-err');
      }
      return;
    }

    if (lc === 'test') {
      printLine('Starte LΞΞ7ΞÐ™ R14 PRO CFG Stress-Test (86 Dateien · 162 Keys · BOM/Cbuf Check)...', 'ltdev-ln-dim');
      try {
        const res = await fetch(`${API_BASE}/api/cmd`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ cmd: '__stress_test__' })
        });
        const j = await res.json();
        if (j.stdout) printLine(j.stdout, j.ok ? 'ltdev-ln-ok' : 'ltdev-ln-err');
        if (j.stderr) printLine(j.stderr, 'ltdev-ln-err');
      } catch (_) {
        printLine('× Stress-Test konnte nicht gestartet werden (:1337 offline).', 'ltdev-ln-err');
      }
      return;
    }

    if (lc === 'npi') {
      const target = arg1 === 'apply' ? 'npi_apply' : 'npi_open';
      try {
        const res = await fetch(`${API_BASE}/api/launch`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ target })
        });
        const j = await res.json();
        printLine(j && j.ok ? `✓ ${target}: BIG Clan / 999 FPS Profil ausgefuehrt.` : '× NPI-Aufruf fehlgeschlagen.', j && j.ok ? 'ltdev-ln-ok' : 'ltdev-ln-err');
      } catch (_) {
        printLine('× Server :1337 nicht erreichbar.', 'ltdev-ln-err');
      }
      return;
    }

    if (lc === 'gamemode' && arg1) {
      const active = arg1 !== 'off';
      const withCs2 = arg1 === 'cs2';
      try {
        const res = await fetch(`${API_BASE}/api/gamemode`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ active, withCs2 })
        });
        const j = await res.json();
        printLine(j && j.ok ? `✓ GAME MODE -> ${withCs2 ? 'ON + CS2 (App 730)' : (active ? 'ON' : 'OFF')}` : '× GameMode fehlgeschlagen.', j && j.ok ? 'ltdev-ln-ok' : 'ltdev-ln-err');
      } catch (_) {
        printLine('× Server :1337 nicht erreichbar.', 'ltdev-ln-err');
      }
      return;
    }

    // Forward directly to local cmd.exe via LEETED :1337 bridge!
    try {
      const res = await fetch(`${API_BASE}/api/cmd`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ cmd: trimmed })
      });
      const j = await res.json();
      if (res.status === 403) {
        printLine(`× ${j.error}`, 'ltdev-ln-err');
        return;
      }
      if (j.cwd) cwdEl.textContent = `${j.cwd}>`;
      if (j.stdout) printLine(j.stdout);
      if (j.stderr) printLine(j.stderr, 'ltdev-ln-err');
      printLine(`[exit=${j.exitCode} · ${j.elapsedMs}ms]`, j.exitCode === 0 ? 'ltdev-ln-dim' : 'ltdev-ln-err');
    } catch (_) {
      printLine('× Lokale cmd.exe Bridge (:1337) nicht erreichbar. Starte LEETED_wxr.on1.exe.', 'ltdev-ln-err');
    }
  }

  document.getElementById('ltdevForm').addEventListener('submit', (e) => {
    e.preventDefault();
    const val = inputEl.value;
    inputEl.value = '';
    runInternalOrCmd(val);
  });

  function setDrawerLang(lang) {
    const isEn = lang === 'en';
    const hintSpan = dockHint.querySelector('span');
    if (hintSpan) {
      hintSpan.textContent = isEn
        ? '◆ LΞΞ7ΞÐ™ · [ESC] CMD.EXE · LIVE LOG · TABLET SYNC · DRAG TO OPEN'
        : '◆ LΞΞ7ΞÐ™ · [ESC] CMD.EXE · LIVE-LOG · TABLET-SYNC · ZIEHEN ZUM OEFFNEN';
    }
    const tabCmd = drawer.querySelector('[data-ltdev-tab="cmd"]');
    const tabLog = drawer.querySelector('[data-ltdev-tab="log"]');
    const tabSync = drawer.querySelector('[data-ltdev-tab="sync"]');
    if (tabCmd) tabCmd.textContent = isEn ? '[1] CMD.EXE' : '[1] CMD.EXE';
    if (tabLog) tabLog.textContent = isEn ? '[2] LIVE LOG' : '[2] LIVE-LOG';
    if (tabSync) tabSync.textContent = isEn ? '[3] TABLET / QR' : '[3] TABLET / QR';
    const btnCmd = document.getElementById('ltdevOpenNativeCmd');
    if (btnCmd) btnCmd.textContent = isEn ? 'CMD.EXE Window →' : 'CMD.EXE Fenster →';
    if (inputEl) {
      inputEl.placeholder = isEn
        ? 'Local cmd.exe command (dir, cd, ipconfig, git status) or: help | status | npi | gamemode cs2 | freq 999 | test'
        : 'Lokaler cmd.exe Befehl (dir, cd, ipconfig, git status) oder: help | status | npi | gamemode cs2 | freq 999 | test';
    }
  }

  window.addEventListener('leeted:lang-changed', (ev) => {
    if (ev && ev.detail && ev.detail.lang) setDrawerLang(ev.detail.lang);
  });

  printLine('◆ LΞΞ7ΞÐ™ · LEETERM[DEV-CMD] bereit · Verbunden mit LEETED_wxr.on1.exe & lokaler Windows cmd.exe.', 'ltdev-ln-ok');
  printLine('  [ESC] blendet den unteren Fensterspalt ein/aus · Oberer Balken = Hochziehen · Tippe "help" oder z.B. "dir".', 'ltdev-ln-dim');
  setDrawerLang(localStorage.getItem('dkz-leeted-lang') || 'de');
  probeBridge();

  window.DkZLeetermDrawer = {
    open: (peek = false) => setOpen(true, peek),
    close: () => setOpen(false, false),
    toggle: () => setOpen(!isOpen, !isOpen),
    switchTab,
    setHeight: applyHeight,
    setLang: setDrawerLang,
    exec: runInternalOrCmd
  };
})();
