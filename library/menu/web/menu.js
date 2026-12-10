// Всплывающее меню: открыть по ⋮, закрыть снаружи / прокруткой / Esc / после выбора.
(() => {
  const closeAll = (except) => document.querySelectorAll('.menu:not([hidden])').forEach((m) => { if (m !== except) m.hidden = true; });
  document.addEventListener('click', (e) => {
    const more = e.target.closest('.more');
    if (more) {
      const m = more.parentElement.querySelector('.menu');
      closeAll(m);
      m.hidden = !m.hidden;
      if (!m.hidden) {
        m.classList.remove('menu--up');
        m.classList.toggle('menu--up', more.getBoundingClientRect().bottom + m.offsetHeight + 12 > innerHeight);
      }
      return;
    }
    if (!e.target.closest('.menu') || e.target.closest('.mi')) closeAll();
  });
  addEventListener('scroll', () => closeAll(), true);
  addEventListener('keydown', (e) => { if (e.key === 'Escape') closeAll(); });
})();
