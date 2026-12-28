/* @ds-bundle: {"format":4,"namespace":"DkZLeeted","components":[{"name":"Button"},{"name":"Segment"},{"name":"Tile"},{"name":"Gauge"},{"name":"Ampel"},{"name":"InfoPopover"},{"name":"GuideSpotlight"},{"name":"ProposalDialog"},{"name":"Toast"},{"name":"ScriptNode"},{"name":"EditorLine"},{"name":"LangSwitch"},{"name":"ThemeSwitch"},{"name":"Logo3D"},{"name":"Ticker"},{"name":"Sound"}]} */
/* DkZ_LEETED · Vanilla-Helfer (keine Frameworks). Aus LEETED Gadgets core/fx.js und dem Config Manager. */
(function () {
  'use strict';
  var esc = function (s) { var d = document.createElement('div'); d.textContent = s == null ? '' : String(s); return d.innerHTML; };

  /* 3D-Logo-Emblem: Hexagon, L, Fadenkreuz. Farben aus den Tokens. */
  var LOGO = '<svg viewBox="0 0 64 64" aria-hidden="true"><defs><linearGradient id="ltg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="var(--accent)"/><stop offset=".55" stop-color="var(--pink)"/><stop offset="1" stop-color="var(--info)"/></linearGradient></defs>' +
    '<path d="M32 3 57 17.5v29L32 61 7 46.5v-29z" fill="var(--accent-soft)" stroke="url(#ltg)" stroke-width="2.2"/>' +
    '<path d="M32 10 51 21v22L32 54 13 43V21z" fill="none" stroke="url(#ltg)" stroke-width=".8" opacity=".55"/>' +
    '<path d="M24 19v26h17" fill="none" stroke="url(#ltg)" stroke-width="5" stroke-linecap="square"/>' +
    '<circle cx="41" cy="25" r="5" fill="none" stroke="var(--ok)" stroke-width="1.4"/><path d="M41 17v4M41 29v4M33 25h4M45 25h4" stroke="var(--ok)" stroke-width="1.4"/></svg>';

  /* Ringanzeige: {v, max, label, text, unit, color} → HTML */
  function gauge(g) {
    var max = g.max || 100, v = Math.max(0, Math.min(max, +g.v || 0)), r = 26, c = 2 * Math.PI * r, off = c * (1 - v / max);
    return '<div class="lt-g" title="' + esc(g.title || g.label) + '"><svg viewBox="0 0 64 64"><circle cx="32" cy="32" r="' + r + '" class="bgc"/>' +
      '<circle cx="32" cy="32" r="' + r + '" class="fgc" style="stroke:' + (g.color || 'var(--ok)') + ';stroke-dasharray:' + c.toFixed(1) + ';stroke-dashoffset:' + c.toFixed(1) + '" data-off="' + off.toFixed(1) + '"/></svg>' +
      '<b' + (String(g.text != null ? g.text : v).length > 5 ? ' class="long"' : '') + ' style="color:' + (g.color || 'var(--ok)') + '">' + esc(g.text != null ? g.text : v) + (g.unit ? '<small>' + esc(g.unit) + '</small>' : '') + '</b><span>' + esc(g.label) + '</span></div>';
  }
  function animateGauges(root) { requestAnimationFrame(function () { requestAnimationFrame(function () { (root || document).querySelectorAll('.lt-g .fgc').forEach(function (x) { x.style.strokeDashoffset = x.dataset.off; }); }); }); }

  /* Sound: gedämpfter Schuss (M4A1-S-Stil), rein synthetisch. Nur nach einer Nutzeraktion. */
  var AC = null, NZ = null, vol = 0.55;
  function ctx() {
    AC = AC || new (window.AudioContext || window.webkitAudioContext)();
    if (AC.state === 'suspended') AC.resume();
    if (!NZ) { NZ = AC.createBuffer(1, AC.sampleRate * 0.4, AC.sampleRate); var d = NZ.getChannelData(0); for (var i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1; }
    return AC;
  }
  function click(out, t, g) {
    var n = AC.createBufferSource(), hp = AC.createBiquadFilter(), e = AC.createGain();
    n.buffer = NZ; hp.type = 'highpass'; hp.frequency.value = 2600;
    e.gain.setValueAtTime(0.0001, t); e.gain.exponentialRampToValueAtTime(g, t + 0.001); e.gain.exponentialRampToValueAtTime(0.0001, t + 0.018);
    n.connect(hp); hp.connect(e); e.connect(out); n.start(t, Math.random() * 0.2); n.stop(t + 0.03);
  }
  function shot(out, t, g) {
    var o = AC.createOscillator(), og = AC.createGain();
    o.type = 'sine'; o.frequency.setValueAtTime(150, t); o.frequency.exponentialRampToValueAtTime(46, t + 0.11);
    og.gain.setValueAtTime(0.0001, t); og.gain.exponentialRampToValueAtTime(0.9 * g, t + 0.004); og.gain.exponentialRampToValueAtTime(0.0001, t + 0.14);
    o.connect(og); og.connect(out); o.start(t); o.stop(t + 0.16);
    var n = AC.createBufferSource(), bp = AC.createBiquadFilter(), ng = AC.createGain();
    n.buffer = NZ; bp.type = 'bandpass'; bp.Q.value = 0.8;
    bp.frequency.setValueAtTime(1500, t); bp.frequency.exponentialRampToValueAtTime(360, t + 0.13);
    ng.gain.setValueAtTime(0.0001, t); ng.gain.exponentialRampToValueAtTime(0.55 * g, t + 0.003); ng.gain.exponentialRampToValueAtTime(0.0001, t + 0.17);
    n.connect(bp); bp.connect(ng); ng.connect(out); n.start(t); n.stop(t + 0.2);
    click(out, t + 0.045, 0.16 * g); click(out, t + 0.11, 0.1 * g);
  }
  function sfx(type) {
    try {
      var a = ctx(), t = a.currentTime + 0.01, out = a.createGain(), lp = a.createBiquadFilter();
      lp.type = 'lowpass'; lp.frequency.value = 4800; out.gain.value = 0.42 * vol; out.connect(lp); lp.connect(a.destination);
      ({ ok: function () { shot(out, t, 1); }, round: function () { shot(out, t, 1); shot(out, t + 0.17, 0.85); }, ask: function () { shot(out, t, 0.55); },
        tick: function () { click(out, t, 0.12); }, err: function () { shot(out, t, 0.7); shot(out, t + 0.28, 0.5); } }[type] || function () {})();
    } catch (e) {}
  }

  /* Info-Popover an einem .lt-i-Knopf: Smart Fixed Viewport-Positioning (kein Clipping durch overflow-Container!) */
  var activePop = null, activeBtn = null, activePopAt = 0;
  function closeAllInfoPops() {
    if (activePop && activePop.parentNode) activePop.remove();
    if (activeBtn) activeBtn.setAttribute('aria-expanded', 'false');
    activePop = null;
    activeBtn = null;
  }

  function infoPop(btn) {
    if (activeBtn === btn && activePop) {
      closeAllInfoPops();
      sfx('tick');
      return;
    }
    closeAllInfoPops();
    var p = document.createElement('div');
    p.className = 'lt-pop lt-pop-fixed';
    p.setAttribute('role', 'tooltip');
    var badge = btn.dataset.badge ? '<span class="pop-badge">' + esc(btn.dataset.badge) + '</span>' : '';
    p.innerHTML =
      '<div class="pop-hdr"><h4>' + esc(btn.dataset.title || 'INFO') + '</h4>' + badge + '<button class="pop-x" type="button" aria-label="Close">×</button></div>' +
      '<p>' + esc(btn.dataset.text || '') + '</p>' +
      (btn.dataset.ref ? '<span class="ref">→ ' + esc(btn.dataset.ref) + '</span>' : '');
    document.body.appendChild(p);
    var xBtn = p.querySelector('.pop-x');
    if (xBtn) xBtn.addEventListener('click', function (ev) { ev.stopPropagation(); closeAllInfoPops(); sfx('tick'); });

    var r = btn.getBoundingClientRect();
    var pw = p.offsetWidth || 320;
    var ph = p.offsetHeight || 130;
    var left = r.left - 8;
    var top  = r.bottom + 8;
    if (left + pw > window.innerWidth - 14) left = window.innerWidth - pw - 14;
    if (left < 12) left = 12;
    if (top + ph > window.innerHeight - 14) top = Math.max(12, r.top - ph - 8);
    p.style.position = 'fixed';
    p.style.left = Math.round(left) + 'px';
    p.style.top  = Math.round(top) + 'px';
    p.style.zIndex = '9999';

    btn.setAttribute('aria-expanded', 'true');
    activePop = p;
    activeBtn = btn;
    activePopAt = Date.now();
    sfx('tick');
  }

  function bindInfo(root) {
    (root || document).querySelectorAll('.lt-i').forEach(function (b) {
      if (b.dataset.bound === '1') return;
      b.dataset.bound = '1';
      b.addEventListener('click', function (ev) {
        ev.stopPropagation();
        infoPop(b);
      });
    });
  }

  document.addEventListener('click', function (ev) {
    if (!activePop) return;
    if (activePop.contains(ev.target) || (activeBtn && activeBtn.contains(ev.target))) return;
    closeAllInfoPops();
  });
  window.addEventListener('keydown', function (ev) {
    if (ev.key === 'Escape' && activePop) closeAllInfoPops();
  });
  window.addEventListener('resize', function () {
    if (activePop) closeAllInfoPops();
  });
  document.addEventListener('scroll', function () {
    if (activePop && (Date.now() - activePopAt) > 250) closeAllInfoPops();
  }, true);

  /* Toast */
  function toast(host, title, text, kind) {
    var t = document.createElement('div'); t.className = 'lt-toast' + (kind ? ' ' + kind : '');
    t.innerHTML = '<b>' + esc(title) + '</b><span>' + esc(text) + '</span>'; host.appendChild(t); return t;
  }

  window.DkZLeeted = {
    version: 'v1.33.7.77',
    logoSVG: LOGO,
    gauge: gauge,
    animateGauges: animateGauges,
    sfx: sfx,
    setVolume: function (v) { vol = v; },
    infoPop: infoPop,
    closeAllInfoPops: closeAllInfoPops,
    bindInfo: bindInfo,
    toast: toast,
    esc: esc
  };
})();
