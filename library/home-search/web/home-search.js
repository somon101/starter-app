// Строка поиска. Сама находит <label class="hfind" data-home-search="текст">: рисует значок и поле.
(() => {
const S = window.Studio = window.Studio || {};
const search = (r) => {
  if (r._d) return; r._d = 1;
  r.innerHTML = `<i class="sicon" data-icon="search" data-size="20"></i><input type="search" placeholder="Поиск операций" aria-label="Поиск операций" value="${(r.dataset.homeSearch || '').replace(/"/g, '&quot;')}">`;
  window.sIconDraw && window.sIconDraw(r);
};
S['home-search'] = search;
const init = () => document.querySelectorAll('[data-home-search]').forEach(search);
if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init); else setTimeout(init);
})();
