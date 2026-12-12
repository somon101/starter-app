// Календарь платежей: месяц сеткой, в дни списаний — значок сервиса и точка статуса. Нажатие на день — подробности снизу.
// Сам находит <div class="cl" data-pays="month|day|empty">. Свои данные: StudioPayCal.mount(el, {title, today, start, days, pays: {день: {k, n, c, sum}}}).
(() => {
  const L = (d) => `<svg viewBox="0 0 24 24" aria-hidden="true">${d}</svg>`;
  const SV = {
    ai: L('<path d="M12 3l1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8zM18.5 15.5l.7 1.8 1.8.7-1.8.7-.7 1.8-.7-1.8-1.8-.7 1.8-.7z"/>'),
    pen: L('<circle cx="12" cy="12" r="9"/><path d="M4.5 9c4 1 8 .2 12-3M6 18.5c2.5-5 6.5-8 12.5-8.5M10 3.3c2.5 4.5 3.5 10 2.5 17.5"/>'),
    film: L('<rect x="4" y="4" width="16" height="16" rx="2.5"/><path d="M8 4v16M16 4v16M4 9h4M4 15h4M16 9h4M16 15h4"/>'),
    boat: L('<path d="M3 17h18l-2.5 3h-13zM12 4v13M12 4l6 11h-6M12 7l-5 8h5"/>'),
    tv: L('<rect x="3" y="5" width="18" height="12" rx="2.5"/><path d="M8 21h8M12 17v4"/>'),
    music: L('<circle cx="12" cy="12" r="9"/><path d="M7.5 9.5c3-1 6-.8 9 .6M8 12.6c2.5-.7 5-.5 7.5.6M8.6 15.5c2-.5 4-.3 6 .5"/>'),
    cloud: L('<path d="M7 18a4.5 4.5 0 0 1-.6-9A6 6 0 0 1 18 8.5a4.8 4.8 0 0 1-.5 9.5z"/>'),
  };
  const PAY = {
    3: { k: 'ai', n: 'ИИ-помощник', c: '--ink', sum: '20 $' }, 12: { k: 'pen', n: 'Сервис для дизайна', c: '--pink', sum: '12 $' },
    15: { k: 'film', n: 'Кино онлайн', c: '--orange', sum: '15,49 $' }, 16: { k: 'boat', n: 'Генерация картинок', c: '--ink', sum: '10 $' },
    20: { k: 'tv', n: 'Телевидение', c: '--ink', sum: '9,99 $' }, 25: { k: 'music', n: 'Музыка', c: '--ok', sum: '10,99 $' },
    28: { k: 'cloud', n: 'Облачное хранилище', c: '--plan', sum: '2,99 $' },
  };
  const ST = { ok: ['--ok', 'оплачено'], bad: ['--bad', 'оплата не прошла'], run: ['--run', 'скоро списание'] };
  const WD = ['ПН', 'ВТ', 'СР', 'ЧТ', 'ПТ', 'СБ', 'ВС'];
  const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
  const word = (n) => { const a = n % 10, b = n % 100; return a === 1 && b !== 11 ? 'платёж' : a >= 2 && a <= 4 && (b < 12 || b > 14) ? 'платежа' : 'платежей'; };

  function mount(el, opt = {}) {
    // по умолчанию — декабрь 2026, сегодня 12-е, 1-е — вторник
    const o = { title: 'Декабрь 2026', month: 'декабря', today: 12, start: 1, days: 31, total: '81,45 $', pays: PAY, ...opt };
    const pay = opt.preset === 'empty' ? {} : o.pays;
    const stOf = o.status || ((d) => (d < o.today ? 'ok' : d === o.today ? 'bad' : 'run'));
    const n = Object.keys(pay).length;
    const next = Object.keys(pay).map(Number).filter((d) => d > o.today).sort((a, b) => a - b)[0];
    let sel = opt.preset === 'day' ? next || null : null;
    const wnow = (o.start + o.today - 1) % 7;
    el.classList.add('cl');
    el.innerHTML = `<div class="cl__hd"><b>${esc(o.title)}</b><span>${n ? `${n} ${word(n)} · ${esc(o.total)}` : '0 платежей'}</span></div>
    <div class="cl__g">${WD.map((w, i) => `<div class="cl__w${i === wnow ? ' now' : ''}">${w}</div>`).join('')}
    ${'<span class="cl__x"></span>'.repeat(o.start)}${Array.from({ length: o.days }, (_, i) => {
      const d = i + 1, p = pay[d];
      return `<button class="cl__d${p ? ' pay' : ''}${d === o.today ? ' now' : ''}" data-d="${d}" ${p ? `aria-label="${d}: ${esc(p.n)}" title="${esc(p.n)}"` : 'tabindex="-1"'} style="${p ? `--c:var(${p.c});--s:var(${ST[stOf(d)][0]})` : ''}">${p ? (SV[p.k] || SV.cloud) + '<i></i>' : ''}${d}</button>`;
    }).join('')}</div>
    <div class="cl__info"></div>
    <div class="cl__lg">${n ? Object.values(ST).map(([v, t]) => `<span class="cl__st" style="--s:var(${v})">${t}</span>`).join('') : ''}</div>`;
    const info = el.querySelector('.cl__info');
    const show = () => {
      el.querySelectorAll('.cl__d').forEach((b) => b.classList.toggle('on', +b.dataset.d === sel));
      if (!n) { info.innerHTML = '<div class="cl__em"><b>0 платежей</b>Добавьте подписку, и день списания появится в календаре</div>'; return; }
      if (!sel) { info.innerHTML = `<div class="cl__em"><b>${next ? `Ближайшее списание — ${next} ${esc(o.month)}` : 'В этом месяце списаний больше нет'}</b>Нажмите на день со значком, чтобы увидеть подробности</div>`; return; }
      const p = pay[sel], [v, t] = ST[stOf(sel)];
      info.innerHTML = `<span class="cl__ic" style="--c:var(${p.c})">${SV[p.k] || SV.cloud}</span><div class="cl__tx"><b>${esc(p.n)}</b><span>${sel} ${esc(o.month)} · <span class="cl__st" style="--s:var(${v})">${t}</span></span></div><span class="cl__sum">${esc(p.sum)}</span>`;
    };
    el.querySelector('.cl__g').addEventListener('click', (e) => {
      const b = e.target.closest('.cl__d.pay'); if (!b) return;
      const d = +b.dataset.d; sel = sel === d ? null : d; show();
      el.dispatchEvent(new CustomEvent('pick', { bubbles: true, detail: sel }));
    });
    show();
  }
  window.StudioPayCal = { mount };
  document.querySelectorAll('.cl[data-pays]').forEach((el) => mount(el, { preset: el.dataset.pays }));
})();
