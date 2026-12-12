// Группа с выбором: нажатие выбирает одну строку в группе. Событие "change" на .pick__box, detail = номер строки.
document.addEventListener('click', (e) => {
  const r = e.target.closest('.pick__row');
  if (!r || r.classList.contains('pick__row--off')) return;
  const box = r.closest('.pick__box');
  const rows = [...box.querySelectorAll('.pick__row')];
  rows.forEach((x) => { x.classList.toggle('pick__row--on', x === r); x.setAttribute('aria-checked', x === r); });
  box.dispatchEvent(new CustomEvent('change', { detail: rows.indexOf(r), bubbles: true }));
});
