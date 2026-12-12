// Выделение текста: выделили — над ним маленькое окошко: 6 цветов, «Убрать цвет» и «Копировать».
// Сам находит <div class="tx" data-highlight="sel|done">. Свой текст: абзацы <p class="tx__p"> внутри, затем StudioHighlight.mount(el).
(() => {
  const L = (d) => `<svg viewBox="0 0 24 24" aria-hidden="true">${d}</svg>`;
  const COPY = L('<rect x="8" y="8" width="12" height="12" rx="3"/><path d="M16 8V6a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2v8a2 2 0 0 0 2 2h2"/>');
  const OK = L('<path d="M5 12.5l4.5 4.5L19 7.5"/>');
  const CLR = L('<circle cx="12" cy="12" r="8"/><path d="M6.5 17.5l11-11"/>');
  const COL = [['--run', 'Жёлтый'], ['--ok', 'Зелёный'], ['--blue', 'Синий'], ['--pink', 'Розовый'], ['--plan', 'Фиолетовый'], ['--orange', 'Оранжевый']];
  const P1 = 'Одну вещь я узнал благодаря проверке орфографии: я регулярно выдумываю слова. Я набираю слово, а компьютер говорит, что его не существует.';
  const P2 = 'Но раз оно звучит как то, что я хочу сказать, иногда я всё равно оставляю его.';

  function mount(tx, opt = {}) {
    const mode = opt.preset || '';
    tx.classList.add('tx');
    if (!tx.querySelector('.tx__p')) tx.innerHTML = `<p class="tx__p">${P1}</p><p class="tx__p">${P2}</p>`;
    tx.insertAdjacentHTML('beforeend', `<div class="tx__pop" hidden>${COL.map(([v, n]) => `<button class="tx__c" data-c="${v}" style="--c:var(${v})" title="${n}" aria-label="${n}"><i></i></button>`).join('')}
    <button class="tx__ib" data-a="clear" title="Убрать цвет" aria-label="Убрать цвет">${CLR}</button><i class="tx__sp"></i><button class="tx__ib" data-a="copy" title="Копировать" aria-label="Копировать">${COPY}</button></div>
    <div class="tx__hint">${opt.hint || 'Выделите текст мышкой или пальцем'}</div>`);
    const pop = tx.querySelector('.tx__pop'), ps = [...tx.querySelectorAll('.tx__p')];
    const cur = () => { const s = getSelection(); if (!s.rangeCount || s.isCollapsed) return null; const r = s.getRangeAt(0); return tx.contains(r.commonAncestorContainer) && !pop.contains(r.commonAncestorContainer) ? r : null; };
    // окошко над выделением; не влезает сверху — под ним
    const place = () => {
      const r = cur(); if (!r) { pop.hidden = true; return; }
      const rs = [...r.getClientRects()].filter((x) => x.width > 1); if (!rs.length) { pop.hidden = true; return; }
      pop.hidden = false;
      const c = tx.getBoundingClientRect(), f = rs[0], l = rs[rs.length - 1], W = pop.offsetWidth, H = pop.offsetHeight;
      const ax0 = (rs.length > 1 ? (f.left + Math.max(...rs.map((x) => x.right))) / 2 : (f.left + f.right) / 2) - c.left;
      const left = Math.min(Math.max(ax0 - W / 2, 0), c.width - W);
      pop.style.left = left + 'px';
      pop.style.setProperty('--ax', Math.min(Math.max(ax0 - left, 16), W - 16) + 'px');
      let top = f.top - c.top - H - 10;
      pop.classList.toggle('dn', top < 0);
      if (top < 0) top = l.bottom - c.top + 10;
      pop.style.top = top + 'px';
    };
    const nodes = (r) => { const out = []; const w = document.createTreeWalker(tx, NodeFilter.SHOW_TEXT, { acceptNode: (n) => (n.parentElement.closest('.tx__p') && r.intersectsNode(n) && n.data.length ? 1 : 2) }); let n; while ((n = w.nextNode())) out.push(n); return out; };
    // красит (v — переменная цвета) или снимает цвет (v = null) с выделенного куска
    const paint = (r, v) => {
      nodes(r).forEach((n) => {
        const s = n === r.startContainer ? r.startOffset : 0, e = n === r.endContainer ? r.endOffset : n.data.length;
        if (e <= s) return;
        if (e < n.data.length) n.splitText(e);
        if (s > 0) n = n.splitText(s);
        const m = n.parentElement.tagName === 'MARK' ? n.parentElement : null;
        if (m) { // кусок внутри старой метки: выносим его наружу
          const after = document.createElement('mark'); after.style.cssText = m.style.cssText;
          let x = n.nextSibling; while (x) { const y = x.nextSibling; after.appendChild(x); x = y; }
          if (after.firstChild) m.after(after); m.after(n); if (!m.firstChild) m.remove();
        }
        if (v) { const mk = document.createElement('mark'); mk.style.setProperty('--c', `var(${v})`); n.before(mk); mk.appendChild(n); }
      });
      ps.forEach((p) => p.normalize());
      getSelection().removeAllRanges(); pop.hidden = true;
      tx.dispatchEvent(new CustomEvent('change', { bubbles: true }));
    };
    pop.addEventListener('mousedown', (e) => e.preventDefault());
    pop.addEventListener('click', (e) => {
      const b = e.target.closest('button'); if (!b) return; const r = cur(); if (!r) return;
      if (b.dataset.c) return paint(r, b.dataset.c);
      if (b.dataset.a === 'clear') return paint(r, null);
      try { navigator.clipboard && navigator.clipboard.writeText(r.toString()); } catch (_) {}
      b.classList.add('ok'); b.innerHTML = OK;
      setTimeout(() => { b.classList.remove('ok'); b.innerHTML = COPY; getSelection().removeAllRanges(); pop.hidden = true; }, 700);
    });
    const onSel = () => { if (!tx.isConnected) return document.removeEventListener('selectionchange', onSel); requestAnimationFrame(place); };
    document.addEventListener('selectionchange', onSel);
    new ResizeObserver(() => { if (!pop.hidden) place(); }).observe(tx);
    if (!mode || ps.length < 2 || ps[0].textContent !== P1) return;
    const sel = (p, a, b) => { const t = p.firstChild, r = document.createRange(); r.setStart(t, a); r.setEnd(t, b); return r; };
    const i1 = P1.indexOf('благодаря'), i2 = P1.indexOf('слова.') + 6;
    if (mode === 'done') {
      paint(sel(ps[0], i1, i2), '--run');
      const j = P2.indexOf('звучит');
      paint(sel(ps[1], j, j + 'звучит как то, что я хочу сказать'.length), '--ok');
    } else { const s = getSelection(); s.removeAllRanges(); s.addRange(sel(ps[0], i1, i2)); requestAnimationFrame(place); }
  }
  window.StudioHighlight = { mount };
  document.querySelectorAll('.tx[data-highlight]').forEach((el) => mount(el, { preset: el.dataset.highlight }));
})();
