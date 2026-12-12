// Папка импорта: на телефоне приоткрывается по нажатию (на ПК — при наведении).
document.addEventListener('click', (e) => {
  const f = e.target.closest('.ifold');
  if (f && !matchMedia('(hover: hover)').matches) f.classList.toggle('ifold--go');
});
