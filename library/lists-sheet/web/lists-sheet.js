// Шторка «Списки»: нажатие переносит галочку и шлёт событие «ls-pick» с id списка в detail. Нужен icons.js.
(() => {
  document.addEventListener('click', (e) => {
    const r = e.target.closest('.ls .row');
    if (!r) return;
    const ls = r.closest('.ls');
    ls.querySelectorAll('.row > .on').forEach((x) => { x.innerHTML = ''; });
    const on = r.querySelector('.on');
    if (on) { on.innerHTML = '<i class="sicon" data-icon="check" data-size="18"></i>'; if (window.sIconDraw) sIconDraw(on); }
    ls.dispatchEvent(new CustomEvent('ls-pick', { bubbles: true, detail: r.dataset.id || '' }));
  });
})();
