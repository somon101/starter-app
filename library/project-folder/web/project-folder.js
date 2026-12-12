// Папка проекта. На экране без мыши (телефон) папка открывается нажатием: класс .open, открыта одна.
// Разметка: см. варианты в info.json. На ПК достаточно наведения.
(function () {
  document.addEventListener('click', (e) => {
    const b = e.target.closest('.pf');
    if (!b || !matchMedia('(hover: none)').matches) return;
    document.querySelectorAll('.pf.open').forEach((x) => x !== b && x.classList.remove('open'));
    b.classList.toggle('open');
  });
})();
