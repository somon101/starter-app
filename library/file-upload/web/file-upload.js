// Загрузка файлов: поле для перетаскивания, список с типом, размером и корзиной, «Загрузить N файлов».
// Во время загрузки строка заливается слева направо, справа проценты, в конце галочка.
// Сам находит <div class="up" data-upload="pick|empty|load|done">. Своя отправка: StudioUpload.mount(el, {send(file, onProgress) → Promise}).
// Без send загрузка показывается для примера.
(() => {
  const SV = (d) => `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">${d}</svg>`;
  const TRASH = SV('<path d="M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13M10 11v5M14 11v5"/>');
  const OK = SV('<circle cx="12" cy="12" r="9"/><path d="M8 12.5l2.8 2.8L16 10"/>');
  const UPI = SV('<path d="M12 16V4M7 9l5-5 5 5M4 16v2a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-2"/>');
  const SEED = [{ n: 'План на третий квартал.pdf', s: 16e6 }, { n: 'Заметки со встречи.docx', s: 20e6 }];
  const size = (b) => (b >= 1e9 ? (b / 1e9).toFixed(1).replace('.', ',') + ' ГБ' : b >= 1e6 ? Math.round(b / 1e6) + ' МБ' : Math.max(1, Math.round(b / 1e3)) + ' КБ');
  const kind = (n) => { const e = n.split('.').pop().toLowerCase(); return e === 'pdf' ? ['pdf', 'PDF'] : ['doc', 'docx'].includes(e) ? ['doc', 'WORD'] : ['', 'ФАЙЛ']; };
  const word = (n) => { const a = n % 10, b = n % 100; return a === 1 && b !== 11 ? 'файл' : a >= 2 && a <= 4 && (b < 12 || b > 14) ? 'файла' : 'файлов'; };
  const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);

  function mount(up, opt = {}) {
    const mode = opt.preset || 'pick';
    const st = { f: mode === 'empty' ? [] : SEED.map((x, i) => ({ ...x, p: mode === 'done' ? 100 : mode === 'load' ? (i ? 18 : 45) : null })) };
    up.innerHTML = `<div class="up__hd">${esc(opt.title || 'Загрузка файлов')}</div>
    <div class="up__dz" tabindex="0" role="button">${UPI}<b>Перетащите файл сюда или <u>выберите</u></b><span>${esc(opt.hint || 'PDF и Word, до 1 ГБ')}</span><input type="file" multiple hidden accept="${opt.accept || '.pdf,.doc,.docx'}"></div>
    <div class="up__ls"></div><button class="up__go"></button>`;
    const q = (c) => up.querySelector(c), ls = q('.up__ls'), go = q('.up__go'), dz = q('.up__dz'), inp = q('input');
    const running = () => st.f.some((f) => f.p != null && f.p < 100);
    const sub = (f) => (f.p != null && f.p < 100 ? size((f.s * f.p) / 100) + ' из ' + size(f.s) : size(f.s));
    const tail = (f, i) => f.p === 100 ? `<span class="up__ok" title="Загружен">${OK}</span>`
      : f.p == null ? `<button class="up__rm" data-i="${i}" title="Убрать" aria-label="Убрать">${TRASH}</button>` : `<span class="up__pc">${f.p}%</span>`;
    const row = (f, i) => { const [c, l] = kind(f.n); return `<div class="up__f${f.p === 100 ? ' ok' : ''}" style="--p:${f.p || 0}%"><i class="up__ic ${c}">${l}</i><div class="up__tx"><b>${esc(f.n)}</b><span>${sub(f)}</span></div>${tail(f, i)}</div>`; };
    const btn = () => {
      const n = st.f.length, all = n && st.f.every((f) => f.p === 100), run = running();
      go.disabled = !n || run;
      go.textContent = run ? 'Загружается…' : all ? 'Загрузить ещё' : n ? `Загрузить ${n} ${word(n)}` : 'Загрузить';
    };
    const fade = () => ls.classList.toggle('more', ls.scrollHeight - ls.scrollTop - ls.clientHeight > 2);
    ls.addEventListener('scroll', fade);
    const draw = () => { ls.innerHTML = st.f.length ? st.f.map(row).join('') : '<div class="up__em"><b>0 файлов</b>Перетащите их в поле выше или нажмите «выберите».</div>'; fade(); btn(); };
    // на каждом шаге меняются только числа: заливка идёт плавно, без перерисовки
    const step = () => { const rows = ls.querySelectorAll('.up__f'); st.f.forEach((f, i) => { const r = rows[i]; if (!r) return; r.style.setProperty('--p', f.p + '%'); r.querySelector('.up__tx span').textContent = sub(f); const pc = r.querySelector('.up__pc'); if (pc) pc.textContent = f.p + '%'; }); btn(); };
    const set = (f, p) => { const was = f.p; f.p = Math.min(100, Math.round(p)); if (f.p === 100 && was !== 100) draw(); else step(); };
    let demo;
    const start = () => {
      st.f.forEach((f) => { if (f.p == null) f.p = 0; }); draw();
      if (opt.send) { st.f.forEach((f) => { if (f.p < 100 && f.file) opt.send(f.file, (x) => set(f, x * 100)).then(() => set(f, 100)); }); return; }
      clearInterval(demo);
      demo = setInterval(() => { if (!up.isConnected) return clearInterval(demo); st.f.forEach((f) => { if (f.p != null && f.p < 100) set(f, f.p + Math.ceil(Math.random() * 6)); }); if (!running()) clearInterval(demo); }, 200);
    };
    const add = (fs) => { if (st.f.length && st.f.every((f) => f.p === 100)) st.f = []; [...fs].forEach((f) => st.f.push({ n: f.name, s: f.size, p: null, file: f })); draw(); };
    dz.addEventListener('click', () => inp.click());
    dz.addEventListener('keydown', (e) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); inp.click(); } });
    inp.addEventListener('change', () => { add(inp.files); inp.value = ''; });
    dz.addEventListener('dragover', (e) => { e.preventDefault(); dz.classList.add('over'); });
    dz.addEventListener('dragleave', () => dz.classList.remove('over'));
    dz.addEventListener('drop', (e) => { e.preventDefault(); dz.classList.remove('over'); add(e.dataTransfer.files); });
    ls.addEventListener('click', (e) => { const b = e.target.closest('.up__rm'); if (!b) return; st.f.splice(+b.dataset.i, 1); draw(); });
    go.addEventListener('click', () => { if (st.f.length && st.f.every((f) => f.p === 100)) { inp.click(); return; } start(); });
    draw();
    if (running()) { st.f.forEach((f) => { if (f.p == null) f.p = 0; }); start(); }
  }
  window.StudioUpload = { mount };
  document.querySelectorAll('.up[data-upload]').forEach((el) => mount(el, { preset: el.dataset.upload }));
})();
