// Экраны «Задачи»: всё нажимается. Нужны js компонентов toggle, menu, bottom-nav, toast.
(() => {
  const ST = [['идёт', 'chip--run'], ['готово', 'chip--ok'], ['просрочено', 'chip--bad']];
  const tick = '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12l5 5 9-10"/></svg>';
  const esc = (s) => s.replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const setChip = (chip, i) => { chip.textContent = ST[i][0]; chip.className = 'chip ' + ST[i][1]; };

  // прогресс «2 из 5» и «1/3» по дням
  function progress(scr) {
    const all = scr.querySelectorAll('[data-tick]'), done = scr.querySelectorAll('[data-tick].done');
    const bar = scr.querySelector('.prog i');
    if (bar) bar.style.width = (all.length ? done.length / all.length * 100 : 0) + '%';
    const c = scr.querySelector('[data-count]');
    if (c) c.textContent = `${done.length} из ${all.length} выполнено`;
    scr.querySelectorAll('[data-day-list]').forEach((g) => {
      const n = g.querySelectorAll('[data-tick]'), d = g.querySelectorAll('[data-tick].done');
      const lab = scr.querySelector(`[data-day-count="${g.dataset.dayList}"]`);
      if (lab) lab.textContent = `${d.length}/${n.length}`;
    });
  }

  function openSheet(scr) {
    const bg = document.createElement('div'); bg.className = 'sheet-bg';
    const f = document.createElement('form'); f.className = 'sheet';
    f.innerHTML = '<h3>Новая задача</h3><label class="field"><span>Что нужно сделать</span><input placeholder="Например, купить хлеб"></label><button class="btn btn--primary btn--wide">Добавить</button>';
    const close = () => { bg.remove(); f.remove(); };
    bg.onclick = close;
    f.onsubmit = (e) => {
      e.preventDefault();
      const v = f.querySelector('input').value.trim();
      if (!v) return f.querySelector('input').focus();
      const list = scr.querySelector('[data-list]');
      const empty = scr.querySelector('.empty');
      if (empty) { empty.hidden = true; list.hidden = false; }
      if (list.dataset.list === 'tick') list.insertAdjacentHTML('beforeend', `<button class="row" data-tick><span class="ck">${tick}</span><span class="t">${esc(v)}</span></button>`);
      else list.insertAdjacentHTML('beforeend', `<button class="row row--card" data-cycle><span class="t">${esc(v)}</span><span class="chip chip--run">идёт</span></button>`);
      progress(scr); close(); toast('Задача добавлена');
    };
    scr.append(bg, f);
    f.querySelector('input').focus();
  }

  document.addEventListener('click', (e) => {
    const scr = e.target.closest('.scr');
    if (!scr) return;
    let el;
    if (e.target.closest('[data-add]')) return openSheet(scr);
    if ((el = e.target.closest('[data-cycle]'))) { const ch = el.querySelector('.chip'); setChip(ch, (ST.findIndex((x) => x[0] === ch.textContent) + 1) % 3); return; }
    if ((el = e.target.closest('[data-tick]'))) { el.classList.toggle('done'); progress(scr); return; }
    if ((el = e.target.closest('.opt'))) {
      el.parentElement.querySelectorAll('.opt').forEach((o) => o.classList.toggle('opt--on', o === el));
      const ch = scr.querySelector('[data-state]'); if (ch) setChip(ch, +el.dataset.st);
      return;
    }
    if ((el = e.target.closest('[data-done]'))) {
      const ch = scr.querySelector('[data-state]'); if (ch) setChip(ch, 1);
      scr.querySelectorAll('.opt').forEach((o) => o.classList.toggle('opt--on', o.dataset.st === '1'));
      el.textContent = 'Готово'; toast('Задача выполнена'); return;
    }
    if ((el = e.target.closest('.bar'))) {
      el.parentElement.querySelectorAll('.bar').forEach((b) => b.classList.toggle('bar--on', b === el));
      const lab = scr.querySelector('[data-bar-label]'); if (lab) lab.textContent = `${el.querySelector('span').textContent}: ${el.dataset.v}`;
    }
  });
  // «Тёмная тема» на экране переключает тему
  document.addEventListener('change', (e) => {
    if (e.target.matches('[data-dark]')) document.documentElement.dataset.theme = e.detail ? 'dark' : 'light';
  });
  // вкладки нижнего меню: показать нужный экран
  document.addEventListener('tab', (e) => {
    const scr = e.target.closest('.scr');
    if (!scr) return;
    scr.querySelectorAll('[data-pane]').forEach((p) => { p.hidden = +p.dataset.pane !== e.detail; });
  });
  document.querySelectorAll('.scr').forEach(progress);
  document.querySelectorAll('[data-dark]').forEach((t) => { const on = document.documentElement.dataset.theme !== 'light'; t.classList.toggle('tg--on', on); t.setAttribute('aria-checked', on); });
})();
