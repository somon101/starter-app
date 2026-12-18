// Экран «Главная FinTrack». Сам находит <div data-screen-home="own|empty">.
// Звуки Студии: щелчок при смене счёта и «глаза», счёт суммы при смене счёта.
(() => {
const A = [
  { name: 'Личные деньги', label: 'Мои личные деньги', sum: 48250, held: 21400, month: 60000, pct: '2,1' },
  { name: 'Фонд', label: 'Баланс фонда', sum: 6000, held: 0, month: 6000, pct: '0,9' },
  { name: 'Наличные', label: 'На счёте', sum: 3500, held: 0, month: 0, pct: '0' },
  { name: 'Карта', label: 'На счёте', sum: 12800, held: 0, month: 0, pct: '0' },
];
const snd = (n) => { try { window.sSound && window.sSound(n); } catch (e) {} };
function screen(root) {
  if (root._d) return; root._d = 1;
  const empty = root.dataset.screenHome === 'empty';
  let cur = 0, hidden = false;
  root.innerHTML = `<div class="hscr"><div data-home-hero="own"></div><label class="hfind" data-home-search></label>
    <div class="hscr__sec"><b>Мои бюджеты</b><button>Все</button></div><div data-budget-card="${empty ? 'empty' : 'list'}"></div>
    <div class="hscr__sec"><b>Последние операции</b><button>Все</button></div><div data-txn-card="${empty ? 'empty' : 'list'}"></div></div>
    <div class="hscr__nav"><div data-home-nav="0"></div></div>`;
  const hero = root.querySelector('[data-home-hero]');
  const data = (i) => Object.assign({}, A[i], empty ? { sum: 0, held: 0, month: 0, pct: '0' } : {}, { hidden });
  const S = window.Studio || {};
  const put = (sel, id) => { const el = root.querySelector(sel); if (el && S[id]) S[id](el); };
  if (S['home-hero']) S['home-hero'](hero, data(cur));
  put('[data-home-search]', 'home-search'); put('[data-budget-card]', 'budget-card'); put('[data-txn-card]', 'txn-card'); put('[data-home-nav]', 'home-nav');
  [...root.querySelectorAll('.hscr>*')].forEach((c, i) => { c.classList.add('hscr__in'); c.style.animationDelay = i * 70 + 'ms'; });
  root.addEventListener('account', (e) => {
    const from = empty ? 0 : A[cur].sum; cur = e.detail.index;
    S['home-hero'](hero, data(cur), from); snd('tick'); setTimeout(() => snd('count'), 90);
  });
  root.addEventListener('menu', () => snd('tick'));
  root.addEventListener('click', (e) => {
    if (e.target.closest('.hhero__eye')) { hidden = !hidden; S['home-hero'](hero, data(cur)); snd('tick'); }
    else if (e.target.closest('.hhero__tile,.hscr__sec button')) snd('tick');
  });
  root.addEventListener('tab', () => snd('tick'));
  root.addEventListener('scan', () => snd('tick'));
}
const init = () => document.querySelectorAll('[data-screen-home]').forEach(screen);
if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init); else setTimeout(init);
})();
