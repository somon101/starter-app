// Оболочка приложения. Разметка:
// <div class="shell" data-title="STUDIO" data-dock="starter-app · main|app-starter · main">
//   <button data-nav="grid" title="Компоненты" class="on"></button> … <i data-gap></i> … <button data-nav="gear" title="Настройки"></button>
//   <main>содержимое</main>
// </div>
// data-title — шапка окна (без него шапки нет). data-dock — плашка снизу, варианты через «|».
// data-add — кнопка «+» справа сверху. data-dot на пункте — жёлтая точка «есть новое».
// События: nav (detail: {label}), dock (detail: {value}), add.
(function () {
  const sv = (d, w = 2) => `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round">${d}</svg>`;
  const IC = {
    grid: sv('<rect x="3" y="3" width="7" height="7" rx="2"/><rect x="14" y="3" width="7" height="7" rx="2"/><rect x="3" y="14" width="7" height="7" rx="2"/><rect x="14" y="14" width="7" height="7" rx="2"/>'),
    layout: sv('<rect x="3" y="4" width="18" height="16" rx="3"/><path d="M3 9h18M9 9v11"/>'),
    folder: sv('<path d="M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2Z"/>'),
    shield: sv('<path d="M12 3 4 6v6c0 5 3.5 8 8 9 4.5-1 8-4 8-9V6Z"/>'),
    gear: sv('<path d="M12 2 20.5 7v10L12 22l-8.5-5V7Z"/><circle cx="12" cy="12" r="3"/>'),
    plug: sv('<path d="m19 5-3 3M5 19l3-3M9 7l8 8M7.5 9.5 6 11a4 4 0 0 0 0 5.7l1.3 1.3a4 4 0 0 0 5.7 0l1.5-1.5M16.5 14.5 18 13a4 4 0 0 0 0-5.7L16.7 6a4 4 0 0 0-5.7 0L9.5 7.5"/>'),
    term: sv('<rect x="3" y="4" width="18" height="16" rx="3"/><path d="m7 10 3 2-3 2M12 15h5"/>'),
    info: sv('<circle cx="12" cy="12" r="9"/><path d="M12 16v-5M12 8h.01"/>'),
    branch: sv('<circle cx="6" cy="5" r="2"/><circle cx="6" cy="19" r="2"/><circle cx="18" cy="8" r="2"/><path d="M6 7v10M18 10c0 4-6 3-11 7"/>'),
    cloud: sv('<path d="M7 18a5 5 0 1 1 1-9.9A6 6 0 0 1 19.5 10 4 4 0 0 1 18 18Z"/>'),
    plus: sv('<path d="M12 5v14M5 12h14"/>', 2.2),
    up: sv('<path d="m6 15 6-6 6 6"/>', 2.4),
    min: sv('<path d="M5 12h14"/>'),
    x: sv('<path d="M6 6l12 12M18 6 6 18"/>')
  };
  const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  function mount(el) {
    if (el.dataset.ready) return; el.dataset.ready = '1';
    const items = [...el.children].filter((c) => c.matches('[data-nav],[data-gap]'));
    const main = el.querySelector(':scope > main') || document.createElement('main');
    const title = el.dataset.title;
    const dock = el.dataset.dock ? el.dataset.dock.split('|') : null;
    const rail = document.createElement('nav'); rail.className = 'shell__rail';
    items.forEach((b) => {
      if (b.matches('[data-gap]')) { rail.append(b); return; }
      const label = b.title || b.getAttribute('aria-label') || '';
      b.removeAttribute('title'); b.type = 'button'; b.classList.add('shell__nv'); b.setAttribute('aria-label', label);
      b.innerHTML = (IC[b.dataset.nav] || IC.grid) + `<span class="shell__tip">${esc(label)}</span>`;
      rail.append(b);
    });
    main.classList.add('shell__main');
    const on = () => rail.querySelector('.shell__nv.on') || rail.querySelector('.shell__nv');
    if (!main.querySelector('.shell__head')) {
      main.insertAdjacentHTML('afterbegin', `<div class="shell__head"><h1></h1>${el.hasAttribute('data-add') ? `<button class="shell__add" type="button" aria-label="Добавить" title="Добавить">${IC.plus}</button>` : ''}</div>`);
    }
    const h1 = main.querySelector('.shell__head h1');
    const setHead = () => { const b = on(); if (b) { b.classList.add('on'); h1.textContent = b.getAttribute('aria-label'); } };
    el.innerHTML = '';
    if (title) el.insertAdjacentHTML('beforeend', `<div class="shell__bar"><span class="shell__dots"><i></i><i></i><i></i></span>${esc(title)}<span class="shell__sp"></span><button class="shell__wc" type="button" aria-label="Свернуть">${IC.min}</button><button class="shell__wc" type="button" aria-label="Закрыть">${IC.x}</button></div>`);
    else el.classList.add('shell--bare');
    const app = document.createElement('div'); app.className = 'shell__app';
    app.append(rail, main); el.append(app);
    setHead();
    rail.addEventListener('click', (e) => {
      const b = e.target.closest('.shell__nv'); if (!b) return;
      rail.querySelectorAll('.shell__nv').forEach((x) => x.classList.toggle('on', x === b));
      setHead(); el.dispatchEvent(new CustomEvent('nav', { detail: { label: b.getAttribute('aria-label') } }));
    });
    const add = main.querySelector('.shell__add');
    if (add) add.onclick = () => { el.dispatchEvent(new Event('add')); if (window.toast) window.toast('Новый элемент'); };
    if (dock) {
      let cur = 0;
      const d = document.createElement('div'); d.className = 'shell__dock';
      const draw = () => {
        d.innerHTML = `<div class="shell__pop">${dock.map((v, i) => `<button type="button" data-i="${i}" class="${i === cur ? 'on' : ''}">${IC.branch}${esc(v)}</button>`).join('')}</div>
          <button class="shell__src" type="button">${IC.branch}${esc(dock[cur])}<span class="shell__ch">${IC.up}</span></button>`;
      };
      draw(); app.append(d);
      d.addEventListener('click', (e) => {
        const it = e.target.closest('[data-i]');
        if (it) { cur = +it.dataset.i; draw(); d.classList.remove('open'); el.dispatchEvent(new CustomEvent('dock', { detail: { value: dock[cur] } })); return; }
        if (e.target.closest('.shell__src')) d.classList.toggle('open');
      });
      document.addEventListener('click', (e) => { if (!d.contains(e.target)) d.classList.remove('open'); });
    }
  }
  const all = () => document.querySelectorAll('.shell').forEach(mount);
  window.appShell = all;
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', all); else all();
})();
