// Вариант ответа: нажатие выбирает плитку в .ans-list, пока ответ не показан. Событие "change" на .ans-list, detail = номер.
document.addEventListener('click', (e) => {
  const a = e.target.closest('.ans');
  const list = a && a.closest('.ans-list');
  if (!list || list.querySelector('.ans--ok')) return;
  const all = [...list.querySelectorAll('.ans')];
  all.forEach((x) => x.classList.toggle('ans--sel', x === a));
  list.dispatchEvent(new CustomEvent('change', { detail: all.indexOf(a), bubbles: true }));
});
