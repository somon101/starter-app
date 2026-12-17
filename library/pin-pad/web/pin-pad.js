// Код-клавиатура: цифры закрашивают точки, стрелка стирает. Четыре цифры — точки очищаются.
document.addEventListener('click', (e) => {
  const b = e.target.closest('.pinpad__keys button');
  if (!b) return;
  const pad = b.closest('.pinpad');
  const dots = [...pad.querySelectorAll('.pinpad__dots i')];
  pad.querySelector('.pinpad__dots').classList.remove('err');
  const n = dots.filter((d) => d.classList.contains('f')).length;
  if (b.classList.contains('nb')) { if (n) dots[n - 1].classList.remove('f'); return; }
  if (n < dots.length) dots[n].classList.add('f');
  if (n + 1 === dots.length) setTimeout(() => dots.forEach((d) => d.classList.remove('f')), 250);
});
