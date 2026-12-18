// Нижнее меню с кнопкой. Сама находит <div data-home-nav="0..3"> (номер выбранной вкладки). События: "tab" (detail = номер), "scan".
(() => {
const S = window.Studio = window.Studio || {};
const TABS = [['home', 'Главная'], ['chart', 'Расходы'], ['wallet', 'Бюджет'], ['target', 'Копилка']];
function nav(root, i) {
  let cur = i != null ? i : +(root.dataset.homeNav || 0);
  const b = (n) => `<button class="${n === cur ? 'on' : ''}" data-t="${n}" title="${TABS[n][1]}" aria-label="${TABS[n][1]}"><i class="sicon" data-icon="${TABS[n][0]}" data-size="24"></i></button>`;
  root.innerHTML = `<nav class="hnav">${b(0)}${b(1)}<button class="hnav__scan" title="Скан чека" aria-label="Скан чека"><i class="sicon" data-icon="photo-scan" data-size="26"></i></button>${b(2)}${b(3)}</nav>`;
  window.sIconDraw && window.sIconDraw(root);
  if (root._h) return; root._h = 1;
  root.addEventListener('click', (e) => {
    const t = e.target.closest('button'); if (!t) return;
    if (t.classList.contains('hnav__scan')) { root.dispatchEvent(new CustomEvent('scan', { bubbles: true })); return; }
    cur = +t.dataset.t; root.querySelectorAll('[data-t]').forEach((x) => x.classList.toggle('on', x === t));
    root.dispatchEvent(new CustomEvent('tab', { detail: cur, bubbles: true }));
  });
}
S['home-nav'] = nav;
const init = () => document.querySelectorAll('[data-home-nav]').forEach((r) => nav(r));
if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init); else setTimeout(init);
})();
