// Ползунок уровня. Разметка: <div class="lvl" data-value="2" data-rec="1" data-icon="fill"></div>
// data-icon: fill (мозг с заливкой) | line (мозг контуром) | spark (искра).
// data-levels="А,Б,В" — свои уровни (последний — «Галактика» с мерцанием).
// Событие 'change' с detail = номер уровня; el.lvl.set(n) — выставить уровень.
(function () {
  const LEVELS = ['Низкий', 'Средний', 'Высокий', 'Очень высокий', 'Максимум', 'Галактика'];
  const P = '<path d="M12 18V5"/><path d="M15 13a4.17 4.17 0 0 1-3-4 4.17 4.17 0 0 1-3 4"/><path d="M17.598 6.5A3 3 0 1 0 12 5a3 3 0 1 0-5.598 1.5"/><path d="M17.997 5.125a4 4 0 0 1 2.526 5.77"/><path d="M18 18a4 4 0 0 0 2-7.464"/><path d="M19.967 17.483A4 4 0 1 1 12 18a4 4 0 1 1-7.967-.517"/><path d="M6 18a4 4 0 0 1-2-7.464"/><path d="M6.003 5.125a4 4 0 0 0-2.526 5.77"/>';
  const S = '<path d="M12 4.2a3.2 3.2 0 0 0-5.6-.9A4 4 0 0 0 3.3 9a4.1 4.1 0 0 0 .6 6.6A4 4 0 0 0 8 20.6 3.9 3.9 0 0 0 12 19a3.9 3.9 0 0 0 4 1.6 4 4 0 0 0 4.1-5A4.1 4.1 0 0 0 20.7 9a4 4 0 0 0-3.1-5.7A3.2 3.2 0 0 0 12 4.2Z"/>';
  const ICONS = {
    line: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">${P}</svg>`,
    fill: `<svg viewBox="0 0 24 24" stroke-linecap="round" stroke-linejoin="round"><g fill="currentColor" stroke="currentColor" stroke-width="1.4">${S}</g><g fill="none" stroke="var(--card)" stroke-width="1.6" opacity=".85">${P}</g></svg>`,
    spark: '<svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 2.5c.5 4.6 2.4 7 7.5 8-5.1 1-7 3.4-7.5 8-.5-4.6-2.4-7-7.5-8 5.1-1 7-3.4 7.5-8Z"/><path d="M19 15.5c.2 1.8 1 2.6 2.5 3-1.5.4-2.3 1.2-2.5 3-.2-1.8-1-2.6-2.5-3 1.5-.4 2.3-1.2 2.5-3Z" opacity=".7"/></svg>',
  };
  function mount(el) {
    if (el.lvl) return;
    const L = el.dataset.levels ? el.dataset.levels.split(',').map((x) => x.trim()) : LEVELS;
    const n = L.length, rec = +(el.dataset.rec ?? 1);
    let value = +(el.dataset.value ?? 2);
    const pos = (i) => 6 + i * (88 / (n - 1));
    el.innerHTML = `<div class="lvl__head"><span>Уровень</span><b></b><button class="lvl__q" type="button" aria-label="Что это">?</button></div>
      <div class="lvl__ends"><span>Быстрее</span><span>Умнее</span></div>
      <div class="lvl__track" tabindex="0" role="slider" aria-label="Уровень" aria-valuemin="0" aria-valuemax="${n - 1}">
        <div class="lvl__fill"><canvas></canvas></div>
        ${L.map((_, i) => `<span class="${i === rec ? 'lvl__rec' : 'lvl__dot'}" style="left:${pos(i)}%"></span>`).join('')}
        <div class="lvl__thumb"><div class="lvl__rays">${Array.from({ length: 22 }, (_, k) => { const a = (k / 22) * Math.PI * 2, r = 20 + (k % 3) * 5; return `<i style="transform:translate(${Math.cos(a) * r - 1}px,${Math.sin(a) * r - 1}px);opacity:${0.35 + (k % 4) * 0.2}"></i>`; }).join('')}</div>
        <span class="lvl__ic">${ICONS[el.dataset.icon] || ICONS.fill}</span></div>
      </div>
      <div class="lvl__foot"><span style="left:${pos(rec)}%">Рекомендуем</span></div>`;
    const tr = el.querySelector('.lvl__track'), fill = el.querySelector('.lvl__fill'), th = el.querySelector('.lvl__thumb'), cv = el.querySelector('canvas');
    function set(v, user) {
      v = Math.max(0, Math.min(n - 1, v));
      const changed = v !== value, wasTop = el.classList.contains('is-top');
      value = v;
      const p = pos(v);
      th.style.left = p + '%';
      fill.style.width = `calc(${p}% + 15px)`;
      el.querySelector('.lvl__head b').textContent = L[v];
      tr.setAttribute('aria-valuenow', v); tr.setAttribute('aria-valuetext', L[v]);
      el.classList.toggle('is-top', v === n - 1);
      if (v === n - 1 && !wasTop && user) { el.classList.remove('burst'); void el.offsetWidth; el.classList.add('burst'); }
      if (changed && user) el.dispatchEvent(new CustomEvent('change', { detail: v }));
    }
    const fromX = (x) => { const r = tr.getBoundingClientRect(); return Math.round((((x - r.left) / r.width) * 100 - 6) / 88 * (n - 1)); };
    tr.addEventListener('pointerdown', (e) => { tr.setPointerCapture(e.pointerId); el.classList.add('drag'); set(fromX(e.clientX), 1); });
    tr.addEventListener('pointermove', (e) => { if (tr.hasPointerCapture(e.pointerId)) set(fromX(e.clientX), 1); });
    tr.addEventListener('pointerup', () => el.classList.remove('drag'));
    tr.addEventListener('keydown', (e) => {
      if (e.key === 'ArrowRight' || e.key === 'ArrowUp') { set(value + 1, 1); e.preventDefault(); }
      if (e.key === 'ArrowLeft' || e.key === 'ArrowDown') { set(value - 1, 1); e.preventDefault(); }
    });
    // Мерцающие пиксели «Галактики».
    const ctx = cv.getContext('2d'); let cells = [];
    function size() {
      const r = cv.getBoundingClientRect(), d = devicePixelRatio || 1;
      cv.width = r.width * d; cv.height = r.height * d; ctx.setTransform(d, 0, 0, d, 0, 0);
      cells = [];
      for (let x = 4; x < r.width; x += 5.5) for (let y = 3; y < r.height - 3; y += 5.5) cells.push({ x, y, ph: Math.random() * 6.3, sp: 0.6 + Math.random() * 2.2, h: Math.random() });
    }
    function frame(t) {
      if (!el.isConnected) return;
      if (el.classList.contains('is-top')) {
        const w = cv.getBoundingClientRect().width, cs = getComputedStyle(el);
        const C = [cs.getPropertyValue('--plan'), cs.getPropertyValue('--info'), cs.getPropertyValue('--bad')];
        ctx.clearRect(0, 0, w, 40);
        for (const c of cells) {
          const k = c.x / w, tw = (Math.sin((t / 1000) * c.sp + c.ph) + 1) / 2;
          const a = Math.min(1, Math.pow(k, 1.1) * 1.3) * (0.35 + 0.65 * tw);
          if (a < 0.04) continue;
          ctx.globalAlpha = a; ctx.fillStyle = c.h < 0.45 ? C[0] : c.h < 0.8 ? C[1] : C[2]; ctx.fillRect(c.x, c.y, 4, 4);
        }
        ctx.globalAlpha = 1;
      }
      requestAnimationFrame(frame);
    }
    new ResizeObserver(size).observe(cv); size(); requestAnimationFrame(frame);
    set(value);
    el.lvl = { set: (v) => set(v), get value() { return value; } };
  }
  const all = () => document.querySelectorAll('.lvl').forEach(mount);
  window.levelSlider = all;
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', all); else all();
})();
