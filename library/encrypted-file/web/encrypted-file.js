// Зашифрованный файл: значок файла с окошком-платой, по дорожкам бегут огоньки, в центре чип с состоянием.
// Сам находит <div class="ef" data-file="on|run|off">. Отключено — нажатие подключает (шифрование, потом «Подключено»).
// Свои подписи: StudioCrypt.mount(el, {mode, ext:'PDF', title:'ЗАШИФРОВАН'}).
(() => {
  const PATHS = ['M0 20h10q4 0 4 4v8h6', 'M0 34h8q3 0 3 3v10h9', 'M0 56h12q3 0 3-3v-4h5', 'M0 70h6q4 0 4-4v-3h10', 'M0 84h14q3 0 3-3v-6h3', 'M100 22h-9q-4 0-4 4v6h-7', 'M100 40h-12q-3 0-3 3v4h-5', 'M100 60h-6q-3 0-3 3v2h-11', 'M100 78h-10q-4 0-4-4v-3h-6', 'M30 0v8q0 3 3 3h6v3', 'M62 0v6q0 3-3 3h-4v5', 'M40 100v-6q0-3 3-3h4v-5', 'M70 100v-8q0-3-3-3h-5v-3'];
  const CIR = '<svg class="ef__cir" viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true"><g>' + PATHS.map((d, i) => `<path d="${d}"/><path class="fl" d="${d}" style="animation-delay:${(-((i * 0.37) % 2)).toFixed(2)}s"/>`).join('') + '</g></svg>';
  const EF = { on: ['ПОДКЛЮЧЕНО', 'шифрование идёт', 'АКТИВНО', '--ok'], run: ['ШИФРУЕТСЯ', 'готово 64%', 'РАБОТА', '--run'], off: ['ОТКЛЮЧЕНО', 'нажмите, чтобы подключить', 'ВЫКЛ', '--mut'] };
  const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);

  function mount(el, opt = {}) {
    let mode = EF[opt.mode] ? opt.mode : 'on', timer;
    const draw = (from) => {
      clearInterval(timer);
      const [a, b, c, v] = EF[mode];
      el.className = 'ef ef--' + mode;
      el.style.setProperty('--s', `var(${v})`);
      el.setAttribute('role', mode === 'off' ? 'button' : 'img');
      el.tabIndex = mode === 'off' ? 0 : -1;
      el.setAttribute('aria-label', `Файл ${opt.title || 'зашифрован'}: ${a.toLowerCase()}`);
      el.innerHTML = `<div class="ef__b"></div><div class="ef__fold"></div><div class="ef__t top">${esc(opt.ext || 'TXT')}</div>
      <div class="ef__win">${CIR}<div class="ef__chip"><div class="ef__pin l">${'<i></i>'.repeat(9)}</div><div class="ef__pin r">${'<i></i>'.repeat(9)}</div><div class="ef__ac">${c}<i></i></div><div class="ef__lb">${a}<small>${b}</small></div></div></div>
      <div class="ef__perf"></div><div class="ef__t bot">${esc(opt.title || 'ЗАШИФРОВАН')}</div>`;
      if (mode !== 'run') return;
      // шифрование: проценты растут; после включения из «Отключено» в конце — «Подключено», в примере — по кругу
      let p = from ?? 64;
      const lb = el.querySelector('.ef__lb small');
      lb.textContent = 'готово ' + p + '%';
      timer = setInterval(() => {
        if (!el.isConnected) return clearInterval(timer);
        p = Math.min(100, p + 3);
        lb.textContent = 'готово ' + p + '%';
        if (p < 100) return;
        if (from != null) { mode = 'on'; draw(); el.dispatchEvent(new CustomEvent('change', { bubbles: true, detail: mode })); } else p = -3;
      }, 400);
    };
    const connect = () => { if (mode !== 'off') return; mode = 'run'; draw(0); };
    el.addEventListener('click', connect);
    el.addEventListener('keydown', (e) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); connect(); } });
    draw();
  }
  window.StudioCrypt = { mount };
  document.querySelectorAll('.ef[data-file]').forEach((el) => mount(el, { mode: el.dataset.file }));
})();
