/* Сгенерировано из library/_logos. Руками не менять: node tools/build.js */
/* Логотипы Студии: <i class="logo" data-logo="studio" data-kind="full" style="height:32px"></i> рисуется сам, в цветах темы (tokens.css). */
(function () {
  var L = /*DATA*/;
  function sLogo(id, kind) {
    var l = L[id];
    if (!l) return '';
    return l[kind || 'full'] || l.mark || l.full || '';
  }
  var n = 0;
  function draw(root) {
    (root || document).querySelectorAll('i.logo[data-logo]').forEach(function (e) {
      var key = e.dataset.logo + '/' + (e.dataset.kind || 'full');
      if (e.dataset.drawn === key) return;
      // id градиентов уникальные: несколько логотипов на одной странице не мешают друг другу
      var s = sLogo(e.dataset.logo, e.dataset.kind), k = 'lg' + (++n);
      s = s.replace(/id="([^"]+)"/g, 'id="' + k + '$1"').replace(/url\(#([^)]+)\)/g, 'url(#' + k + '$1)').replace(/href="#([^"]+)"/g, 'href="#' + k + '$1"');
      e.innerHTML = s;
      e.style.display = 'inline-flex';
      var svg = e.firstElementChild;
      if (svg) { svg.style.height = '100%'; svg.style.width = 'auto'; }
      e.dataset.drawn = key;
    });
  }
  window.SLogos = L;
  window.sLogo = sLogo;
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', function () { draw(); });
  else draw();
  window.sLogoDraw = draw;
})();
