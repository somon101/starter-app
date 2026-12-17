// Поиск в шапке: кружок открывает и закрывает поле. Событие «hs-query» с текстом в detail. Нужен icons.js.
(() => {
  document.addEventListener('click', (e) => {
    const b = e.target.closest('.hs__b');
    if (!b) return;
    const hs = b.closest('.hs'), f = hs.querySelector('.field'), inp = f.querySelector('input');
    const open = f.hidden;
    f.hidden = !open;
    b.querySelector('i').dataset.icon = open ? 'close' : 'search';
    b.title = open ? 'Закрыть поиск' : 'Поиск';
    if (window.sIconDraw) sIconDraw(b);
    if (open) inp.focus({ preventScroll: true });
    else { inp.value = ''; hs.dispatchEvent(new CustomEvent('hs-query', { bubbles: true, detail: '' })); }
  });
  document.addEventListener('input', (e) => {
    const hs = e.target.closest('.hs');
    if (hs) hs.dispatchEvent(new CustomEvent('hs-query', { bubbles: true, detail: e.target.value }));
  });
})();
