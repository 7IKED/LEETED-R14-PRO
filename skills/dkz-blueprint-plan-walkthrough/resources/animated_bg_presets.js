/**
 * DkZ_LEETED v4.0 — Animierte Hintergrund-Presets für 16:9 Hyperframes & UI-Overlays
 * Skill: dkz-blueprint-plan-walkthrough (DEVKiTZ™ Universal System Skill)
 *
 * Marken-Trennung:
 *   brand: 'leeted' -> CS2 Pro-Gaming (Radar-Sweep, Sub-Tick Waveform, Fadenkreuz-Vektoren, Aim-Grid)
 *   brand: 'dkz'    -> DEVKiTZ™ System / OS / Workflows (Modulares Dev-Vektorgitter, Node-Flow, System-Puls)
 */
(function (global) {
  'use strict';

  function readCssColors(mode) {
    var root = document.documentElement;
    var theme = root.getAttribute('data-theme') || 'dark';
    var cs = getComputedStyle(root);
    var acc = (cs.getPropertyValue('--accent') || '#fa1e4e').trim();
    var ok = (cs.getPropertyValue('--ok') || '#00d084').trim();
    var info = (cs.getPropertyValue('--info') || '#5ab2ff').trim();
    var warn = (cs.getPropertyValue('--warn') || '#ffb800').trim();
    var isLight = theme === 'light';
    var isMatrix = theme === 'matrix';
    return {
      theme: theme,
      isLight: isLight,
      isMatrix: isMatrix,
      acc: isMatrix ? '#b6ff00' : (isLight ? '#c80a36' : acc),
      sec: isLight ? '#135fa8' : info,
      ok: isLight ? '#007a4d' : ok,
      warn: isLight ? '#a66000' : warn,
      gridAlpha: isLight ? 0.045 : 0.065,
      radarAlpha: isLight ? 0.09 : 0.14
    };
  }

  function hexToRgba(hex, alpha) {
    var clean = String(hex || '').replace('#', '').trim();
    if (clean.length === 3) {
      clean = clean[0] + clean[0] + clean[1] + clean[1] + clean[2] + clean[2];
    }
    if (!/^[0-9a-fA-F]{6}$/.test(clean)) {
      return 'rgba(250,30,78,' + alpha + ')';
    }
    var n = parseInt(clean, 16);
    var r = (n >> 16) & 255;
    var g = (n >> 8) & 255;
    var b = n & 255;
    return 'rgba(' + r + ',' + g + ',' + b + ',' + alpha + ')';
  }

  function initAnimatedBg(options) {
    var opts = options || {};
    var brand = String(opts.brand || 'leeted').toLowerCase() === 'dkz' ? 'dkz' : 'leeted';
    var canvasId = opts.canvasId || (brand === 'leeted' ? 'leeted-pro-bg' : 'dkz-sys-bg');
    var canvas = document.getElementById(canvasId);
    if (!canvas) {
      canvas = document.createElement('canvas');
      canvas.id = canvasId;
      canvas.setAttribute('aria-hidden', 'true');
      canvas.style.cssText = 'position:fixed;inset:0;width:100vw;height:100vh;z-index:0;pointer-events:none;';
      document.body.insertBefore(canvas, document.body.firstChild);
    }

    var ctx = canvas.getContext('2d');
    if (!ctx) return null;

    var reduceMotion = !!(window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches);
    var dpr = Math.min(window.devicePixelRatio || 1, 2);
    var w = 1280;
    var h = 720;
    var particles = [];
    var i;
    for (i = 0; i < (brand === 'leeted' ? 28 : 24); i++) {
      particles.push({
        x: ((i * 197) % 1000) / 1000,
        y: ((i * 313 + 71) % 1000) / 1000,
        vx: (((i % 5) - 2) || 1) * 0.00018,
        vy: ((((i + 2) % 5) - 2) || -1) * 0.00014,
        r: (i % 3) + 1.2,
        kind: i % 3
      });
    }

    function resize() {
      dpr = Math.min(window.devicePixelRatio || 1, 2);
      w = window.innerWidth || 1280;
      h = window.innerHeight || 720;
      canvas.width = Math.max(1, Math.floor(w * dpr));
      canvas.height = Math.max(1, Math.floor(h * dpr));
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    }

    function drawLeeted(t, c) {
      // Tactical CS2 Aim-Grid
      var step = 48;
      var ox = (t * 8) % step;
      var oy = (t * 5) % step;
      ctx.lineWidth = 1;
      ctx.strokeStyle = hexToRgba(c.acc, c.gridAlpha * 0.8);
      ctx.beginPath();
      for (var gx = -step + ox; gx < w + step; gx += step) {
        ctx.moveTo(gx, 0);
        ctx.lineTo(gx, h);
      }
      for (var gy = -step + oy; gy < h + step; gy += step) {
        ctx.moveTo(0, gy);
        ctx.lineTo(w, gy);
      }
      ctx.stroke();

      // Corner Radar Sweep (Right Bottom + Left Top Anchor)
      var rx = w * 0.88;
      var ry = h * 0.18;
      var maxR = Math.min(w, h) * 0.16;
      for (var ring = 1; ring <= 3; ring++) {
        ctx.beginPath();
        ctx.arc(rx, ry, (maxR / 3) * ring, 0, Math.PI * 2);
        ctx.strokeStyle = hexToRgba(c.sec, c.radarAlpha * 0.7);
        ctx.stroke();
      }
      var sweepAngle = t * 0.9;
      ctx.beginPath();
      ctx.moveTo(rx, ry);
      ctx.arc(rx, ry, maxR, sweepAngle, sweepAngle + 0.55);
      ctx.closePath();
      ctx.fillStyle = hexToRgba(c.acc, c.radarAlpha * 0.55);
      ctx.fill();

      // Crosshair Vector Reticle (subtle center-left tactical ring)
      var cx = w * 0.12;
      var cy = h * 0.84;
      var pulse = 1 + Math.sin(t * 2.1) * 0.08;
      ctx.strokeStyle = hexToRgba(c.acc, c.radarAlpha);
      ctx.beginPath();
      ctx.arc(cx, cy, 26 * pulse, 0, Math.PI * 2);
      ctx.moveTo(cx - 38, cy);
      ctx.lineTo(cx - 12, cy);
      ctx.moveTo(cx + 12, cy);
      ctx.lineTo(cx + 38, cy);
      ctx.moveTo(cx, cy - 38);
      ctx.lineTo(cx, cy - 12);
      ctx.moveTo(cx, cy + 12);
      ctx.lineTo(cx, cy + 38);
      ctx.stroke();

      // Sub-Tick 64Hz / 128-tick Waveform Ribbon along bottom
      ctx.beginPath();
      var baseY = h * 0.94;
      for (var x = 0; x <= w; x += 18) {
        var y = baseY + Math.sin(x * 0.015 + t * 2.4) * 6 + Math.cos(x * 0.032 - t * 1.6) * 3;
        if (x === 0) ctx.moveTo(x, y);
        else ctx.lineTo(x, y);
      }
      ctx.strokeStyle = hexToRgba(c.ok, c.isLight ? 0.18 : 0.22);
      ctx.lineWidth = 1.5;
      ctx.stroke();

      // Telemetry particles
      for (var pIdx = 0; pIdx < particles.length; pIdx++) {
        var p = particles[pIdx];
        if (!reduceMotion) {
          p.x = (p.x + p.vx + 1) % 1;
          p.y = (p.y + p.vy + 1) % 1;
        }
        var px = p.x * w;
        var py = p.y * h;
        var col = p.kind === 0 ? c.acc : (p.kind === 1 ? c.sec : c.ok);
        ctx.fillStyle = hexToRgba(col, c.isLight ? 0.22 : 0.34);
        ctx.fillRect(px, py, p.r * 1.4, p.r * 1.4);
      }
    }

    function drawDkz(t, c) {
      // Clean DEVKiTZ™ System Isometric / Vector Lattice + Node Flow
      var step = 56;
      ctx.lineWidth = 1;
      ctx.strokeStyle = hexToRgba(c.sec, c.gridAlpha);
      ctx.beginPath();
      for (var gx = 0; gx < w; gx += step) {
        ctx.moveTo(gx, 0);
        ctx.lineTo(gx, h);
      }
      for (var gy = 0; gy < h; gy += step) {
        ctx.moveTo(0, gy);
        ctx.lineTo(w, gy);
      }
      ctx.stroke();

      // Connected system telemetry nodes + subtle pulse rings
      var pts = [];
      for (var pIdx = 0; pIdx < particles.length; pIdx++) {
        var p = particles[pIdx];
        if (!reduceMotion) {
          p.x = (p.x + p.vx * 0.8 + 1) % 1;
          p.y = (p.y + p.vy * 0.8 + 1) % 1;
        }
        pts.push({ x: p.x * w, y: p.y * h, kind: p.kind, r: p.r });
      }
      ctx.strokeStyle = hexToRgba(c.acc, c.isLight ? 0.08 : 0.14);
      ctx.lineWidth = 1;
      for (var a = 0; a < pts.length; a++) {
        for (var b = a + 1; b < pts.length; b++) {
          var dx = pts[a].x - pts[b].x;
          var dy = pts[a].y - pts[b].y;
          if (dx * dx + dy * dy < 22000) {
            ctx.beginPath();
            ctx.moveTo(pts[a].x, pts[a].y);
            ctx.lineTo(pts[b].x, pts[b].y);
            ctx.stroke();
          }
        }
      }
      for (var k = 0; k < pts.length; k++) {
        var pt = pts[k];
        var col = pt.kind === 0 ? c.acc : (pt.kind === 1 ? c.sec : c.ok);
        ctx.beginPath();
        ctx.arc(pt.x, pt.y, pt.r + 1, 0, Math.PI * 2);
        ctx.fillStyle = hexToRgba(col, c.isLight ? 0.25 : 0.42);
        ctx.fill();
      }
    }

    var rafId = 0;
    var start = performance.now();
    function frame(now) {
      var t = (now - start) / 1000;
      ctx.clearRect(0, 0, w, h);
      var c = readCssColors(brand);
      if (brand === 'leeted') drawLeeted(t, c);
      else drawDkz(t, c);
      if (!reduceMotion) {
        rafId = requestAnimationFrame(frame);
      }
    }

    resize();
    window.addEventListener('resize', resize);
    rafId = requestAnimationFrame(frame);
    return {
      canvas: canvas,
      stop: function () {
        if (rafId) cancelAnimationFrame(rafId);
        window.removeEventListener('resize', resize);
      }
    };
  }

  global.DkZBlueprintBg = {
    initAnimatedBg: initAnimatedBg
  };
})(typeof window !== 'undefined' ? window : this);
