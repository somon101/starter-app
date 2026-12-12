// Плеер: название, исполнитель, перемотка, пауза, назад, вперёд, перемешать, повтор, в очередь.
// Сам находит <div class="mp" data-player="play|pause|rep|long">. Свои треки: StudioPlayer.mount(el, {tracks, at, playing}).
(() => {
  const I = (d) => `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">${d}</svg>`;
  const F = (d) => `<svg viewBox="0 0 24 24" fill="currentColor">${d}</svg>`;
  const IC = {
    queue: I('<circle cx="11" cy="12" r="8"/><path d="M9.5 9v6l4.5-3z"/><path d="M19 15v6M16 18h6"/>'),
    shuf: I('<path d="M3 7h3.5c2.5 0 4 1.3 5.5 5s3 5 5.5 5H21M18 14l3 3-3 3M3 17h3.5c1.4 0 2.5-.4 3.4-1.2M14.1 8.2C15 7.4 16.1 7 17.5 7H21M18 4l3 3-3 3"/>'),
    rep: I('<path d="M17 3l3 3-3 3M4 11V9a3 3 0 0 1 3-3h13M7 21l-3-3 3-3M20 13v2a3 3 0 0 1-3 3H4"/>'),
    prev: F('<rect x="5" y="5" width="2.6" height="14" rx="1"/><path d="M19 6.2v11.6c0 .8-.9 1.3-1.6.8L9.6 13a1.2 1.2 0 0 1 0-2l7.8-5.6c.7-.5 1.6 0 1.6.8z"/>'),
    next: F('<rect x="16.4" y="5" width="2.6" height="14" rx="1"/><path d="M5 6.2v11.6c0 .8.9 1.3 1.6.8l7.8-5.6a1.2 1.2 0 0 0 0-2L6.6 5.4C5.9 4.9 5 5.4 5 6.2z"/>'),
    pause: F('<rect x="7" y="5" width="3.4" height="14" rx="1.2"/><rect x="13.6" y="5" width="3.4" height="14" rx="1.2"/>'),
    play: F('<path d="M8 5.8v12.4c0 .9 1 1.4 1.7.9l8.9-6.2a1.1 1.1 0 0 0 0-1.8L9.7 4.9C9 4.4 8 4.9 8 5.8z"/>'),
  };
  const DEMO = [
    { t: 'Neon Rain', a: 'Рок · Velvet Horizon', d: 163 },
    { t: 'Тихий вечер над рекой, который никак не хотел заканчиваться', a: 'Инди · Оркестр северного побережья', d: 215 },
    { t: 'Glass City', a: 'Электроника · Nova', d: 198 },
  ];
  const PRESET = { play: { k: 0, t: 145, on: 1 }, pause: { k: 0, t: 145, on: 0 }, rep: { k: 0, t: 60, on: 1, rep: 2, shuf: 1 }, long: { k: 1, t: 40, on: 1 } };
  const fmt = (s) => Math.floor(s / 60) + ':' + String(Math.floor(s % 60)).padStart(2, '0');

  function mount(mp, opt = {}) {
    const TR = opt.tracks || DEMO, pre = PRESET[opt.preset] || PRESET.pause;
    const st = { k: pre.k, t: pre.t, on: !!pre.on, rep: pre.rep || 0, shuf: !!pre.shuf };
    mp.innerHTML = `<div class="mp__hd"><span></span><div class="mp__ti"><b></b><span></span></div><button class="mp__ib" data-a="queue" title="В очередь" aria-label="В очередь">${IC.queue}</button></div>
    <div class="mp__tm"><span class="c"></span><span class="d"></span></div><div class="mp__sl" role="slider" aria-label="Перемотка"><div class="mp__fi"></div><div class="mp__kn"></div></div>
    <div class="mp__ct"><button class="mp__ib" data-a="shuf" title="Перемешать" aria-label="Перемешать">${IC.shuf}</button><div class="mp__mid"><button class="mp__rb" data-a="prev" aria-label="Назад">${IC.prev}</button><button class="mp__rb mp__pp" data-a="pp"></button><button class="mp__rb" data-a="next" aria-label="Вперёд">${IC.next}</button></div><button class="mp__ib" data-a="rep" title="Повтор" aria-label="Повтор">${IC.rep}<sup></sup></button></div>`;
    const q = (c) => mp.querySelector(c), sl = q('.mp__sl');
    const draw = () => {
      const tr = TR[st.k];
      q('.mp__ti b').textContent = tr.t; q('.mp__ti span').textContent = tr.a; q('.c').textContent = fmt(st.t); q('.d').textContent = fmt(tr.d);
      mp.style.setProperty('--p', (st.t / tr.d) * 100 + '%'); sl.setAttribute('aria-valuenow', Math.round(st.t));
      const pp = q('[data-a=pp]'); pp.innerHTML = st.on ? IC.pause : IC.play; pp.setAttribute('aria-label', st.on ? 'Пауза' : 'Играть');
      q('[data-a=shuf]').classList.toggle('on', st.shuf); q('[data-a=rep]').classList.toggle('on', !!st.rep); q('sup').textContent = st.rep === 2 ? '1' : '';
    };
    const nx = (d) => { st.k = (st.k + d + TR.length) % TR.length; st.t = 0; draw(); };
    mp.addEventListener('click', (e) => {
      const b = e.target.closest('button'); if (!b) return; const a = b.dataset.a;
      if (a === 'pp') st.on = !st.on;
      if (a === 'shuf') st.shuf = !st.shuf;
      if (a === 'rep') st.rep = (st.rep + 1) % 3;
      if (a === 'prev') { if (st.t > 3) st.t = 0; else return nx(-1); }
      if (a === 'next') return nx(1);
      draw();
    });
    const seek = (e) => { const r = sl.getBoundingClientRect(); st.t = Math.max(0, Math.min(1, (e.clientX - r.left) / r.width)) * TR[st.k].d; draw(); };
    sl.addEventListener('pointerdown', (e) => { sl.setPointerCapture(e.pointerId); sl.classList.add('drag'); seek(e); });
    sl.addEventListener('pointermove', (e) => { if (sl.classList.contains('drag')) seek(e); });
    sl.addEventListener('pointerup', () => sl.classList.remove('drag'));
    const timer = setInterval(() => {
      if (!mp.isConnected) return clearInterval(timer);
      if (!st.on || sl.classList.contains('drag')) return;
      st.t += 1;
      if (st.t >= TR[st.k].d) { if (st.rep === 2) st.t = 0; else return nx(1); }
      draw();
    }, 1000);
    draw();
  }
  window.StudioPlayer = { mount };
  document.querySelectorAll('.mp[data-player]').forEach((el) => mount(el, { preset: el.dataset.player }));
})();
