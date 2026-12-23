/* ==========================================================================
   DkZ_LEETED v1.33.7.008[beta] — CS2 Functions & Subfunctions Toggle Popup
   Shared by index.html (Normal Suite) & gamemode.html (GameMode Overlay)
   100% Offline Vanilla ES6+ · Zero CDN · XSS-Safe esc() · No debug logs
   ========================================================================== */
(() => {
  'use strict';

  const API_BASE = window.location.protocol === 'file:' ? 'http://127.0.0.1:1337' : '';
  const LS_KEY = 'leeted_cfg_options_v008';

  function esc(v) {
    return String(v == null ? '' : v)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
  }

  const SCHEMA = [
    {
      id: 'grp_attax',
      title: '01 · +attax Schuss-Kettenbind',
      desc: 'Flache Source-2 Kette (Depth <= 5): +attack als Token #1 -> crosshair 0 -> ATTAX Setup -> crosshair 1 als letzter Befehl.',
      parent: {
        key: 'opt_attax_chain',
        label: '+attax Kette',
        choices: [
          { v: 1, t: 'NEU (KETTE)' },
          { v: 0, t: 'ALT (DIREKT)' }
        ],
        defNew: 1,
        defOld: 0
      },
      subs: [
        { key: 'opt_attax', label: 'ATTAX Start-Aktiv', desc: 'Aktiviert ATTAX beim CS2-Start', choices: [{ v: 1, t: 'NEU (AN)' }, { v: 0, t: 'AUS' }], defNew: 1, defOld: 1 },
        { key: 'opt_recoil', label: 'Recoil-Follow (ATTAX)', desc: 'Folgt Spray-Pattern waehrend Schuss', choices: [{ v: 1, t: 'NEU (AN)' }, { v: 0, t: 'AUS' }], defNew: 1, defOld: 1 },
        { key: 'opt_sub_attax_sens_0205', label: 'Sticky Schuss-Sens 0.205', desc: 'NEU: 0.205 beim Schuss vs. ALT: 0.25', choices: [{ v: 1, t: 'NEU (0.205)' }, { v: 0, t: 'ALT (0.25)' }], defNew: 1, defOld: 0 }
      ]
    },
    {
      id: 'grp_postshot',
      title: '02 · Post-Shot Crosshair (CSH8ze...)',
      desc: 'Nach MOUSE1-Release bleibt das rote Post-Shot-Crosshair (CSH8ze...) aktiv bis SPACE, Q oder W gedrueckt wird.',
      parent: {
        key: 'opt_postshot_cross',
        label: 'Post-Shot Crosshair',
        choices: [
          { v: 1, t: 'NEU (BIS SPACE/Q/W)' },
          { v: 0, t: 'ALT (SOFORT IDLE)' }
        ],
        defNew: 1,
        defOld: 0
      },
      subs: [
        { key: 'opt_sub_postshot_restore', label: 'Restore auf SPACE / Q / W', desc: 'Stellt gewaehltes Crosshair + Farbe beim naechsten Movement/Switch wieder her', choices: [{ v: 1, t: 'NEU (AKTIV)' }, { v: 0, t: 'AUS' }], defNew: 1, defOld: 0 }
      ]
    },
    {
      id: 'grp_space',
      title: '03 · SPACE Movement & Sens 0.405',
      desc: 'Erhoehte Dreh-Sensibilitaet 0.405 exklusiv solange SPACE gehalten wird + optionales Movement-Crosshair (CSOBVA...).',
      parent: {
        key: 'opt_space_sens_0405',
        label: 'SPACE Sens 0.405',
        choices: [
          { v: 1, t: 'NEU (0.405)' },
          { v: 0, t: 'ALT (0.41)' }
        ],
        defNew: 1,
        defOld: 0
      },
      subs: [
        { key: 'opt_sub_space_cross', label: 'SPACE Crosshair (CSOBVA...)', desc: 'Wechselt waehrend SPACE auf das Movement-Crosshair', choices: [{ v: 1, t: 'NEU (AN)' }, { v: 0, t: 'AUS' }], defNew: 1, defOld: 0 },
        { key: 'opt_space_firstjump', label: 'SPACE 1. Jump / Wheel-Only', desc: '1 = erster Jump auf SPACE, 0 = reines Mausrad-Jump', choices: [{ v: 1, t: '1. JUMP' }, { v: 0, t: 'WHEEL-ONLY' }], defNew: 0, defOld: 0 }
      ]
    },
    {
      id: 'grp_knife',
      title: '04 · Messer-Modus (Alias ATTAX + 0.21)',
      desc: 'Kombiniertes Messer-Alias: setzt praezise Sens 0.21 und ATTAX-Crosshair beim Ziehen des Messers (slot3).',
      parent: {
        key: 'opt_knife_attax_021',
        label: 'Messer Kombi-Alias',
        choices: [
          { v: 1, t: 'NEU (AKTIV)' },
          { v: 0, t: 'AUS' }
        ],
        defNew: 1,
        defOld: 0
      },
      subs: [
        { key: 'opt_sub_knife_sens', label: 'Messer-Sens 0.21', desc: 'Setzt sensitivity 0.21 im Messer-Slot', choices: [{ v: 1, t: 'NEU (0.21)' }, { v: 0, t: 'AUS' }], defNew: 1, defOld: 0 },
        { key: 'opt_sub_knife_cross', label: 'ATTAX Crosshair beim Messer', desc: 'Aktiviert ATTAX-Crosshair bei Messer-Equip', choices: [{ v: 1, t: 'NEU (AN)' }, { v: 0, t: 'AUS' }], defNew: 1, defOld: 0 }
      ]
    },
    {
      id: 'grp_e_util',
      title: '05 · Taste E Utility-Kette',
      desc: 'NEU: E halten = Flash > Smoke · E loslassen = Decoy > Hauptwaffe > Pistole. ALT: C4 > Decoy > Flash > Knife -> Smoke.',
      parent: {
        key: 'opt_e_flash_decoy',
        label: 'E Utility-Kette',
        choices: [
          { v: 1, t: 'NEU (FLASH/DECOY)' },
          { v: 0, t: 'ALT (C4/SMOKE)' }
        ],
        defNew: 1,
        defOld: 0
      },
      subs: [
        { key: 'opt_sub_e_hold_flash', label: 'E Hold: Flash > Smoke', desc: 'Zieht beim Halten bevorzugt Flashbang, sonst Smoke', choices: [{ v: 1, t: 'NEU (AN)' }, { v: 0, t: 'AUS' }], defNew: 1, defOld: 0 },
        { key: 'opt_sub_e_rel_decoy', label: 'E Release: Decoy > Waffe', desc: 'Zieht beim Loslassen Decoy > Hauptwaffe > Pistole', choices: [{ v: 1, t: 'NEU (AN)' }, { v: 0, t: 'AUS' }], defNew: 1, defOld: 0 }
      ]
    },
    {
      id: 'grp_net_rag',
      title: '06 · Start-Netcode & Kill-Ragdolls',
      desc: 'CS2 Start-Standard: Extra Tick = 1 (Jitter-Schutz + Windows ThrottlingIdx=10 / AckFreq=1) & Kill-Ragdolls = 1 (EIN).',
      parent: {
        key: 'opt_extra_tick',
        label: 'CS2 Extra Tick',
        choices: [
          { v: 0, t: '0 (DIREKT)' },
          { v: 1, t: '1 (NEU-STD)' },
          { v: 2, t: '2 (LOSS)' }
        ],
        defNew: 1,
        defOld: 0
      },
      subs: [
        { key: 'opt_ragdolls_kills', label: 'Kill-Ragdolls (cl_predict_kill_ragdolls)', desc: 'NEU-STD: 1 = EIN (sofortige Treffer-Rueckmeldung)', choices: [{ v: 1, t: '1 (EIN · STD)' }, { v: 0, t: '0 (AUS)' }], defNew: 1, defOld: 0 },
        { key: 'opt_sub_win_net_sync', label: 'Windows Netcode Parallel-Sync', desc: 'Passt NetworkThrottlingIndex & TcpAckFrequency synchron zum Tick an', choices: [{ v: 1, t: 'NEU (SYNC)' }, { v: 0, t: 'AUS' }], defNew: 1, defOld: 0 }
      ]
    },
    {
      id: 'grp_comfort',
      title: '07 · Schleich-DFA, Taktik & Komfort',
      desc: 'Feinabstimmung fuer ALT+SHIFT Halten, G Graffiti, ALT+K/QE Waffenhand und CS2 Konsolen-Debug.',
      parent: {
        key: 'opt_alt_sneak_hold',
        label: 'ALT+SHIFT Schleichen',
        choices: [
          { v: 1, t: 'NEU (AN)' },
          { v: 0, t: 'ALT (AUS)' }
        ],
        defNew: 1,
        defOld: 0
      },
      subs: [
        { key: 'opt_g_graffiti', label: 'G Graffiti / SPACE+G Fast', desc: 'G oeffnet Menue, SPACE+G sprueht sofort', choices: [{ v: 1, t: 'NEU (AN)' }, { v: 0, t: 'AUS' }], defNew: 1, defOld: 0 },
        { key: 'opt_alt_qe_hand', label: 'ALT+QE / ALT+K Hand-Switch', desc: 'Wechselt Waffenhand Rechts <-> Links inkl. Slot-Spiegelung', choices: [{ v: 1, t: 'NEU (AN)' }, { v: 0, t: 'AUS' }], defNew: 1, defOld: 0 },
        { key: 'opt_debug_mode', label: 'CS2 Konsole Debug-Modus', desc: '0 = sauberer Normalmodus, 1 = Diagnose-Logs', choices: [{ v: 0, t: '0 (SAUBER)' }, { v: 1, t: '1 (DEBUG)' }], defNew: 0, defOld: 0 }
      ]
    }
  ];

  function buildDefaults(mode) {
    const out = {};
    SCHEMA.forEach((grp) => {
      out[grp.parent.key] = mode === 'old' ? grp.parent.defOld : grp.parent.defNew;
      grp.subs.forEach((s) => {
        out[s.key] = mode === 'old' ? s.defOld : s.defNew;
      });
    });
    return out;
  }

  let state = buildDefaults('new');
  let modalEl = null;
  let statusEl = null;

  function loadLocalState() {
    try {
      const saved = JSON.parse(localStorage.getItem(LS_KEY) || 'null');
      if (saved && typeof saved === 'object') {
        state = Object.assign(buildDefaults('new'), saved);
      }
    } catch (_) {}
  }

  function saveLocalState() {
    try { localStorage.setItem(LS_KEY, JSON.stringify(state)); } catch (_) {}
  }

  function injectStyles() {
    if (document.getElementById('dkzFeatureTogglesStyle')) return;
    const st = document.createElement('style');
    st.id = 'dkzFeatureTogglesStyle';
    st.textContent = [
      '#csFeatureModal .ft-hdr{display:flex;flex-wrap:wrap;align-items:center;justify-content:space-between;gap:8px;border-bottom:1px solid var(--border-1);padding-bottom:10px}',
      '#csFeatureModal .ft-presets{display:flex;flex-wrap:wrap;align-items:center;gap:6px}',
      '#csFeatureModal .ft-list{display:flex;flex-direction:column;gap:8px;max-height:58vh;overflow-y:auto;padding-right:4px}',
      '#csFeatureModal .ft-card{background:var(--surface-2);box-shadow:inset 0 0 0 1px var(--border-1);clip-path:var(--cut-s,polygon(6px 0,100% 0,100% calc(100% - 6px),calc(100% - 6px) 100%,0 100%,0 6px))}',
      '#csFeatureModal .ft-card-head{display:flex;flex-wrap:wrap;align-items:center;justify-content:space-between;gap:8px;padding:8px 11px;cursor:pointer;list-style:none}',
      '#csFeatureModal .ft-card-head::-webkit-details-marker{display:none}',
      '#csFeatureModal .ft-card-title{display:flex;flex-direction:column;gap:2px;min-width:200px;flex:1}',
      '#csFeatureModal .ft-card-title b{font-family:var(--font-display,Archivo,sans-serif);font-stretch:112%;font-size:12px;text-transform:uppercase;color:var(--fg-1);letter-spacing:.04em}',
      '#csFeatureModal .ft-card-title small{font-family:var(--font-mono,monospace);font-size:10px;color:var(--fg-3);line-height:1.35}',
      '#csFeatureModal .ft-subs{display:flex;flex-direction:column;gap:5px;padding:8px 11px 10px;border-top:1px solid var(--border-1);background:var(--surface-1)}',
      '#csFeatureModal .ft-sub-row{display:flex;flex-wrap:wrap;align-items:center;justify-content:space-between;gap:8px;padding:5px 8px;background:var(--surface-2);box-shadow:inset 0 0 0 1px var(--border-1)}',
      '#csFeatureModal .ft-sub-meta{display:flex;flex-direction:column;gap:1px;min-width:180px;flex:1}',
      '#csFeatureModal .ft-sub-meta span{font-family:var(--font-mono,monospace);font-size:10.5px;font-weight:700;color:var(--fg-1)}',
      '#csFeatureModal .ft-sub-meta small{font-family:var(--font-mono,monospace);font-size:9.5px;color:var(--fg-3)}',
      '#csFeatureModal .ft-seg{display:inline-flex;flex-wrap:wrap;background:var(--surface-1);box-shadow:inset 0 0 0 1px var(--border-2);padding:2px;gap:2px}',
      '#csFeatureModal .ft-seg button{border:0;background:transparent;color:var(--fg-3);font-family:var(--font-mono,monospace);font-size:9.5px;font-weight:700;padding:4px 8px;cursor:pointer;text-transform:uppercase;letter-spacing:.05em;white-space:nowrap}',
      '#csFeatureModal .ft-seg button:hover{color:var(--fg-1);background:var(--surface-3)}',
      '#csFeatureModal .ft-seg button.on{background:var(--accent);color:var(--on-accent,#ffffff)}',
      '#csFeatureModal .ft-status{font-family:var(--font-mono,monospace);font-size:10.5px;padding:7px 10px;background:var(--surface-2);box-shadow:inset 3px 0 0 var(--ok),inset 0 0 0 1px var(--border-1);color:var(--fg-2)}'
    ].join('');
    document.head.appendChild(st);
  }

  function renderChoiceSeg(key, choices) {
    const curVal = Number(state[key]);
    return '<div class="ft-seg" data-ft-key="' + esc(key) + '">' +
      choices.map((c) => {
        const on = curVal === Number(c.v) ? ' class="on"' : '';
        return '<button type="button"' + on + ' data-ft-val="' + esc(c.v) + '">' + esc(c.t) + '</button>';
      }).join('') +
      '</div>';
  }

  function renderBody() {
    if (!modalEl) return;
    const listEl = modalEl.querySelector('#ftCardsList');
    if (!listEl) return;
    listEl.innerHTML = SCHEMA.map((grp, idx) => {
      const openAttr = idx < 3 ? ' open' : '';
      const subsHtml = grp.subs.map((s) => (
        '<div class="ft-sub-row">' +
          '<div class="ft-sub-meta">' +
            '<span>▸ ' + esc(s.label) + ' <code style="color:var(--fg-3);font-weight:400">(' + esc(s.key) + ')</code></span>' +
            '<small>' + esc(s.desc) + '</small>' +
          '</div>' +
          renderChoiceSeg(s.key, s.choices) +
        '</div>'
      )).join('');

      return '<details class="ft-card"' + openAttr + ' data-grp="' + esc(grp.id) + '">' +
        '<summary class="ft-card-head">' +
          '<div class="ft-card-title">' +
            '<b>◆ ' + esc(grp.title) + '</b>' +
            '<small>' + esc(grp.desc) + '</small>' +
          '</div>' +
          '<div class="ft-parent-ctrl" onclick="event.preventDefault();event.stopPropagation();">' +
            renderChoiceSeg(grp.parent.key, grp.parent.choices) +
          '</div>' +
        '</summary>' +
        '<div class="ft-subs">' + subsHtml + '</div>' +
      '</details>';
    }).join('');

    listEl.querySelectorAll('.ft-seg button').forEach((btn) => {
      btn.addEventListener('click', (ev) => {
        ev.preventDefault();
        ev.stopPropagation();
        const seg = btn.closest('.ft-seg');
        const key = seg ? seg.getAttribute('data-ft-key') : '';
        const val = Number(btn.getAttribute('data-ft-val'));
        if (!key) return;
        state[key] = val;
        seg.querySelectorAll('button').forEach((b) => b.classList.toggle('on', Number(b.getAttribute('data-ft-val')) === val));
        if (statusEl) statusEl.textContent = 'Geaendert: ' + key + ' = ' + val + ' (noch nicht in user_options.cfg geschrieben).';
      });
    });
  }

  function ensureModal() {
    if (modalEl) return modalEl;
    injectStyles();
    const wrap = document.createElement('div');
    wrap.id = 'csFeatureModal';
    wrap.className = 'modal';
    wrap.setAttribute('role', 'dialog');
    wrap.setAttribute('aria-modal', 'true');
    wrap.innerHTML =
      '<div class="modal-box">' +
        '<div class="ft-hdr">' +
          '<div>' +
            '<div style="font-family:var(--font-mono,monospace);font-size:10px;font-weight:700;letter-spacing:.12em;color:var(--accent-ink);text-transform:uppercase">// CS2 R14 PRO · USER_OPTIONS.CFG FUNKTIONS- &amp; SUBFUNKTIONS-MATRIX</div>' +
            '<h3 style="margin:3px 0 0;font-family:var(--font-display,Archivo,sans-serif);font-stretch:125%;font-size:17px;font-weight:900;text-transform:uppercase;letter-spacing:.03em">CS2 FUNKTIONEN (ALT / NEU) · v1.33.7.008[beta]</h3>' +
          '</div>' +
          '<button type="button" class="btn btn-xs btn-ghost" id="btnFtCloseTop">SCHLIESSEN ×</button>' +
        '</div>' +
        '<div class="ft-presets">' +
          '<button type="button" class="btn btn-sm btn-primary" id="btnFtPresetNew">✓ ALLE NEU (v1.33.7.008 START-STD)</button>' +
          '<button type="button" class="btn btn-sm btn-outline" id="btnFtPresetOld">⚙ ALLE ALT (v1.33.7.007 GOLD)</button>' +
          '<button type="button" class="btn btn-sm btn-ghost" id="btnFtExpandAll">ALLE AUFKLAPPEN</button>' +
          '<span class="badge badge-success" id="ftApiBadge">USER_OPTIONS.CFG</span>' +
        '</div>' +
        '<div class="ft-list" id="ftCardsList"></div>' +
        '<div class="ft-status" id="ftStatusLine">Bereit · Alle 7 Funktionsgruppen inkl. Subfunktionen geladen (Default: v1.33.7.008 NEU-Standard).</div>' +
        '<div class="modal-action">' +
          '<button type="button" class="btn btn-sm btn-ghost" id="btnFtCancel">ABBRECHEN</button>' +
          '<button type="button" class="btn btn-sm btn-primary" id="btnFtSave">✓ SPEICHERN &amp; IN USER_OPTIONS.CFG SCHREIBEN</button>' +
        '</div>' +
      '</div>';

    wrap.addEventListener('click', (ev) => {
      if (ev.target === wrap) close();
    });
    document.body.appendChild(wrap);
    modalEl = wrap;
    statusEl = wrap.querySelector('#ftStatusLine');

    wrap.querySelector('#btnFtCloseTop').addEventListener('click', close);
    wrap.querySelector('#btnFtCancel').addEventListener('click', close);
    wrap.querySelector('#btnFtPresetNew').addEventListener('click', () => applyPreset('new'));
    wrap.querySelector('#btnFtPresetOld').addEventListener('click', () => applyPreset('old'));
    wrap.querySelector('#btnFtExpandAll').addEventListener('click', () => {
      const cards = [...wrap.querySelectorAll('.ft-card')];
      const allOpen = cards.every((c) => c.open);
      cards.forEach((c) => { c.open = !allOpen; });
    });
    wrap.querySelector('#btnFtSave').addEventListener('click', save);

    window.addEventListener('keydown', (ev) => {
      if (ev.key === 'Escape' && modalEl && modalEl.classList.contains('open')) {
        ev.stopPropagation();
        close();
      }
    });

    return modalEl;
  }

  function applyPreset(mode) {
    state = buildDefaults(mode === 'old' ? 'old' : 'new');
    renderBody();
    if (statusEl) {
      statusEl.textContent = mode === 'old'
        ? 'Preset geladen: ALLE ALT (v1.33.7.007 GOLD) — zum Uebernehmen unten speichern.'
        : 'Preset geladen: ALLE NEU (v1.33.7.008 START-STD) — zum Uebernehmen unten speichern.';
    }
  }

  async function reload() {
    loadLocalState();
    try {
      const r = await fetch(API_BASE + '/api/cfg-options', { cache: 'no-store' });
      if (r.ok) {
        const j = await r.json();
        const incoming = (j && (j.options || j.values || j.data)) || null;
        if (incoming && typeof incoming === 'object') {
          Object.keys(incoming).forEach((k) => {
            if (typeof incoming[k] === 'number' || typeof incoming[k] === 'boolean' || /^\d+$/.test(String(incoming[k]))) {
              state[k] = Number(incoming[k]);
            }
          });
          saveLocalState();
          const badge = modalEl && modalEl.querySelector('#ftApiBadge');
          if (badge) badge.textContent = 'LIVE API :1337';
        }
      }
    } catch (_) {
      const badge = modalEl && modalEl.querySelector('#ftApiBadge');
      if (badge) badge.textContent = 'OFFLINE / LOCAL';
    }
    renderBody();
  }

  async function save() {
    saveLocalState();
    let apiOk = false;
    try {
      const r = await fetch(API_BASE + '/api/cfg-options', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ options: state })
      });
      if (r.ok) {
        const j = await r.json();
        apiOk = Boolean(j && j.ok !== false);
      }
    } catch (_) {}

    // Parallel Tick/Ragdoll sync to Electron Engine & /api/settings
    const extraTick = Number(state.opt_extra_tick);
    const killRagdolls = Number(state.opt_ragdolls_kills);
    if (window.leeted && typeof window.leeted.run === 'function') {
      try {
        window.leeted.run('tick_ragdoll_set', '', undefined, { extraTick, killRagdolls });
      } catch (_) {}
    }
    try {
      fetch(API_BASE + '/api/settings', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ extraTick, killRagdolls, debugMode: Number(state.opt_debug_mode) })
      }).catch(() => {});
    } catch (_) {}

    const msg = 'Gespeichert — im Spiel [EINFG] für Live-Refresh drücken' + (apiOk ? ' (user_options.cfg aktualisiert).' : ' (lokal gesichert).');
    if (statusEl) statusEl.textContent = msg;
    window.dispatchEvent(new CustomEvent('leeted:cfg-options-updated', { detail: { options: Object.assign({}, state), message: msg } }));
    if (window.DkZLeeted && typeof window.DkZLeeted.toast === 'function') {
      const host = document.getElementById('toastHost');
      if (host) {
        const t = window.DkZLeeted.toast(host, 'CS2 USER_OPTIONS.CFG', msg, 'ok');
        setTimeout(() => { if (t && t.parentNode) t.remove(); }, 3800);
      }
    }
  }

  function open() {
    ensureModal();
    loadLocalState();
    renderBody();
    modalEl.classList.add('open', 'modal-open');
    reload();
  }

  function close() {
    if (!modalEl) return;
    modalEl.classList.remove('open', 'modal-open');
  }

  loadLocalState();

  window.DkZFeatureToggles = {
    version: '1.33.7.008',
    schema: SCHEMA,
    open,
    close,
    reload,
    save,
    applyPreset,
    getState: () => Object.assign({}, state),
    setValues: (patch) => {
      if (patch && typeof patch === 'object') {
        Object.assign(state, patch);
        saveLocalState();
        if (modalEl && modalEl.classList.contains('open')) renderBody();
      }
    }
  };
})();
