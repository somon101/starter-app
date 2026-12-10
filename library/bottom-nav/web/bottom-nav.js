// Нижнее меню: активный пункт. Событие "tab" с detail = номер пункта.
document.addEventListener('click', (e) => {
  const b = e.target.closest('.bnav button');
  if (!b) return;
  const all = [...b.parentElement.children];
  all.forEach((x) => x.classList.toggle('bnav--on', x === b));
  b.dispatchEvent(new CustomEvent('tab', { detail: all.indexOf(b), bubbles: true }));
});
