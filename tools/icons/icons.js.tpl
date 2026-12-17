/* Сгенерировано из library/_icons. Руками не менять: node tools/build.js */
/* Иконки Студии: sIcon('plus', 24) — строка <svg>; <i class="sicon" data-icon="plus"></i> рисуется сама. Цвет — currentColor.
   Цветная (вид «Мягкие»): sIcon('plus', 24, true) или <i class="sicon" data-icon="plus" data-color></i>, цвета из токенов. */
(function () {
  var I = /*DATA*/;
  var C = /*SOFT*/;
  function sIcon(name, size, color) {
    var s = size || 24, d = (color ? C : I)[name];
    if (!d) return '';
    return '<svg width="' + s + '" height="' + s + '" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' + d + '</svg>';
  }
  function draw(root) {
    (root || document).querySelectorAll('i.sicon[data-icon]').forEach(function (e) {
      var k = e.dataset.icon + (e.hasAttribute('data-color') ? ':c' : '');
      if (e.dataset.drawn === k) return;
      e.innerHTML = sIcon(e.dataset.icon, parseFloat(e.dataset.size) || 24, e.hasAttribute('data-color'));
      e.dataset.drawn = k;
      e.style.display = 'inline-flex';
    });
  }
  window.SIcons = I;
  window.SIconsColor = C;
  window.sIcon = sIcon;
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', function () { draw(); });
  else draw();
  window.sIconDraw = draw;
})();
