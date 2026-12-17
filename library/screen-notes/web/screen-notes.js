// Экран «Задачи и заметки»: <div class="scr" data-notes="tasks|notes|lists|empty"></div>. Всё нажимается.
// Нужны icons.js и js компонентов header-search и lists-sheet.
(() => {
  const ic = (n, s, c) => window.sIcon ? sIcon(n, s, c) : '';
  const esc = (s) => s.replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const ADD = '<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg>';
  const CK = '<span class="ck"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12l5 5 9-10"/></svg></span>';
  const LISTS = [['me', 'Личное', 'user'], ['work', 'Работа', 'briefcase'], ['des', 'Дизайн', 'palette'], ['uni', 'Учёба', 'graduation'], ['tags', 'Теги', 'hash'], ['del', 'Удалённые', 'trash']];
  const TASKS = () => [{ t: 'Выпустить концепт', d: 1 }, { t: 'Перезвонить маме', call: 1 }, { t: 'Купить обратные билеты' }, { t: 'Нарисовать подвесную лампу' }, { t: 'Купить шпинат' }, { t: 'Купить хлеб' }, { t: 'Забрать машину' }];
  const NOTES = () => [
    { t: 'Концепт приложения', p: 'Спасибо, что посмотрели', d: 'Сегодня 9:41', l: 'des' },
    { t: 'Работа', p: 'Презентация для клиента', d: 'Сегодня 9:01', l: 'work' },
    { t: 'Поездка на выставку', p: 'Билеты и отель', d: 'Вчера 10:27', l: 'work' },
    { t: 'Пароли', d: 'Вторник 13:26', lock: 1, l: 'me' },
    { t: 'Мы', p: 'Проекты: сайт, приложение', d: 'Понедельник 18:45', img: 'us.', l: 'des' },
    { t: 'Курсовая', p: 'Глава 2, источники', d: '12 декабря', l: 'uni' }];

  function mount(scr) {
    const start = scr.dataset.notes || 'tasks';
    const s = { tab: start === 'notes' || start === 'lists' ? 'notes' : 'tasks', tasks: start === 'empty' ? [] : TASKS(), notes: NOTES(), list: '', q: '' };
    const note = (n) => `<button class="nt${n.lock ? ' nt--lock' : ''}"><span class="nt__m"><b>${n.lock ? 'Заметка закрыта' : esc(n.t)}</b>${n.p && !n.lock ? `<span>${esc(n.p)}</span>` : ''}<small>${n.d}</small></span>${n.lock ? `<span class="nt__lock" title="Закрыта">${ic('lock', 18)}</span>` : ''}${n.img ? `<span class="nt__img">${n.img}</span>` : ''}</button>`;
    const notesList = () => {
      const q = s.q.trim().toLowerCase();
      const list = s.notes.filter((n) => (!s.list || n.l === s.list) && (!q || (n.t + ' ' + (n.p || '')).toLowerCase().includes(q) && !n.lock));
      return list.length ? list.map(note).join('')
        : `<div class="empty"><b>0</b><strong>${q ? 'Ничего не нашлось' : 'Заметок нет'}</strong><span>${q ? 'Попробуйте другое слово.' : 'Нажмите «+ Заметка» вверху справа.'}</span></div>`;
    };
    const draw = () => {
      let h = '';
      if (s.tab === 'tasks') {
        h += `<div class="top"><b>Задачи</b><button class="btn btn--add" data-a="add">${ADD}Задача</button></div>`;
        h += s.tasks.length ? '<div class="lst">' + s.tasks.map((t, i) => `<button class="row row--card${t.d ? ' done' : ''}" data-a="tick" data-i="${i}">${CK}<span class="t">${esc(t.t)}</span>${t.call ? `<span class="ic" title="Звонок">${ic('call', 18)}</span>` : ''}</button>`).join('') + '</div>'
          : '<div class="empty"><b>0</b><strong>Задач пока нет</strong><span>Нажмите «+ Задача» вверху справа, чтобы добавить первую.</span></div>';
      } else {
        const L = LISTS.find((x) => x[0] === s.list);
        h += `<div class="hs"><div class="top"><b>${L ? L[1] : 'Заметки'}</b><span class="top__end"><button class="hs__b" title="Поиск" aria-label="Поиск"><i class="sicon" data-icon="search" data-size="20"></i></button><button class="btn btn--add" data-a="add">${ADD}Заметка</button></span></div><label class="field" hidden><input placeholder="Найти в заметках"></label></div>`;
        h += `<div class="lst" data-nl>${notesList()}</div>`;
      }
      const nav = [['tasks', 'check-circle', 'Задачи'], ['notes', 'file', 'Заметки'], ['lists', 'menu', 'Списки']];
      h += '<nav class="bnav scr__nav">' + nav.map(([k, i, n]) => `<button class="${s.tab === k ? 'bnav--on' : ''}" data-a="nav" data-v="${k}" aria-label="${n}" title="${n}">${ic(i, 22)}</button>`).join('') + '</nav>';
      scr.innerHTML = h;
      s.q = '';
      if (window.sIconDraw) sIconDraw(scr);
    };
    // подсветка нижнего меню по открытому экрану (bottom-nav.js сам подсвечивает нажатый пункт)
    const mark = () => scr.querySelectorAll('.bnav button').forEach((x) => x.classList.toggle('bnav--on', x.dataset.v === s.tab));
    const close = () => { scr.querySelectorAll('.ls, .ls-bg, .sheet, .sheet-bg').forEach((x) => x.remove()); mark(); };
    const lists = () => {
      const cnt = (k) => s.notes.filter((n) => n.l === k).length;
      const row = (k, n, i, c) => `<button class="row" data-id="${k}"><span class="ic">${ic(i, 22, true)}</span><span class="t">${n}</span><span class="n">${c}</span><span class="on">${s.list === k ? ic('check', 18) : ''}</span></button>`;
      scr.insertAdjacentHTML('beforeend', '<div class="ls-bg"></div><div class="ls"><h3>Списки</h3><div class="grp">' + row('', 'Все заметки', 'folders', s.notes.length) + LISTS.map(([k, n, i]) => row(k, n, i, cnt(k))).join('') + '</div></div>');
      scr.querySelector('.ls-bg').onclick = close;
    };
    const ask = () => {
      const w = s.tab === 'tasks';
      scr.insertAdjacentHTML('beforeend', `<div class="sheet-bg"></div><form class="sheet"><h3>Новая ${w ? 'задача' : 'заметка'}</h3><label class="field"><span>${w ? 'Что нужно сделать' : 'Название'}</span><input placeholder="${w ? 'Например, купить хлеб' : 'Например, идеи'}"></label><button class="btn btn--primary btn--wide">Добавить</button></form>`);
      const f = scr.querySelector('.sheet'), inp = f.querySelector('input');
      scr.querySelector('.sheet-bg').onclick = close;
      f.onsubmit = (e) => {
        e.preventDefault();
        const v = inp.value.trim();
        if (!v) return inp.focus({ preventScroll: true });
        if (w) s.tasks.unshift({ t: v }); else s.notes.unshift({ t: v, d: 'Сейчас', l: s.list || 'me' });
        close(); draw();
      };
      inp.focus({ preventScroll: true });
    };
    scr.addEventListener('click', (e) => {
      const b = e.target.closest('[data-a]');
      if (!b) return;
      const a = b.dataset.a;
      if (a === 'tick') { const t = s.tasks[+b.dataset.i]; t.d = !t.d; b.classList.toggle('done', !!t.d); }
      else if (a === 'add') ask();
      else if (a === 'nav') { if (b.dataset.v === 'lists') lists(); else { s.tab = b.dataset.v; draw(); } }
    });
    scr.addEventListener('hs-query', (e) => { s.q = e.detail; scr.querySelector('[data-nl]').innerHTML = notesList(); });
    scr.addEventListener('ls-pick', (e) => { s.list = e.detail; s.tab = 'notes'; close(); draw(); });
    draw();
    if (start === 'lists') { lists(); scr.querySelectorAll('.bnav button').forEach((x) => x.classList.toggle('bnav--on', x.dataset.v === 'lists')); }
  }
  const go = () => document.querySelectorAll('.scr[data-notes]').forEach((x) => { if (!x.dataset.on) { x.dataset.on = 1; mount(x); } });
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', go); else go();
})();
