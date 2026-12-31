/* ==========================================================================
   DkZ_LEETED v1.33.7.014[beta] — CS2 Functions & Subfunctions Toggle Popup
   Shared by index.html (Normal Suite) & gamemode.html (GameMode Overlay)
   100% Offline Vanilla ES6+ · Zero CDN · XSS-Safe esc() · Full DE / EN i18n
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

  let curLang = (localStorage.getItem('dkz-leeted-lang') || 'de') === 'en' ? 'en' : 'de';

  const FT_UI = {
    de: {
      eyebrow: '// CS2 R14 PRO · USER_OPTIONS.CFG FUNKTIONS- & SUBFUNKTIONS-MATRIX',
      title: 'CS2 FUNKTIONEN (ALT / NEU) · v1.33.7.014[beta]',
      close: 'SCHLIESSEN ×',
      presetNew: '✓ ALLE NEU (START-STD)',
      presetOld: '⚙ ALLE ALT (GOLD)',
      expandAll: 'ALLE AUFKLAPPEN',
      collapseAll: 'ALLE ZUKLAPPEN',
      ready: 'Bereit · Alle 7 Funktionsgruppen inkl. Subfunktionen geladen.',
      cancel: 'ABBRECHEN',
      save: '✓ SPEICHERN & IN USER_OPTIONS.CFG SCHREIBEN',
      changed: (k, v) => `Geändert: ${k} = ${v} (noch nicht in user_options.cfg geschrieben).`,
      presetMsgNew: 'Preset geladen: ALLE NEU (START-STD) — zum Übernehmen unten speichern.',
      presetMsgOld: 'Preset geladen: ALLE ALT (GOLD) — zum Übernehmen unten speichern.',
      savedApi: 'Gespeichert — im Spiel [EINFG] für Live-Refresh drücken (user_options.cfg aktualisiert).',
      savedLocal: 'Gespeichert — im Spiel [EINFG] für Live-Refresh drücken (lokal gesichert).'
    },
    en: {
      eyebrow: '// CS2 R14 PRO · USER_OPTIONS.CFG FEATURE & SUBFUNCTION MATRIX',
      title: 'CS2 FEATURES (OLD / NEW) · v1.33.7.014[beta]',
      close: 'CLOSE ×',
      presetNew: '✓ ALL NEW (DEFAULT)',
      presetOld: '⚙ ALL OLD (GOLD)',
      expandAll: 'EXPAND ALL',
      collapseAll: 'COLLAPSE ALL',
      ready: 'Ready · All 7 feature groups incl. subfunctions loaded.',
      cancel: 'CANCEL',
      save: '✓ SAVE & WRITE TO USER_OPTIONS.CFG',
      changed: (k, v) => `Changed: ${k} = ${v} (not yet written to user_options.cfg).`,
      presetMsgNew: 'Preset loaded: ALL NEW (DEFAULT) — click Save below to apply.',
      presetMsgOld: 'Preset loaded: ALL OLD (GOLD) — click Save below to apply.',
      savedApi: 'Saved — press [INS] in-game for live refresh (user_options.cfg updated).',
      savedLocal: 'Saved — press [INS] in-game for live refresh (saved locally).'
    }
  };

  const SCHEMA = [
    {
      id: 'grp_attax',
      title: '01 · +attax Schuss-Kettenbind',
      titleEn: '01 · +attax Fire Chain Bind',
      desc: 'Flache Source-2 Kette (Depth <= 5): +attack als Token #1 -> crosshair 0 -> ATTAX Setup -> crosshair 1 als letzter Befehl.',
      descEn: 'Flat Source-2 chain (Depth <= 5): +attack as token #1 -> crosshair 0 -> ATTAX setup -> crosshair 1 last.',
      parent: {
        key: 'opt_attax_chain',
        label: '+attax Kette',
        labelEn: '+attax Chain',
        choices: [
          { v: 1, t: 'NEU (KETTE)', tEn: 'NEW (CHAIN)' },
          { v: 0, t: 'ALT (DIREKT)', tEn: 'OLD (DIRECT)' }
        ],
        defNew: 1,
        defOld: 0
      },
      subs: [
        { key: 'opt_attax', label: 'ATTAX Start-Aktiv', labelEn: 'ATTAX On Startup', desc: 'Aktiviert ATTAX beim CS2-Start', descEn: 'Enables ATTAX when CS2 launches', choices: [{ v: 1, t: 'NEU (AN)', tEn: 'NEW (ON)' }, { v: 0, t: 'AUS', tEn: 'OFF' }], defNew: 1, defOld: 1 },
        { key: 'opt_recoil', label: 'Recoil-Follow (ATTAX)', labelEn: 'Recoil Follow (ATTAX)', desc: 'Folgt Spray-Pattern waehrend Schuss', descEn: 'Follows spray pattern while firing', choices: [{ v: 1, t: 'NEU (AN)', tEn: 'NEW (ON)' }, { v: 0, t: 'AUS', tEn: 'OFF' }], defNew: 1, defOld: 1 },
        { key: 'opt_sub_attax_sens_0205', label: 'Sticky Schuss-Sens 0.205', labelEn: 'Sticky Fire Sens 0.205', desc: 'NEU: 0.205 beim Schuss vs. ALT: 0.25', descEn: 'NEW: 0.205 on fire vs. OLD: 0.25', choices: [{ v: 1, t: 'NEU (0.205)', tEn: 'NEW (0.205)' }, { v: 0, t: 'ALT (0.25)', tEn: 'OLD (0.25)' }], defNew: 1, defOld: 0 }
      ]
    },
    {
      id: 'grp_postshot',
      title: '02 · Post-Shot Crosshair (CSH8ze...)',
      titleEn: '02 · Post-Shot Crosshair (CSH8ze...)',
      desc: 'Nach MOUSE1-Release bleibt das Post-Shot-Crosshair aktiv bis SPACE, Q oder W gedrueckt wird.',
      descEn: 'After MOUSE1 release, the post-shot crosshair stays active until SPACE, Q or W is pressed.',
      parent: {
        key: 'opt_postshot_cross',
        label: 'Post-Shot Crosshair',
        labelEn: 'Post-Shot Crosshair',
        choices: [
          { v: 1, t: 'NEU (BIS SPACE/Q/W)', tEn: 'NEW (UNTIL SPACE/Q/W)' },
          { v: 0, t: 'ALT (SOFORT IDLE)', tEn: 'OLD (INSTANT IDLE)' }
        ],
        defNew: 1,
        defOld: 0
      },
      subs: [
        { key: 'opt_sub_postshot_restore', label: 'Restore auf SPACE / Q / W', labelEn: 'Restore on SPACE / Q / W', desc: 'Stellt gewaehltes Crosshair + Farbe beim naechsten Movement/Switch wieder her', descEn: 'Restores selected crosshair and color on next move/switch', choices: [{ v: 1, t: 'NEU (AKTIV)', tEn: 'NEW (ON)' }, { v: 0, t: 'AUS', tEn: 'OFF' }], defNew: 1, defOld: 0 }
      ]
    },
    {
      id: 'grp_space',
      title: '03 · SPACE Movement & Sens 0.405',
      titleEn: '03 · SPACE Movement & Sens 0.405',
      desc: 'Erhoehte Dreh-Sensibilitaet 0.405 exklusiv solange SPACE gehalten wird + optionales Movement-Crosshair (CSOBVA...).',
      descEn: 'Raises turn sensitivity to 0.405 exclusively while holding SPACE + optional movement crosshair.',
      parent: {
        key: 'opt_space_sens_0405',
        label: 'SPACE Sens 0.405',
        labelEn: 'SPACE Sens 0.405',
        choices: [
          { v: 1, t: 'NEU (0.405)', tEn: 'NEW (0.405)' },
          { v: 0, t: 'ALT (0.41)', tEn: 'OLD (0.41)' }
        ],
        defNew: 1,
        defOld: 0
      },
      subs: [
        { key: 'opt_sub_space_cross', label: 'SPACE Crosshair (CSOBVA...)', labelEn: 'SPACE Crosshair (CSOBVA...)', desc: 'Wechselt waehrend SPACE auf das Movement-Crosshair', descEn: 'Switches to the movement crosshair while holding SPACE', choices: [{ v: 1, t: 'NEU (AN)', tEn: 'NEW (ON)' }, { v: 0, t: 'AUS', tEn: 'OFF' }], defNew: 1, defOld: 0 },
        { key: 'opt_space_firstjump', label: 'SPACE 1. Jump / Wheel-Only', labelEn: 'SPACE 1st Jump / Wheel-Only', desc: '1 = erster Jump auf SPACE, 0 = reines Mausrad-Jump', descEn: '1 = first jump on SPACE, 0 = mousewheel jump only', choices: [{ v: 1, t: '1. JUMP', tEn: '1ST JUMP' }, { v: 0, t: 'WHEEL-ONLY', tEn: 'WHEEL-ONLY' }], defNew: 0, defOld: 0 }
      ]
    },
    {
      id: 'grp_knife',
      title: '04 · Messer-Modus (Alias ATTAX + 0.21)',
      titleEn: '04 · Knife Mode (Alias ATTAX + 0.21)',
      desc: 'Kombiniertes Messer-Alias: setzt praezise Sens 0.21 und T-Balken/ATTAX-Crosshair beim Ziehen des Messers (slot3).',
      descEn: 'Combined knife alias: applies 0.21 sensitivity and T-bar/ATTAX crosshair on knife equip (slot3).',
      parent: {
        key: 'opt_knife_attax_021',
        label: 'Messer Kombi-Alias',
        labelEn: 'Knife Combo Alias',
        choices: [
          { v: 1, t: 'NEU (AKTIV)', tEn: 'NEW (ON)' },
          { v: 0, t: 'AUS', tEn: 'OFF' }
        ],
        defNew: 1,
        defOld: 0
      },
      subs: [
        { key: 'opt_sub_knife_sens', label: 'Messer-Sens 0.21', labelEn: 'Knife Sens 0.21', desc: 'Setzt sensitivity 0.21 im Messer-Slot', descEn: 'Sets sensitivity 0.21 on knife slot', choices: [{ v: 1, t: 'NEU (0.21)', tEn: 'NEW (0.21)' }, { v: 0, t: 'AUS', tEn: 'OFF' }], defNew: 1, defOld: 0 },
        { key: 'opt_sub_knife_cross', label: 'ATTAX Crosshair beim Messer', labelEn: 'ATTAX Crosshair on Knife', desc: 'Aktiviert ATTAX/T-Balken-Crosshair bei Messer-Equip', descEn: 'Enables ATTAX/T-bar crosshair on knife equip', choices: [{ v: 1, t: 'NEU (AN)', tEn: 'NEW (ON)' }, { v: 0, t: 'AUS', tEn: 'OFF' }], defNew: 1, defOld: 0 }
      ]
    },
    {
      id: 'grp_e_util',
      title: '05 · Taste E Utility-Kette',
      titleEn: '05 · Key E Utility Chain',
      desc: 'NEU: E halten = Flash > Smoke · E loslassen = Decoy > Hauptwaffe > Pistole. ALT: C4 > Decoy > Flash > Knife -> Smoke.',
      descEn: 'NEW: hold E = Flash > Smoke · release E = Decoy > Primary > Pistol. OLD: C4 > Decoy > Flash > Knife -> Smoke.',
      parent: {
        key: 'opt_e_flash_decoy',
        label: 'E Utility-Kette',
        labelEn: 'E Utility Chain',
        choices: [
          { v: 1, t: 'NEU (FLASH/DECOY)', tEn: 'NEW (FLASH/DECOY)' },
          { v: 0, t: 'ALT (C4/SMOKE)', tEn: 'OLD (C4/SMOKE)' }
        ],
        defNew: 1,
        defOld: 0
      },
      subs: [
        { key: 'opt_sub_e_hold_flash', label: 'E Hold: Flash > Smoke', labelEn: 'E Hold: Flash > Smoke', desc: 'Zieht beim Halten bevorzugt Flashbang, sonst Smoke', descEn: 'Prefers Flashbang while holding E, otherwise Smoke', choices: [{ v: 1, t: 'NEU (AN)', tEn: 'NEW (ON)' }, { v: 0, t: 'AUS', tEn: 'OFF' }], defNew: 1, defOld: 0 },
        { key: 'opt_sub_e_rel_decoy', label: 'E Release: Decoy > Waffe', labelEn: 'E Release: Decoy > Weapon', desc: 'Zieht beim Loslassen Decoy > Hauptwaffe > Pistole', descEn: 'Draws Decoy > Primary > Pistol on release', choices: [{ v: 1, t: 'NEU (AN)', tEn: 'NEW (ON)' }, { v: 0, t: 'AUS', tEn: 'OFF' }], defNew: 1, defOld: 0 }
      ]
    },
    {
      id: 'grp_net_rag',
      title: '06 · Start-Netcode & Kill-Ragdolls',
      titleEn: '06 · Startup Netcode & Kill Ragdolls',
      desc: 'CS2 Start-Standard: Extra Tick = 1 (Jitter-Schutz) oder 0 (Raw Wire bei LOW 98304) & Kill-Ragdolls = 1 (EIN).',
      descEn: 'CS2 startup default: Extra Tick = 1 (jitter guard) or 0 (raw wire on LOW 98304) & Kill Ragdolls = 1 (ON).',
      parent: {
        key: 'opt_extra_tick',
        label: 'CS2 Extra Tick',
        labelEn: 'CS2 Extra Tick',
        choices: [
          { v: 0, t: '0 (DIREKT)', tEn: '0 (DIRECT)' },
          { v: 1, t: '1 (NEU-STD)', tEn: '1 (STD)' },
          { v: 2, t: '2 (LOSS)', tEn: '2 (LOSS)' }
        ],
        defNew: 1,
        defOld: 0
      },
      subs: [
        { key: 'opt_ragdolls_kills', label: 'Kill-Ragdolls (cl_predict_kill_ragdolls)', labelEn: 'Kill Ragdolls (cl_predict_kill_ragdolls)', desc: 'NEU-STD: 1 = EIN (sofortige Treffer-Rueckmeldung)', descEn: 'STD: 1 = ON (instant client-side hit feedback)', choices: [{ v: 1, t: '1 (EIN · STD)', tEn: '1 (ON · STD)' }, { v: 0, t: '0 (AUS)', tEn: '0 (OFF)' }], defNew: 1, defOld: 0 },
        { key: 'opt_sub_win_net_sync', label: 'Windows Netcode Parallel-Sync', labelEn: 'Windows Netcode Parallel Sync', desc: 'Passt NetworkThrottlingIndex & TcpAckFrequency synchron zum Tick an', descEn: 'Syncs NetworkThrottlingIndex & TcpAckFrequency with Tick', choices: [{ v: 1, t: 'NEU (SYNC)', tEn: 'NEW (SYNC)' }, { v: 0, t: 'AUS', tEn: 'OFF' }], defNew: 1, defOld: 0 }
      ]
    },
    {
      id: 'grp_comfort',
      title: '07 · Schleich-DFA, Taktik & Komfort',
      titleEn: '07 · Sneak Toggle, Tactics & Comfort',
      desc: 'Feinabstimmung fuer ALT+SHIFT Halten, G Graffiti, ALT+K/QE Waffenhand und CS2 Konsolen-Debug.',
      descEn: 'Fine-tuning for ALT+SHIFT hold, G graffiti, ALT+K/QE weapon hand and CS2 console debug logs.',
      parent: {
        key: 'opt_alt_sneak_hold',
        label: 'ALT+SHIFT Schleichen',
        labelEn: 'ALT+SHIFT Sneak',
        choices: [
          { v: 1, t: 'NEU (AN)', tEn: 'NEW (ON)' },
          { v: 0, t: 'ALT (AUS)', tEn: 'OLD (OFF)' }
        ],
        defNew: 1,
        defOld: 0
      },
      subs: [
        { key: 'opt_g_graffiti', label: 'G Graffiti / SPACE+G Fast', labelEn: 'G Graffiti / SPACE+G Fast', desc: 'G oeffnet Menue, SPACE+G sprueht sofort', descEn: 'G opens menu, SPACE+G sprays immediately', choices: [{ v: 1, t: 'NEU (AN)', tEn: 'NEW (ON)' }, { v: 0, t: 'AUS', tEn: 'OFF' }], defNew: 1, defOld: 0 },
        { key: 'opt_alt_qe_hand', label: 'ALT+QE / ALT+K Hand-Switch', labelEn: 'ALT+QE / ALT+K Hand Switch', desc: 'Wechselt Waffenhand Rechts <-> Links inkl. Slot-Spiegelung', descEn: 'Switches weapon hand Right <-> Left incl. slot mirroring', choices: [{ v: 1, t: 'NEU (AN)', tEn: 'NEW (ON)' }, { v: 0, t: 'AUS', tEn: 'OFF' }], defNew: 1, defOld: 0 },
        { key: 'opt_debug_mode', label: 'CS2 Konsole Debug-Modus', labelEn: 'CS2 Console Debug Mode', desc: '0 = sauberer Normalmodus, 1 = Diagnose-Logs', descEn: '0 = clean normal console, 1 = verbose diagnostics', choices: [{ v: 0, t: '0 (SAUBER)', tEn: '0 (CLEAN)' }, { v: 1, t: '1 (DEBUG)', tEn: '1 (DEBUG)' }], defNew: 0, defOld: 0 }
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
    const isEn = curLang === 'en';
    return '<div class="ft-seg" data-ft-key="' + esc(key) + '">' +
      choices.map((c) => {
        const on = curVal === Number(c.v) ? ' class="on"' : '';
        return '<button type="button"' + on + ' data-ft-val="' + esc(c.v) + '">' + esc(isEn && c.tEn ? c.tEn : c.t) + '</button>';
      }).join('') +
      '</div>';
  }

  function applyModalChromeLang() {
    if (!modalEl) return;
    const t = FT_UI[curLang] || FT_UI.de;
    const q = (id) => modalEl.querySelector('#' + id);
    if (q('ftEyebrow')) q('ftEyebrow').textContent = t.eyebrow;
    if (q('ftTitle')) q('ftTitle').textContent = t.title;
    if (q('btnFtCloseTop')) q('btnFtCloseTop').textContent = t.close;
    if (q('btnFtPresetNew')) q('btnFtPresetNew').textContent = t.presetNew;
    if (q('btnFtPresetOld')) q('btnFtPresetOld').textContent = t.presetOld;
    if (q('btnFtExpandAll')) {
      const cards = [...modalEl.querySelectorAll('.ft-card')];
      const allOpen = cards.length > 0 && cards.every((c) => c.open);
      q('btnFtExpandAll').textContent = allOpen ? t.collapseAll : t.expandAll;
    }
    if (q('btnFtCancel')) q('btnFtCancel').textContent = t.cancel;
    if (q('btnFtSave')) q('btnFtSave').textContent = t.save;
    if (statusEl) statusEl.textContent = t.ready;
  }

  function renderBody() {
    if (!modalEl) return;
    const listEl = modalEl.querySelector('#ftCardsList');
    if (!listEl) return;
    const isEn = curLang === 'en';
    const t = FT_UI[curLang] || FT_UI.de;
    listEl.innerHTML = SCHEMA.map((grp, idx) => {
      const openAttr = idx < 3 ? ' open' : '';
      const subsHtml = grp.subs.map((s) => (
        '<div class="ft-sub-row">' +
          '<div class="ft-sub-meta">' +
            '<span>▸ ' + esc(isEn && s.labelEn ? s.labelEn : s.label) + ' <code style="color:var(--fg-3);font-weight:400">(' + esc(s.key) + ')</code></span>' +
            '<small>' + esc(isEn && s.descEn ? s.descEn : s.desc) + '</small>' +
          '</div>' +
          renderChoiceSeg(s.key, s.choices) +
        '</div>'
      )).join('');

      return '<details class="ft-card"' + openAttr + ' data-grp="' + esc(grp.id) + '">' +
        '<summary class="ft-card-head">' +
          '<div class="ft-card-title">' +
            '<b>◆ ' + esc(isEn && grp.titleEn ? grp.titleEn : grp.title) + '</b>' +
            '<small>' + esc(isEn && grp.descEn ? grp.descEn : grp.desc) + '</small>' +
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
        if (statusEl) statusEl.textContent = (FT_UI[curLang] || FT_UI.de).changed(key, val);
      });
    });
    applyModalChromeLang();
  }

  function ensureModal() {
    if (modalEl) return modalEl;
    injectStyles();
    const t = FT_UI[curLang] || FT_UI.de;
    const wrap = document.createElement('div');
    wrap.id = 'csFeatureModal';
    wrap.className = 'modal';
    wrap.setAttribute('role', 'dialog');
    wrap.setAttribute('aria-modal', 'true');
    wrap.innerHTML =
      '<div class="modal-box">' +
        '<div class="ft-hdr">' +
          '<div>' +
            '<div id="ftEyebrow" style="font-family:var(--font-mono,monospace);font-size:10px;font-weight:700;letter-spacing:.12em;color:var(--accent-ink);text-transform:uppercase">' + esc(t.eyebrow) + '</div>' +
            '<h3 id="ftTitle" style="margin:3px 0 0;font-family:var(--font-display,Archivo,sans-serif);font-stretch:125%;font-size:17px;font-weight:900;text-transform:uppercase;letter-spacing:.03em">' + esc(t.title) + '</h3>' +
          '</div>' +
          '<button type="button" class="btn btn-xs btn-ghost" id="btnFtCloseTop">' + esc(t.close) + '</button>' +
        '</div>' +
        '<div class="ft-presets">' +
          '<button type="button" class="btn btn-sm btn-primary" id="btnFtPresetNew">' + esc(t.presetNew) + '</button>' +
          '<button type="button" class="btn btn-sm btn-outline" id="btnFtPresetOld">' + esc(t.presetOld) + '</button>' +
          '<button type="button" class="btn btn-sm btn-ghost" id="btnFtExpandAll">' + esc(t.expandAll) + '</button>' +
          '<span class="badge badge-success" id="ftApiBadge">USER_OPTIONS.CFG</span>' +
        '</div>' +
        '<div class="ft-list" id="ftCardsList"></div>' +
        '<div class="ft-status" id="ftStatusLine">' + esc(t.ready) + '</div>' +
        '<div class="modal-action">' +
          '<button type="button" class="btn btn-sm btn-ghost" id="btnFtCancel">' + esc(t.cancel) + '</button>' +
          '<button type="button" class="btn btn-sm btn-primary" id="btnFtSave">' + esc(t.save) + '</button>' +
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
      const tt = FT_UI[curLang] || FT_UI.de;
      wrap.querySelector('#btnFtExpandAll').textContent = allOpen ? tt.expandAll : tt.collapseAll;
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
      const t = FT_UI[curLang] || FT_UI.de;
      statusEl.textContent = mode === 'old' ? t.presetMsgOld : t.presetMsgNew;
    }
  }

  function setLang(lang) {
    curLang = lang === 'en' ? 'en' : 'de';
    if (modalEl) {
      renderBody();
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

    const t = FT_UI[curLang] || FT_UI.de;
    const msg = apiOk ? t.savedApi : t.savedLocal;
    if (statusEl) statusEl.textContent = msg;
    window.dispatchEvent(new CustomEvent('leeted:cfg-options-updated', { detail: { options: Object.assign({}, state), message: msg } }));
    if (window.DkZLeeted && typeof window.DkZLeeted.toast === 'function') {
      const host = document.getElementById('toastHost');
      if (host) {
        const el = window.DkZLeeted.toast(host, 'CS2 USER_OPTIONS.CFG', msg, 'ok');
        setTimeout(() => { if (el && el.parentNode) el.remove(); }, 3800);
      }
    }
  }

  function open() {
    curLang = (localStorage.getItem('dkz-leeted-lang') || 'de') === 'en' ? 'en' : 'de';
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

  window.addEventListener('leeted:lang-changed', (ev) => {
    if (ev && ev.detail && ev.detail.lang) setLang(ev.detail.lang);
  });

  loadLocalState();

  window.DkZFeatureToggles = {
    version: '1.33.7.014',
    schema: SCHEMA,
    open,
    close,
    reload,
    save,
    setLang,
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
