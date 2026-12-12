// Радар поиска: синие кольца, вращающийся луч, найденное — круглые значки; луч проходит и значок вспыхивает.
// Сам находит <div class="rd" data-radar="seek|found|empty">. Свои находки: StudioRadar.mount(el, {mode:'found', items:[{k:'img'|'vid'|'lock', n:'Фото', x, y}]}).
(() => {
  const L = (d) => `<svg viewBox="0 0 24 24" aria-hidden="true">${d}</svg>`;
  const IC = {
    img: L('<rect x="3" y="4" width="18" height="16" rx="3.5"/><circle cx="15.5" cy="9.5" r="1.6"/><path d="M4 17.5l4.6-4.8a1 1 0 0 1 1.5.1l2.4 3.1 1.8-2.3a1 1 0 0 1 1.5 0L20 16"/>'),
    vid: L('<rect x="2.5" y="6" width="13" height="12" rx="3"/><path d="M15.5 10.5l4.3-2.6a.8.8 0 0 1 1.2.7v6.8a.8.8 0 0 1-1.2.7l-4.3-2.6"/><path d="M7.5 10v4l3.2-2z"/>'),
    lock: L('<rect x="4.5" y="10.5" width="15" height="10" rx="3"/><path d="M8 10.5V8a4 4 0 0 1 8 0v2.5"/><path d="M12 14.5v2.5"/>'),
  };
  const ITEMS = [{ k: 'img', n: 'Фото', x: 65, y: 28.5 }, { k: 'vid', n: 'Видео', x: 25.2, y: 47 }, { k: 'lock', n: 'Защищённое', x: 62.4, y: 71.4 }];
  const DOTS = [{ x: 40.5, y: 20.5, c: 'var(--pink)' }, { x: 70, y: 41, c: 'var(--ink)' }, { x: 40.5, y: 61.5, c: 'var(--ok)' }, { x: 77.5, y: 57.5, c: 'var(--mut)' }, { x: 25, y: 75.5, c: 'var(--off)', s: 2.2 }];
  const R = [4.5, 8, 12, 17, 23, 30, 38, 47, 57, 70, 100].map((p) => p / 2);
  const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
  const word = (n) => { const a = n % 10, b = n % 100; return a === 1 && b !== 11 ? 'находка' : a >= 2 && a <= 4 && (b < 12 || b > 14) ? 'находки' : 'находок'; };

  function mount(el, opt = {}) {
    const mode = opt.mode || 'seek';
    const T = mode === 'empty' ? 9 : 4.5;
    const found = mode === 'found' ? opt.items || ITEMS : [];
    // луч идёт против часовой стрелки от 0°: значок вспыхивает, когда луч над ним
    const ang = (it) => ((Math.atan2(it.y - 50, it.x - 50) * 180) / Math.PI + 360) % 360;
    const hit = (it) => ((((360 - ang(it)) % 360) / 360) * T).toFixed(2) + 's';
    el.classList.add('rd');
    el.classList.toggle('rd--slow', mode === 'empty');
    el.innerHTML = `<div class="rd__pl">
      <svg class="rd__rg" viewBox="0 0 100 100" aria-hidden="true">${R.map((r, i) => `<circle cx="50" cy="50" r="${r.toFixed(1)}" style="stroke-opacity:${(0.95 - i * 0.075).toFixed(2)}"/>`).join('')}</svg>
      <div class="rd__sw"></div>
      <div class="rd__orb">${mode === 'empty' ? '' : DOTS.map((d, i) => `<i class="rd__dt" style="left:${d.x}%;top:${d.y}%;--c:${d.c};--d:${-i * 1.3}s;${d.s ? `width:${d.s}%;height:${d.s}%` : ''}"></i>`).join('')}
      ${found.map((it, i) => `<button class="rd__ic" data-i="${i}" title="${esc(it.n)}" aria-label="${esc(it.n)}" style="left:${it.x}%;top:${it.y}%;--in:${i * 0.12}s;--h:${hit(it)}">${IC[it.k] || IC.img}</button>`).join('')}</div>
      <div class="rd__c"></div>
    </div><div class="rd__cap" aria-live="polite"></div>`;
    const cap = el.querySelector('.rd__cap');
    const say = (b, s) => (cap.innerHTML = `<b>${esc(b)}</b><span>${esc(s)}</span>`);
    const base = () => mode === 'seek' ? say('Ищем рядом…', 'Подождите несколько секунд')
      : mode === 'found' ? say(`Найдено: ${found.length}`, 'Нажмите на значок, чтобы открыть')
      : say('0 найдено', 'Рядом никого нет. Подвиньтесь ближе и повторите');
    base();
    el.onclick = (e) => {
      const b = e.target.closest('.rd__ic'); if (!b) return;
      const on = b.classList.contains('on');
      el.querySelectorAll('.rd__ic').forEach((x) => x.classList.remove('on'));
      if (on) return base();
      b.classList.add('on');
      const it = found[+b.dataset.i];
      say(it.n, 'Выбрано');
      el.dispatchEvent(new CustomEvent('pick', { bubbles: true, detail: it }));
    };
  }
  window.StudioRadar = { mount };
  document.querySelectorAll('.rd[data-radar]').forEach((el) => mount(el, { mode: el.dataset.radar }));
})();
