// Операции карточками. Сама находит <div data-txn-card="list|empty">. Вручную: Studio['txn-card'](элемент, 'состояние').
(() => {
const S = window.Studio = window.Studio || {};
const rub = (n) => (n > 0 ? '+' : n < 0 ? '−' : '') + Math.round(Math.abs(n)).toLocaleString('ru-RU').replace(/\s/g, ' ') + ' ₽';
const DATA = {
  list: [['Пятёрочка', '18 дек, 10:20 · Продукты', -1240, 'cart'], ['Зарплата', '18 дек, 09:00 · в фонд 10%', 60000, 'banknote'], ['Такси', '17 дек, 21:45 · Транспорт', -380, 'car']],
  empty: [],
};
function txn(root, k) {
  const d = DATA[k || root.dataset.txnCard] || DATA.list;
  if (!d.length) { root.innerHTML = '<div class="tcard-empty">Сегодня 0 операций. Нажмите «Расход» или «Доход».</div>'; return; }
  root.innerHTML = `<div class="tcard-list">${d.map(([t, s, a, i]) => `<div class="tcard"><span class="tcard__i"><i class="sicon" data-icon="${i}" data-size="20"></i></span><div class="tcard__m">${t}<small>${s}</small></div><b class="tcard__a tcard__a--${a > 0 ? 'in' : 'out'}">${rub(a)}</b></div>`).join('')}</div>`;
  window.sIconDraw && window.sIconDraw(root);
}
S['txn-card'] = txn;
const init = () => document.querySelectorAll('[data-txn-card]').forEach((r) => txn(r));
if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init); else setTimeout(init);
})();
