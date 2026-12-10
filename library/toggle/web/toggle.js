// Тумблер: переключение по нажатию. Событие "change" с detail = новое значение.
document.addEventListener('click', (e) => {
  const t = e.target.closest('.tg');
  if (!t) return;
  const on = t.classList.toggle('tg--on');
  t.setAttribute('aria-checked', on);
  t.dispatchEvent(new CustomEvent('change', { detail: on, bubbles: true }));
});
