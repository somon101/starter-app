/* Сгенерировано из library/_icons. Руками не менять: node tools/build.js */
/* Иконки Студии: sIcon('plus', 24) — строка <svg>; <i class="sicon" data-icon="plus"></i> рисуется сама. Цвет — currentColor. */
(function () {
  var I = /*DATA*/;
  function sIcon(name, size) {
    var s = size || 24, d = I[name];
    if (!d) return '';
    return '<svg width="' + s + '" height="' + s + '" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' + d + '</svg>';
  }
  function draw(root) {
    (root || document).querySelectorAll('i.sicon[data-icon]').forEach(function (e) {
      if (e.dataset.drawn === e.dataset.icon) return;
      e.innerHTML = sIcon(e.dataset.icon, parseFloat(e.dataset.size) || 24);
      e.dataset.drawn = e.dataset.icon;
      e.style.display = 'inline-flex';
    });
  }
  window.SIcons = I;
  window.sIcon = sIcon;
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', function () { draw(); });
  else draw();
  window.sIconDraw = draw;
})();
