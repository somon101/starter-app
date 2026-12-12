// Подсказка у кнопки: круглая кнопка-значок, над ней пузырь с заголовком и текстом и хвостиком к кнопке.
// Открывается наведением или нажатием, закрывается уходом мыши, нажатием мимо или Esc.
// Сам находит <div class="tt" data-hint="open|shut">. Свой текст: StudioHint.mount(el, {title, text}).
(() => {
  const BULB = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 18h5M9.5 21h4M8.5 15.5c-1.6-1.2-2.5-2.9-2.5-4.8a5.6 5.6 0 0 1 9.4-4.1"/><path d="M15 15.5c1.1-.8 1.8-1.8 2.2-3"/><path d="M18.5 3v4M16.5 5h4"/></svg>';
  const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
  let uid = 0;

  function mount(tt, opt = {}) {
    const o = { title: 'Подсказка', text: 'Попробуйте подключиться к другому серверу. Если ошибка повторится, подождите немного, а если ничего не изменится, напишите нам на почту.', ...opt };
    let open = opt.preset !== 'shut';
    const id = 'tt-' + ++uid;
    tt.classList.add('tt');
    tt.innerHTML = `<div class="tt__bb" role="tooltip" id="${id}"><b>${esc(o.title)}</b><p>${esc(o.text)}</p></div>
    <button class="tt__b" aria-label="${esc(o.title)}" aria-describedby="${id}" aria-expanded="${open}">${o.icon || BULB}</button><span class="tt__hint"></span>`;
    const bb = tt.querySelector('.tt__bb'), b = tt.querySelector('.tt__b'), hint = tt.querySelector('.tt__hint');
    const draw = () => {
      bb.hidden = !open; b.setAttribute('aria-expanded', open);
      hint.textContent = open ? '' : 'Наведите или нажмите';
      bb.style.setProperty('--ax', b.offsetLeft + b.offsetWidth / 2 - bb.offsetLeft + 'px');
    };
    let hov = false;
    b.addEventListener('mouseenter', () => { hov = true; open = true; draw(); });
    tt.addEventListener('mouseleave', () => { if (hov) { hov = false; open = false; draw(); } });
    b.addEventListener('click', () => { hov = false; open = !open; draw(); });
    document.addEventListener('pointerdown', function f(e) { if (!tt.isConnected) return document.removeEventListener('pointerdown', f); if (open && !tt.contains(e.target)) { open = false; draw(); } });
    document.addEventListener('keydown', function f(e) { if (!tt.isConnected) return document.removeEventListener('keydown', f); if (e.key === 'Escape' && open) { open = false; draw(); } });
    draw();
  }
  window.StudioHint = { mount };
  document.querySelectorAll('.tt[data-hint]').forEach((el) => mount(el, { preset: el.dataset.hint }));
})();
