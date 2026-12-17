// Экран разрешений: <div class="pm" data-perm="0|1|2"></div> — 0 ничего не дано, 1 галерея, 2 всё. Нужен icons.js.
(() => {
  const ic = (n, s, c) => (window.sIcon ? sIcon(n, s, c) : '');
  function mount(el) {
    const st = +el.dataset.perm || 0;
    const s = { g: st >= 1, n: st >= 2, sheet: false };
    const row = (k, on, icon, title, text) => `<button class="pm__row${on ? ' on' : ''}" data-a="${k}"><span class="pm__ic">${ic(icon, 26, true)}</span><span class="pm__m"><b>${title}</b><span>${text}</span></span><span class="pm__st" title="${on ? 'Разрешено' : 'Не разрешено'}">${ic(on ? 'check-circle' : 'chevron-right', 20)}</span></button>`;
    const draw = () => {
      el.innerHTML = `<div class="pm__hero"><span class="sh">${ic('shield', 54)}<i>${ic('lock', 20)}</i></span></div>
        <h2>Разрешите доступ, чтобы навести порядок в фото</h2>
        ${row('g', s.g, 'photos', 'Доступ к галерее', 'Чтобы разбирать и чистить фото')}
        ${row('n', s.n, 'bell', 'Уведомления', 'Напомним разобрать галерею')}
        <div class="pm__sp"></div>
        <button class="pm__row pm__note" data-a="info"><span class="pm__ic">${ic('lock', 20)}</span><span class="pm__m"><span>Фото и видео остаются на телефоне и никуда не загружаются</span></span><span class="pm__st">${ic('chevron-right', 18)}</span></button>
        <button class="btn btn--primary btn--wide" data-a="go">${s.g && s.n ? 'Начать' : 'Продолжить'}</button>` +
        (s.sheet ? '<div class="sheet-bg" data-a="close"></div><div class="sheet"><h3>Фото остаются у вас</h3><p>Приложение работает только на телефоне. Фото и видео никуда не отправляются, без интернета всё работает так же.</p><button class="btn btn--secondary btn--wide" data-a="close">Понятно</button></div>' : '');
    };
    el.addEventListener('click', (e) => {
      const b = e.target.closest('[data-a]');
      if (!b) return;
      const a = b.dataset.a;
      if (a === 'g') s.g = !s.g; else if (a === 'n') s.n = !s.n; else if (a === 'info') s.sheet = true; else if (a === 'close') s.sheet = false;
      else if (a === 'go') { if (!s.g) s.g = true; else if (!s.n) s.n = true; }
      draw();
    });
    draw();
  }
  const go = () => document.querySelectorAll('.pm[data-perm]').forEach((x) => { if (!x.dataset.on) { x.dataset.on = 1; mount(x); } });
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', go); else go();
})();
