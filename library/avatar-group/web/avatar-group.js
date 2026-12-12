// Группа аватаров: капсула с перекрывающимися кружками-инициалами, значок голосовой комнаты в углу и «+N» со стрелкой.
// «+N» раскрывает всех, стрелка вверх сворачивает. Наведение на кружок — имя.
// Сам находит <div class="agw" data-avatars="shut|open|few">. Свои люди: StudioAvatars.mount(el, {people: [['Имя Фамилия', '--цвет1', '--цвет2']], visible: 4}).
(() => {
  const L = (d) => `<svg viewBox="0 0 24 24" aria-hidden="true">${d}</svg>`;
  const PPL = [['Амир Саидов', '--brand', '--pink'], ['Дилшод Каримов', '--orange', '--run'], ['Мадина Рахимова', '--teal', '--blue'], ['Фарход Назаров', '--indigo', '--plan'], ['Сардор Юсупов', '--pink', '--orange'], ['Зарина Алиева', '--ok', '--teal'], ['Рустам Шарипов', '--blue', '--cyan']];
  const ini = (n) => n.split(' ').filter(Boolean).map((w) => w[0]).slice(0, 2).join('');
  const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
  const word = (n) => { const a = n % 10, b = n % 100; return a === 1 && b !== 11 ? 'участник' : a >= 2 && a <= 4 && (b < 12 || b > 14) ? 'участника' : 'участников'; };

  function mount(root, opt = {}) {
    const all = opt.people || PPL;
    const list = opt.preset === 'few' ? all.slice(0, 2) : all;
    const vis = opt.visible || 4;
    let open = opt.preset === 'open';
    root.classList.add('agw');
    const draw = () => {
      const shown = open ? list : list.slice(0, vis), rest = list.length - vis;
      root.innerHTML = `<div class="ag${open ? ' open' : ''}"><span class="ag__bd" title="Голосовая комната">${L('<path d="M6 9v6M10 6v12M14 8v8M18 10v4"/>')}</span>
      <div class="ag__ls">${shown.map(([n, a, b], i) => `<button class="ag__a" style="--c1:var(${a});--c2:var(${b});z-index:${list.length - i};animation-delay:${i >= vis ? (i - vis) * 0.06 : 0}s" aria-label="${esc(n)}">${esc(ini(n))}<span>${esc(n)}</span></button>`).join('')}</div>
      ${rest > 0 ? `<button class="ag__mo" aria-expanded="${open}" aria-label="${open ? 'Свернуть' : 'Показать всех'}" title="${open ? 'Свернуть' : 'Показать всех'}">${open ? '' : '+' + rest}${L('<path d="M6 9l6 6 6-6"/>')}</button>` : ''}</div>
      <div class="ag__cap">${list.length ? `${list.length} ${word(list.length)} в комнате` : '0 участников. Пригласите кого-нибудь в комнату'}</div>`;
      const mo = root.querySelector('.ag__mo');
      if (mo) mo.addEventListener('click', () => { open = !open; draw(); });
    };
    draw();
  }
  window.StudioAvatars = { mount };
  document.querySelectorAll('[data-avatars]').forEach((el) => mount(el, { preset: el.dataset.avatars }));
})();
