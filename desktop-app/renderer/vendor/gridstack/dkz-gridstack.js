/* ==========================================================================
   DkZ Modular Layout v1.33.7.013 — Reusable Vanilla 12-Column Layout Engine
   Supports drag-handle reordering, +/- column width, resize drag & localStorage
   ========================================================================== */
(() => {
  'use strict';

  function clamp(val, lo, hi) {
    return Math.max(lo, Math.min(hi, val));
  }

  function mount(gridEl, opts) {
    if (!gridEl) return null;
    const cfg = Object.assign({
      storageKey: 'dkz_gridstack_layout_v1',
      itemSelector: '.gs-item, .dkz-gs-item',
      defaultLayout: [],
      minW: 3,
      maxW: 12,
      editBtn: null,
      resetBtn: null,
      editLabelOn: 'LAYOUT · EDIT ON',
      editLabelOff: 'LAYOUT · LOCKED',
      onChange: null,
      onLog: null
    }, opts || {});

    let editMode = false;
    let dragSrcEl = null;

    function getItems() {
      return [...gridEl.children].filter((el) => el.matches && el.matches(cfg.itemSelector));
    }

    function computeFallbackLayout() {
      if (Array.isArray(cfg.defaultLayout) && cfg.defaultLayout.length) {
        return cfg.defaultLayout.map((x) => ({ id: x.id, w: x.w }));
      }
      return getItems().map((el) => ({
        id: el.getAttribute('data-gs-id'),
        w: Number(el.getAttribute('data-gs-w') || 12)
      }));
    }

    function loadLayout() {
      const fallback = computeFallbackLayout();
      try {
        const saved = JSON.parse(localStorage.getItem(cfg.storageKey) || 'null');
        if (Array.isArray(saved) && saved.length) {
          const seen = new Set(saved.map((x) => x && x.id).filter(Boolean));
          const merged = saved.filter((x) => x && x.id).map((x) => ({ id: x.id, w: Number(x.w) || 12 }));
          fallback.forEach((def) => {
            if (!seen.has(def.id)) merged.push({ id: def.id, w: def.w });
          });
          return merged;
        }
      } catch (_) {}
      return fallback;
    }

    function saveLayout() {
      const order = getItems().map((el) => ({
        id: el.getAttribute('data-gs-id'),
        w: Number(el.getAttribute('data-gs-w') || 12)
      }));
      try { localStorage.setItem(cfg.storageKey, JSON.stringify(order)); } catch (_) {}
      if (typeof cfg.onChange === 'function') cfg.onChange(order);
      return order;
    }

    function setItemWidth(el, w) {
      const clamped = clamp(Number(w) || 12, cfg.minW, cfg.maxW);
      el.setAttribute('data-gs-w', String(clamped));
      el.style.setProperty('--gs-w', String(clamped));
      const lbl = el.querySelector('.gs-wlbl, .dkz-gs-wlbl');
      if (lbl) lbl.textContent = clamped + '/12';
      return clamped;
    }

    function applyLayout(layout) {
      const map = {};
      getItems().forEach((el) => { map[el.getAttribute('data-gs-id')] = el; });
      (layout || computeFallbackLayout()).forEach((item) => {
        const el = map[item.id];
        if (!el) return;
        setItemWidth(el, item.w);
        gridEl.appendChild(el);
        delete map[item.id];
      });
      Object.values(map).forEach((el) => {
        setItemWidth(el, Number(el.getAttribute('data-gs-w') || 12));
        gridEl.appendChild(el);
      });
    }

    function setEdit(on) {
      editMode = Boolean(on);
      gridEl.classList.toggle('is-edit', editMode);
      getItems().forEach((el) => el.setAttribute('draggable', editMode ? 'true' : 'false'));
      if (cfg.editBtn) {
        const lblSpan = cfg.editBtn.querySelector('.gm-lbl, .dkz-bar-lbl');
        if (lblSpan) lblSpan.textContent = editMode ? cfg.editLabelOn : cfg.editLabelOff;
        else cfg.editBtn.textContent = editMode ? cfg.editLabelOn : cfg.editLabelOff;
        cfg.editBtn.classList.toggle('on-toggle', editMode);
        cfg.editBtn.classList.toggle('pri', editMode);
      }
      if (typeof cfg.onLog === 'function') {
        cfg.onLog(editMode ? 'Modul-Layout Edit-Modus aktiv (Drag & Resize freigeschaltet).' : 'Modul-Layout gesperrt & gespeichert.');
      }
    }

    function reset() {
      try { localStorage.removeItem(cfg.storageKey); } catch (_) {}
      const def = computeFallbackLayout();
      applyLayout(def);
      if (typeof cfg.onChange === 'function') cfg.onChange(def);
      if (typeof cfg.onLog === 'function') cfg.onLog('Modul-Layout auf 12-Spalten Standard zurueckgesetzt.');
    }

    applyLayout(loadLayout());

    getItems().forEach((item) => {
      item.addEventListener('dragstart', (e) => {
        if (!editMode) { e.preventDefault(); return; }
        dragSrcEl = item;
        item.classList.add('dragging');
        if (e.dataTransfer) {
          e.dataTransfer.effectAllowed = 'move';
          try { e.dataTransfer.setData('text/plain', item.getAttribute('data-gs-id') || ''); } catch (_) {}
        }
      });

      item.addEventListener('dragend', () => {
        item.classList.remove('dragging');
        getItems().forEach((x) => x.classList.remove('drag-over'));
        dragSrcEl = null;
        saveLayout();
      });

      item.addEventListener('dragover', (e) => {
        if (!editMode || !dragSrcEl || dragSrcEl === item) return;
        e.preventDefault();
        item.classList.add('drag-over');
      });

      item.addEventListener('dragleave', () => item.classList.remove('drag-over'));

      item.addEventListener('drop', (e) => {
        if (!editMode || !dragSrcEl || dragSrcEl === item) return;
        e.preventDefault();
        item.classList.remove('drag-over');
        const list = getItems();
        const srcIdx = list.indexOf(dragSrcEl);
        const tgtIdx = list.indexOf(item);
        if (srcIdx < tgtIdx) gridEl.insertBefore(dragSrcEl, item.nextSibling);
        else gridEl.insertBefore(dragSrcEl, item);
        saveLayout();
      });

      item.querySelectorAll('[data-gs-delta]').forEach((btn) => {
        btn.addEventListener('click', (e) => {
          e.stopPropagation();
          const cur = Number(item.getAttribute('data-gs-w') || 12);
          const delta = Number(btn.getAttribute('data-gs-delta') || 0);
          setItemWidth(item, cur + delta);
          saveLayout();
        });
      });

      const rsz = item.querySelector('.gs-resize, .dkz-gs-resize');
      if (rsz) {
        rsz.addEventListener('mousedown', (e) => {
          if (!editMode) return;
          e.preventDefault();
          e.stopPropagation();
          const startX = e.clientX;
          const startW = Number(item.getAttribute('data-gs-w') || 6);
          const colPx = Math.max(36, gridEl.clientWidth / 12);
          function onMove(ev) {
            const dCols = Math.round((ev.clientX - startX) / colPx);
            setItemWidth(item, startW + dCols);
          }
          function onUp() {
            window.removeEventListener('mousemove', onMove);
            window.removeEventListener('mouseup', onUp);
            saveLayout();
          }
          window.addEventListener('mousemove', onMove);
          window.addEventListener('mouseup', onUp);
        });
      }
    });

    if (cfg.editBtn) {
      cfg.editBtn.addEventListener('click', () => setEdit(!editMode));
    }
    if (cfg.resetBtn) {
      cfg.resetBtn.addEventListener('click', () => reset());
    }

    return {
      setEdit,
      reset,
      getLayout: loadLayout,
      save: saveLayout,
      apply: applyLayout,
      isEdit: () => editMode
    };
  }

  window.DkZGridstack = {
    version: '1.33.7.013',
    mount
  };
})();
