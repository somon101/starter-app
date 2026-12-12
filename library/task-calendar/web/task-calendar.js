// Календарь задач: месяц со стрелками, процент выполненного, в дни задач — значок и точка (бирюзовая — выполнено, жёлтая — запланировано).
// Сам находит <div class="ct" data-tasks="month|day|empty">. Свои задачи: StudioTaskCal.mount(el, {today: new Date(), tasks(y, m) → {день: [значок, название, '--цвет']}}).
(() => {
  const L = (d) => `<svg viewBox="0 0 24 24" aria-hidden="true">${d}</svg>`;
  const TI = {
    pen: L('<path d="M4 20l4-1 11-11-3-3L5 16zM14 7l3 3"/>'),
    code: L('<path d="M8 7l-5 5 5 5M16 7l5 5-5 5M13.5 5l-3 14"/>'),
    doc: L('<path d="M6 3h8l4 4v14H6zM14 3v4h4M9 12h6M9 16h6"/>'),
    chart: L('<path d="M4 20V10M10 20V4M16 20v-7M21 20H3"/>'),
    chat: L('<path d="M4 5h16v11H9l-5 4z"/>'),
  };
  const TK = { 2: ['pen', 'Иконки для меню', '--pink'], 7: ['code', 'Вёрстка формы', '--blue'], 13: ['pen', 'Макет профиля', '--plan'], 16: ['chart', 'Отчёт за неделю', '--blue'], 22: ['doc', 'Текст для рассылки', '--orange'], 26: ['pen', 'Баннер', '--pink'], 29: ['chat', 'Созвон с клиентом', '--orange'] };
  const MN = ['Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь', 'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь'];
  const MG = ['января', 'февраля', 'марта', 'апреля', 'мая', 'июня', 'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря'];
  const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
  // пример: те же задачи, сдвинутые по месяцам
  const demo = (y, m) => Object.fromEntries(Object.entries(TK).map(([d, v]) => [+d - ((m * 3) % 4), v]).filter(([d]) => d > 0 && d <= new Date(y, m + 1, 0).getDate()));

  function mount(root, opt = {}) {
    const T0 = opt.today || new Date(2026, 11, 12);
    const tasks = opt.preset === 'empty' ? () => ({}) : opt.tasks || demo;
    let y = T0.getFullYear(), m = T0.getMonth(), sel = opt.preset === 'day' ? 15 : null, dx = 0;
    root.classList.add('ct');
    const draw = () => {
      const tk = tasks(y, m), days = new Date(y, m + 1, 0).getDate(), st = (new Date(y, m, 1).getDay() + 6) % 7, prev = new Date(y, m, 0).getDate();
      const isDone = (d) => new Date(y, m, d) <= T0;
      const ks = Object.keys(tk).map(Number), done = ks.filter(isDone).length, pc = ks.length ? Math.round((done / ks.length) * 100) : 0;
      const cells = [];
      for (let i = 0; i < st; i++) cells.push(`<span class="ct__d out">${prev - st + 1 + i}</span>`);
      for (let d = 1; d <= days; d++) {
        const t = tk[d], now = y === T0.getFullYear() && m === T0.getMonth() && d === T0.getDate();
        cells.push(`<button class="ct__d${now ? ' now' : ''}${d === sel ? ' on' : ''}" data-d="${d}" ${t ? `title="${esc(t[1])}" style="--c:var(${t[2]});--s:var(${isDone(d) ? '--teal' : '--run'})"` : ''}>${t ? (TI[t[0]] || TI.doc) + '<i></i>' : ''}${d}</button>`);
      }
      let k = 1;
      while (cells.length % 7) cells.push(`<span class="ct__d out">${k++}</span>`);
      root.innerHTML = `<div class="ct__hd"><span class="ct__m">${MN[m]} <span>${y}</span></span><button class="ct__nv" data-n="-1" aria-label="Назад">${L('<path d="M15 6l-6 6 6 6"/>')}</button><button class="ct__nv" data-n="1" aria-label="Вперёд">${L('<path d="M9 6l6 6-6 6"/>')}</button>
        <div class="ct__pc" title="Задачи за месяц: выполнено ${pc}%"><span>Задачи за месяц</span><b>${pc}%</b></div></div>
        <div class="ct__g ct__fl" style="--dx:${dx}">${['ПН', 'ВТ', 'СР', 'ЧТ', 'ПТ', 'СБ', 'ВС'].map((w) => `<div class="ct__w">${w}</div>`).join('')}${cells.join('')}</div><div class="ct__info"></div>`;
      const info = root.querySelector('.ct__info');
      if (!ks.length) info.innerHTML = '<span class="em"><b>0 задач</b> в этом месяце. Добавьте задачу на нужный день</span>';
      else if (sel && tk[sel]) { const t = tk[sel], dn = isDone(sel); info.innerHTML = `<span class="ct__it"><b>${esc(t[1])}</b>${sel} ${MG[m]}</span><span class="st" style="--s:var(${dn ? '--teal' : '--run'})">${dn ? 'выполнено' : 'запланировано'}</span>`; }
      else if (sel) info.innerHTML = `<span class="em"><b>${sel} ${MG[m]}</b>: задач нет</span>`;
      else info.innerHTML = `<span class="em">Выполнено ${done} из ${ks.length}. Нажмите на день</span>`;
    };
    root.addEventListener('click', (e) => {
      const n = e.target.closest('.ct__nv');
      if (n) { dx = +n.dataset.n; m += dx; if (m < 0) { m = 11; y--; } if (m > 11) { m = 0; y++; } sel = null; return draw(); }
      const d = e.target.closest('button.ct__d');
      if (d) { dx = 0; sel = sel === +d.dataset.d ? null : +d.dataset.d; draw(); root.dispatchEvent(new CustomEvent('pick', { bubbles: true, detail: sel && new Date(y, m, sel) })); }
    });
    draw();
  }
  window.StudioTaskCal = { mount };
  document.querySelectorAll('.ct[data-tasks]').forEach((el) => mount(el, { preset: el.dataset.tasks }));
})();
