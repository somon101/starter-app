// Карточки бюджетов. Сама находит <div data-budget-card="list|over|empty">. Вручную: Studio['budget-card'](элемент, 'состояние').
// Цвет полосы: до 80 % зелёная, от 80 % жёлтая, больше 100 % красная.
(() => {
const S = window.Studio = window.Studio || {};
const rub = (n) => Math.round(n).toLocaleString('ru-RU').replace(/\s/g, ' ') + ' ₽';
const DATA = {
  list: [['Продукты', 'cart', 6200, 12000], ['Транспорт', 'car', 2700, 3000], ['Кафе', 'cup', 1800, 4000], ['Уход', 'drop', 900, 2400]],
  over: [['Кафе', 'cup', 4600, 4000], ['Продукты', 'cart', 6200, 12000]],
  empty: [],
};
function cards(root, k) {
  const d = DATA[k || root.dataset.budgetCard] || DATA.list;
  if (!d.length) { root.innerHTML = '<div class="bcard-empty">0 бюджетов. Нажмите «+ Бюджет», чтобы задать лимит на месяц.</div>'; return; }
  root.innerHTML = `<div class="bcard-row">${d.map(([n, i, s, l]) => { const p = Math.round(s / l * 100), c = p > 100 ? 'over' : p >= 80 ? 'warn' : '';
    return `<div class="bcard ${c ? 'bcard--' + c : ''}"><div class="bcard__h"><span class="bcard__i"><i class="sicon" data-icon="${i}" data-size="20"></i></span><span>${n}</span></div>
    <div><small>Лимит на месяц</small><b>${rub(l)}</b></div><div class="bcard__p"><span class="bcard__t"><i data-w="${Math.min(100, p)}" style="width:0"></i></span>${p}%</div></div>`; }).join('')}</div>`;
  window.sIconDraw && window.sIconDraw(root);
  setTimeout(() => root.querySelectorAll('[data-w]').forEach((e) => { e.style.width = e.dataset.w + '%'; }), 120);
}
S['budget-card'] = cards;
const init = () => document.querySelectorAll('[data-budget-card]').forEach((r) => cards(r));
if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init); else setTimeout(init);
})();
