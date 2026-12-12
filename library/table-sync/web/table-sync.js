// Перенос таблиц: на телефоне окна раздвигаются по нажатию (на ПК — при наведении).
document.addEventListener('click', (e) => {
  const t = e.target.closest('.tsync');
  if (t && !matchMedia('(hover: hover)').matches) t.classList.toggle('tsync--go');
});
