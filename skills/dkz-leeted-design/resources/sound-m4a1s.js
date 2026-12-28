/* DkZ_LEETED · Sound „gedämpfter Schuss“ (M4A1-S-Stil), synthetisch per WebAudio.
   Quelle: LEETED Gadgets core/fx.js v1.01.1_11. Aufruf: sfx('ok'|'round'|'ask'|'tick'|'err'). Nur nach einer Nutzeraktion. */
(function () {
  'use strict';
  var LS = { get: function (k, d) { try { var v = localStorage.getItem(k); return v === null ? d : v; } catch (e) { return d; } } };
  /* ---------- Sound: leiser, dumpfer Schuss mit Schalldaempfer (synthetisch, keine Samples) ---------- */
  var AC = null, NOISE = null;
  var snd = { on: LS.get('leeted-snd', '1') === '1', vol: +LS.get('leeted-vol', '0.55') };
  function ctx() {
    AC = AC || new (window.AudioContext || window.webkitAudioContext)();
    if (AC.state === 'suspended') AC.resume();
    if (!NOISE) {
      NOISE = AC.createBuffer(1, AC.sampleRate * 0.4, AC.sampleRate);
      var d = NOISE.getChannelData(0); for (var i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1;
    }
    return AC;
  }
  function shot(out, t, g) {
    var a = AC;
    // 1) dumpfer Druck: tiefer Sinus, faellt schnell ab
    var o = a.createOscillator(), og = a.createGain();
    o.type = 'sine'; o.frequency.setValueAtTime(150, t); o.frequency.exponentialRampToValueAtTime(46, t + 0.11);
    og.gain.setValueAtTime(0.0001, t); og.gain.exponentialRampToValueAtTime(0.9 * g, t + 0.004); og.gain.exponentialRampToValueAtTime(0.0001, t + 0.14);
    o.connect(og); og.connect(out); o.start(t); o.stop(t + 0.16);
    // 2) "Pfft": Rauschen durch Bandpass, der nach unten wandert
    var n = a.createBufferSource(), bp = a.createBiquadFilter(), ng = a.createGain();
    n.buffer = NOISE; bp.type = 'bandpass'; bp.Q.value = 0.8;
    bp.frequency.setValueAtTime(1500, t); bp.frequency.exponentialRampToValueAtTime(360, t + 0.13);
    ng.gain.setValueAtTime(0.0001, t); ng.gain.exponentialRampToValueAtTime(0.55 * g, t + 0.003); ng.gain.exponentialRampToValueAtTime(0.0001, t + 0.17);
    n.connect(bp); bp.connect(ng); ng.connect(out); n.start(t); n.stop(t + 0.2);
    // 3) Mechanik: Verschluss vor und zurueck
    click(out, t + 0.045, 0.16 * g); click(out, t + 0.11, 0.1 * g);
  }
  function click(out, t, g) {
    var a = AC, n = a.createBufferSource(), hp = a.createBiquadFilter(), cg = a.createGain();
    n.buffer = NOISE; hp.type = 'highpass'; hp.frequency.value = 2600;
    cg.gain.setValueAtTime(0.0001, t); cg.gain.exponentialRampToValueAtTime(g, t + 0.001); cg.gain.exponentialRampToValueAtTime(0.0001, t + 0.018);
    n.connect(hp); hp.connect(cg); cg.connect(out); n.start(t, Math.random() * 0.2); n.stop(t + 0.03);
  }
  function sfx(type) {
    if (!snd.on) return;
    try {
      var a = ctx(), t = a.currentTime + 0.01;
      var out = a.createGain(), lp = a.createBiquadFilter();
      lp.type = 'lowpass'; lp.frequency.value = 4800; out.gain.value = 0.42 * snd.vol;
      out.connect(lp); lp.connect(a.destination);
      ({
        ok: function () { shot(out, t, 1); },                                   // Schritt fertig
        round: function () { shot(out, t, 1); shot(out, t + 0.17, 0.85); },     // Runde fertig (Doppelschuss)
        ask: function () { shot(out, t, 0.55); },                               // Frage / Vorschlag
        tick: function () { click(out, t, 0.12); },                             // Bedienung
        err: function () { shot(out, t, 0.7); shot(out, t + 0.28, 0.5); }       // Fehler
      }[type] || function () {})();
    } catch (e) {}
  }

  window.sfx = sfx;
})();
