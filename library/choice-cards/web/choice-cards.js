// Выбор карточкой: нажатие выбирает одну карточку в .opts. Событие "change" на .opts, detail = номер.
document.addEventListener('click', (e) => {
  const o = e.target.closest('.opt');
  const list = o && o.closest('.opts');
  if (!list) return;
  const all = [...list.querySelectorAll('.opt')];
  all.forEach((x) => { x.classList.toggle('opt--on', x === o); x.setAttribute('aria-checked', x === o); });
  list.dispatchEvent(new CustomEvent('change', { detail: all.indexOf(o), bubbles: true }));
});
