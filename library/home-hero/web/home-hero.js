// Шапка счёта. Сама находит <div data-home-hero="own|fund|empty|hidden">.
// Вручную: Studio['home-hero'](элемент, {name,label,sum,held,month,pct,hidden}, былаСумма) — рисует и докручивает сумму.
// Выбор счёта: внутри лежит <div data-account-menu>, его рисует компонент «Меню счетов».
(() => {
const S = window.Studio = window.Studio || {};
const ic = (n, s, c) => `<i class="sicon ${c || ''}" data-icon="${n}" data-size="${s}"></i>`;
const rub = (n) => (n < 0 ? '−' : '') + Math.round(Math.abs(n)).toLocaleString('ru-RU').replace(/\s/g, ' ') + ' ₽';
const PRE = {
  own: { name: 'Личные деньги', label: 'Мои личные деньги', sum: 48250, held: 21400, month: 60000, pct: '2,1' },
  fund: { name: 'Фонд', label: 'Баланс фонда', sum: 6000, held: 0, month: 6000, pct: '0,9' },
  empty: { name: 'Наличные', label: 'На счёте', sum: 0, held: 0, month: 0, pct: '0' },
  hidden: { name: 'Личные деньги', label: 'Мои личные деньги', sum: 48250, held: 21400, month: 60000, pct: '2,1', hidden: true },
};
const TILES = [['arrow-right', 'Расход', 'hhero__f1'], ['arrow-right', 'Доход', 'hhero__f2'], ['sort', 'Перевод', ''], ['apps', 'Ещё', '']];
const still = () => matchMedia('(prefers-reduced-motion: reduce)').matches;
function hero(root, d, from) {
  d = Object.assign({ hidden: false }, typeof d === 'string' ? PRE[d] : d);
  const acc = root.querySelector('[data-account-menu]');
  root.innerHTML = `<div class="hhero"><div class="hhero__top"><button class="hhero__me"><span class="hhero__av hhero__g">${ic('user', 24)}</span><span><small>Добрый день</small><b>Мария</b></span></button>
  <button class="hhero__bell hhero__g" title="Уведомления" aria-label="Уведомления">${ic('bell', 20)}</button></div>
  <div class="hhero__acc"></div>
  <div class="hhero__bal"><small>${d.label}</small><div class="hhero__row"><div class="hhero__sum"></div><button class="hhero__eye" title="${d.hidden ? 'Показать сумму' : 'Скрыть сумму'}" aria-label="Скрыть сумму">${ic(d.hidden ? 'eye-off' : 'eye', 22)}</button></div>
  <div class="hhero__delta">${d.month ? `<span class="hhero__chip">+${rub(d.month)}</span><span class="hhero__chip">+${d.pct}%</span><span>за месяц</span>` : '<span>В этом месяце 0 доходов. Нажмите «Доход».</span>'}</div></div>
  <div class="hhero__tiles">${TILES.map(([i, t, f]) => `<button class="hhero__tile hhero__g">${ic(i, 22, f)}<span>${t}</span></button>`).join('')}</div></div>`;
  const slot = root.querySelector('.hhero__acc');
  if (acc) slot.appendChild(acc); else slot.innerHTML = `<div data-account-menu="${d.name}"></div>`;
  if (S['account-menu']) S['account-menu'](slot.firstElementChild);
  window.sIconDraw && window.sIconDraw(root);
  const el = root.querySelector('.hhero__sum');
  if (d.hidden) el.textContent = '••••••';
  else if (from == null || still()) el.textContent = rub(d.sum);
  else {
    const t0 = performance.now(), step = (t) => { const k = Math.min(1, (t - t0) / 650), e = 1 - (1 - k) ** 3; el.textContent = rub(from + (d.sum - from) * e); if (k < 1) requestAnimationFrame(step); };
    requestAnimationFrame(step);
  }
  root._d = d;
}
S['home-hero'] = hero;
const init = () => document.querySelectorAll('[data-home-hero]').forEach((r) => { if (!r._d) hero(r, r.dataset.homeHero || 'own'); });
if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init); else setTimeout(init);
})();
