// Панель фильтров: кнопка «Фильтры» с числом выбранного, поиск по полям, вход в поле со значениями.
// Сам находит <div class="fw" data-filters="list|search|empty|values">. Свои поля: StudioFilters.mount(el, {fields}).
// Событие "change" на .fw: detail = {id: [номера выбранных значений]}.
(() => {
  const I = (d, x = '') => `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"${x}>${d}</svg>`;
  const IC = {
    filter: '<path d="M4 7h16M7 12h10M10 17h4"/>',
    close: '<path d="M6 6l12 12M18 6L6 18"/>',
    back: '<path d="M15 6l-6 6 6 6"/>',
    search: '<circle cx="11" cy="11" r="6"/><path d="M20 20l-4.5-4.5"/>',
    chev: '<path d="M9 6l6 6-6 6"/>',
    check: '<path d="M5 12.5l4.5 4.5L19 7.5"/>',
    name: '<rect x="5" y="3" width="14" height="18" rx="2"/><circle cx="12" cy="10" r="2.5"/><path d="M8.5 17c.6-1.8 2-2.8 3.5-2.8s2.9 1 3.5 2.8M3 8h2M3 12h2M3 16h2"/>',
    mail: '<circle cx="12" cy="12" r="4"/><path d="M16 12v1.5a2.5 2.5 0 0 0 5 0V12a9 9 0 1 0-3.5 7.1"/>',
    status: '<path d="M12 3v3M12 18v3M3 12h3M18 12h3M5.6 5.6l2.1 2.1M16.3 16.3l2.1 2.1M5.6 18.4l2.1-2.1M16.3 7.7l2.1-2.1"/>',
    desc: '<rect x="3" y="5" width="18" height="14" rx="2"/><circle cx="8.5" cy="11" r="1.8"/><path d="M6 16c.5-1.2 1.4-1.8 2.5-1.8s2 .6 2.5 1.8M14 10h4M14 14h4"/>',
    company: '<path d="M4 21V4h10v17M14 9h6v12M2 21h20M7 8h1M10 8h1M7 12h1M10 12h1M7 16h1M10 16h1M17 13h1M17 17h1"/>',
    job: '<path d="M4 8V6a2 2 0 0 1 2-2h2M16 4h2a2 2 0 0 1 2 2v2M20 16v2a2 2 0 0 1-2 2h-2M8 20H6a2 2 0 0 1-2-2v-2"/><circle cx="12" cy="10" r="2.5"/><path d="M8 17c.8-1.8 2.3-2.6 4-2.6s3.2.8 4 2.6"/>',
    phone: '<path d="M5 4h3l2 5-2.5 1.5a11 11 0 0 0 5 5L14 13l5 2v3a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2"/>',
  };
  const DEMO = () => [
    { id: 'name', t: 'Имя', v: ['Есть', 'Нет'], on: [] },
    { id: 'mail', t: 'Почта', v: ['gmail.com', 'mail.ru', 'yandex.ru', 'Рабочая почта компании'], on: [0, 3] },
    { id: 'status', t: 'Статус', v: ['Активен', 'Приглашён', 'Заблокирован'], on: [0] },
    { id: 'desc', t: 'Описание', v: ['Заполнено', 'Пусто'], on: [] },
    { id: 'company', t: 'Компания', v: ['Сомон Групп', 'ТаджикЭйр', 'Алиф Банк', 'Душанбе Сити', 'Дом печати'], on: [0, 1, 2] },
    { id: 'job', t: 'Должность', v: ['Дизайнер', 'Разработчик', 'Менеджер проектов', 'Аналитик', 'Руководитель отдела продаж и работы с ключевыми клиентами', 'Стажёр'], on: [0, 1, 2, 3, 4] },
    { id: 'phone', t: 'Номер телефона', v: ['Есть', 'Нет'], on: [] },
  ];
  const PRESET = { list: {}, search: { q: 'ком' }, empty: { q: 'возраст' }, values: { lv: 'company' } };
  const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);

  function mount(root, opt = {}) {
    const pre = PRESET[opt.preset] || {};
    const st = { open: opt.open !== false, q: pre.q || '', lv: pre.lv || null, d: opt.fields || DEMO(), dir: '' };
    root.innerHTML = '<button class="fbtn" aria-expanded="true"></button><div class="fp" role="dialog" aria-label="Фильтры"></div>';
    const btn = root.querySelector('.fbtn'), fp = root.querySelector('.fp');
    const total = () => st.d.reduce((a, x) => a + x.on.length, 0);
    const fire = () => root.dispatchEvent(new CustomEvent('change', { detail: Object.fromEntries(st.d.map((x) => [x.id, x.on])), bubbles: true }));
    const drawBtn = () => { const n = total(); btn.innerHTML = I(IC.filter) + 'Фильтры' + (n ? `<em>${n}</em>` : ''); btn.setAttribute('aria-expanded', st.open); };
    const draw = () => {
      drawBtn(); fp.hidden = !st.open; if (!st.open) return;
      const a = st.d.find((x) => x.id === st.lv);
      if (a) {
        fp.innerHTML = `<div class="fp__hd"><button class="fp__ic fp__back" data-act="back" aria-label="Назад">${I(IC.back)}</button><b>${esc(a.t)}</b><button class="fp__ic" data-act="close" aria-label="Закрыть">${I(IC.close)}</button></div>
        <div class="fp__bd fp__lv ${st.dir}"><div class="fp__ls">${a.v.map((v, i) => `<button class="fp__it${a.on.includes(i) ? ' on' : ''}" data-v="${i}" role="checkbox" aria-checked="${a.on.includes(i)}"><i class="fp__ck">${I(IC.check, ' stroke-width="2.4"')}</i><span>${esc(v)}</span></button>`).join('')}</div></div>
        <div class="fp__ft"><span>Выбрано: ${a.on.length} из ${a.v.length}</span><button data-act="reset">Сбросить</button></div>`;
      } else {
        const q = st.q.trim().toLowerCase(), rows = st.d.filter((x) => !q || x.t.toLowerCase().includes(q));
        fp.innerHTML = `<div class="fp__hd"><b>Фильтры</b><button class="fp__ic" data-act="close" aria-label="Закрыть">${I(IC.close)}</button></div>
        <div class="fp__bd fp__lv ${st.dir}"><label class="fp__srch"><input placeholder="Поиск по полям" value="${esc(st.q)}" aria-label="Поиск по полям">${I(IC.search)}</label>
        ${rows.length ? `<div class="fp__lbl">Поля пользователя</div><div class="fp__ls">${rows.map((x) => `<button class="fp__it" data-a="${x.id}">${I(IC[x.id] || IC.desc)}<span>${esc(x.t)}</span>${x.on.length ? `<mark>${x.on.length}</mark>` : ''}${I(IC.chev, ' class="chev"')}</button>`).join('')}</div>`
          : '<div class="fp__empty"><b>0</b><p>Таких полей нет. Проверьте слово или очистите поиск.</p><button class="fp__clr" data-act="clear">Очистить поиск</button></div>'}</div>`;
        const inp = fp.querySelector('input');
        inp.addEventListener('input', () => { st.q = inp.value; st.dir = ''; const pos = inp.selectionStart; draw(); const n = fp.querySelector('input'); n.focus(); n.setSelectionRange(pos, pos); });
      }
      st.dir = '';
    };
    btn.addEventListener('click', () => { st.open = !st.open; st.lv = null; draw(); });
    fp.addEventListener('click', (e) => {
      const b = e.target.closest('button'); if (!b) return; const act = b.dataset.act;
      if (act === 'close') { st.open = false; draw(); btn.focus(); return; }
      if (act === 'back') { st.lv = null; st.dir = 'back'; draw(); return; }
      if (act === 'clear') { st.q = ''; draw(); fp.querySelector('input').focus(); return; }
      if (act === 'reset') { st.d.find((x) => x.id === st.lv).on = []; draw(); fire(); return; }
      if (b.dataset.a) { st.lv = b.dataset.a; draw(); return; }
      if (b.dataset.v != null) {
        const a = st.d.find((x) => x.id === st.lv), i = +b.dataset.v;
        a.on = a.on.includes(i) ? a.on.filter((x) => x !== i) : [...a.on, i];
        b.classList.toggle('on'); b.setAttribute('aria-checked', a.on.includes(i));
        fp.querySelector('.fp__ft span').textContent = `Выбрано: ${a.on.length} из ${a.v.length}`; drawBtn(); fire();
      }
    });
    root.addEventListener('keydown', (e) => { if (e.key === 'Escape' && st.open) { st.open = false; draw(); btn.focus(); } });
    draw();
  }
  window.StudioFilters = { mount };
  document.querySelectorAll('.fw[data-filters]').forEach((el) => mount(el, { preset: el.dataset.filters }));
})();
