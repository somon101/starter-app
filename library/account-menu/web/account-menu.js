// Меню счетов. Сама находит <div data-account-menu="Имя счёта">; «open» в data-open открывает список.
// Событие "account" (всплывает), detail = {index, name}. Вручную: Studio['account-menu'](элемент).
(() => {
const S = window.Studio = window.Studio || {};
const ACC = [['Личные деньги', 'wallet', 48250], ['Фонд', 'gift', 6000], ['Наличные', 'banknote', 3500], ['Карта', 'card', 12800]];
const rub = (n) => Math.round(n).toLocaleString('ru-RU').replace(/\s/g, ' ') + ' ₽';
function menu(root) {
  if (root._m) return; root._m = 1;
  let cur = Math.max(0, ACC.findIndex((a) => a[0] === root.dataset.accountMenu));
  const draw = () => {
    root.innerHTML = `<button class="amenu__pick" aria-expanded="false" aria-haspopup="listbox"><span>${ACC[cur][0]}</span><i class="sicon" data-icon="chevron-down" data-size="18"></i></button>
    <div class="amenu__list" role="listbox">${ACC.map((a, i) => `<button role="option" data-i="${i}" class="${i === cur ? 'on' : ''}"><i class="sicon amenu__ic" data-icon="${a[1]}" data-size="16"></i><span>${a[0]}</span><em>${rub(a[2])}</em></button>`).join('')}</div>`;
    window.sIconDraw && window.sIconDraw(root);
  };
  draw();
  const pick = () => root.querySelector('.amenu__pick'), list = () => root.querySelector('.amenu__list');
  const open = (o) => { list().classList.toggle('open', o); pick().setAttribute('aria-expanded', o); };
  root.addEventListener('click', (e) => {
    e.stopPropagation();
    const b = e.target.closest('[data-i]');
    if (b) {
      const i = +b.dataset.i; open(false);
      if (i !== cur) { cur = i; draw(); root.dispatchEvent(new CustomEvent('account', { detail: { index: i, name: ACC[i][0] }, bubbles: true })); }
      return;
    }
    if (e.target.closest('.amenu__pick')) { const o = !list().classList.contains('open'); open(o); root.dispatchEvent(new CustomEvent('menu', { detail: o, bubbles: true })); }
  });
  document.addEventListener('click', () => open(false));
  if (root.dataset.open != null) open(true);
}
S['account-menu'] = menu;
const init = () => document.querySelectorAll('[data-account-menu]').forEach(menu);
if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init); else setTimeout(init);
})();
