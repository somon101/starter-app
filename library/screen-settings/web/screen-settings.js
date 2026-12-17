// Экран настроек: <div class="sett" data-sett="0|1|2"></div> — 0 обычно, 1 открыто «Выйти?», 2 вышли. Нужен icons.js.
// Тумблер «Тёмная тема» меняет data-theme у <html>.
(() => {
  const ic = (n, s, c) => (window.sIcon ? sIcon(n, s, c) : '');
  function mount(el) {
    const v = +el.dataset.sett || 0;
    const s = { pause: true, dark: document.documentElement.dataset.theme !== 'light', sheet: v === 1, out: v === 2 };
    const tg = (k, on, l) => `<span class="tg${on ? ' tg--on' : ''}" role="switch" aria-checked="${on}" aria-label="${l}" data-a="${k}"></span>`;
    const row = (i, t, end) => `<button class="row"${end ? '' : ` data-a="go" data-t="${t}"`}><span class="ic">${ic(i, 20)}</span><span class="t">${t}</span>${end || `<span class="ch">${ic('chevron-right', 18)}</span>`}</button>`;
    const draw = () => {
      if (s.out) {
        el.innerHTML = '<div class="empty"><b>0</b><strong>Вы вышли из аккаунта</strong><span>Войдите снова, чтобы увидеть настройки.</span></div><div class="sett__sp"></div><button class="btn btn--primary btn--wide" data-a="in">Войти</button>';
        return;
      }
      el.innerHTML = `<div class="sett__hd"><button class="circ" aria-label="Назад" title="Назад" data-a="back">${ic('chevron-left', 20)}</button><b>Настройки</b><span></span></div>
        <button class="sett__me" data-a="go" data-t="Профиль"><span class="avatar">БР</span><span class="row__main"><b>Будиарти Рамлан</b><small>@budiarti12</small></span><span class="ch">${ic('chevron-right', 18)}</span></button>
        <div class="grp">${row('bell', 'Пауза уведомлений', tg('pause', s.pause, 'Пауза уведомлений'))}${row('settings', 'Общие настройки')}</div>
        <div class="grp">${row('moon', 'Тёмная тема', tg('dark', s.dark, 'Тёмная тема'))}${row('globe', 'Язык')}${row('user', 'Контакты')}</div>
        <div class="grp">${row('help', 'Вопросы и ответы')}${row('file', 'Условия использования')}${row('shield', 'Конфиденциальность')}</div>
        <div class="sett__sp"></div>
        <button class="btn btn--danger btn--wide" data-a="out">${ic('logout', 20)}Выйти</button>` +
        (s.sheet ? '<div class="sheet-bg" data-a="close"></div><div class="sheet"><h3>Выйти из аккаунта?</h3><p>Данные на телефоне останутся, войти можно в любой момент.</p><button class="btn btn--danger btn--wide" data-a="bye">Выйти</button><button class="btn btn--secondary btn--wide" data-a="close">Отмена</button></div>' : '');
    };
    el.addEventListener('click', (e) => {
      const b = e.target.closest('[data-a]');
      if (!b) return;
      const a = b.dataset.a;
      if (a === 'pause') s.pause = !s.pause;
      else if (a === 'dark') { s.dark = !s.dark; document.documentElement.dataset.theme = s.dark ? 'dark' : 'light'; }
      else if (a === 'out') s.sheet = true;
      else if (a === 'close') s.sheet = false;
      else if (a === 'bye') { s.sheet = false; s.out = true; }
      else if (a === 'in') s.out = false;
      else return;
      e.stopPropagation(); // toggle.js не переключает тумблер второй раз: он рисуется заново
      draw();
    });
    draw();
  }
  const go = () => document.querySelectorAll('.sett[data-sett]').forEach((x) => { if (!x.dataset.on) { x.dataset.on = 1; mount(x); } });
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', go); else go();
})();
