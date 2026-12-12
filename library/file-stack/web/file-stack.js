// Файлы таблиц: на телефоне листы расходятся по нажатию (на ПК — при наведении).
document.addEventListener('click', (e) => {
  const f = e.target.closest('.fstk');
  if (f && !matchMedia('(hover: hover)').matches) f.classList.toggle('fstk--go');
});
