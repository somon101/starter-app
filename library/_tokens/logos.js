/* Сгенерировано из library/_logos. Руками не менять: node tools/build.js */
/* Логотипы Студии: <i class="logo" data-logo="studio" data-kind="full" style="height:32px"></i> рисуется сам, в цветах темы (tokens.css). */
(function () {
  var L = {
    "studio": {"name":"Студия","full":"<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 132 32\"><rect width=\"32\" height=\"32\" rx=\"9\" style=\"fill:var(--brand)\"/><g style=\"fill:var(--onBrand)\"><rect x=\"8\" y=\"8\" width=\"7\" height=\"7\" rx=\"2\"/><circle cx=\"20.5\" cy=\"11.5\" r=\"3.6\"/><rect x=\"8\" y=\"17\" width=\"7\" height=\"7\" rx=\"2\"/><rect x=\"17\" y=\"17\" width=\"7\" height=\"7\" rx=\"2\" opacity=\".55\"/></g><text x=\"42\" y=\"23.5\" style=\"fill:var(--ink)\" font-family=\"Inter, system-ui, sans-serif\" font-size=\"23\" font-weight=\"800\" letter-spacing=\"-0.7\">Студия</text></svg>","mark":"<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 32 32\"><rect width=\"32\" height=\"32\" rx=\"9\" style=\"fill:var(--brand)\"/><g style=\"fill:var(--onBrand)\"><rect x=\"8\" y=\"8\" width=\"7\" height=\"7\" rx=\"2\"/><circle cx=\"20.5\" cy=\"11.5\" r=\"3.6\"/><rect x=\"8\" y=\"17\" width=\"7\" height=\"7\" rx=\"2\"/><rect x=\"17\" y=\"17\" width=\"7\" height=\"7\" rx=\"2\" opacity=\".55\"/></g></svg>","app":"<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 64 64\"><defs><linearGradient id=\"g\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0\" style=\"stop-color:var(--brand)\"/><stop offset=\"1\" style=\"stop-color:var(--indigo)\"/></linearGradient></defs><rect width=\"64\" height=\"64\" rx=\"15\" fill=\"url(#g)\"/><g style=\"fill:var(--onBrand)\"><rect x=\"19\" y=\"19\" width=\"11\" height=\"11\" rx=\"3\"/><circle cx=\"39.5\" cy=\"24.5\" r=\"5.6\"/><rect x=\"19\" y=\"34\" width=\"11\" height=\"11\" rx=\"3\"/><rect x=\"34\" y=\"34\" width=\"11\" height=\"11\" rx=\"3\" opacity=\".55\"/></g></svg>"},
    "sample": {"name":"Пример","full":"<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 136 32\"><circle cx=\"16\" cy=\"16\" r=\"16\" style=\"fill:var(--teal)\"/><path d=\"M7 17.5c3-5 6-5 9 0s6 5 9 0\" style=\"fill:none;stroke:var(--onBrand);stroke-width:3;stroke-linecap:round\"/><circle cx=\"16\" cy=\"10\" r=\"2\" style=\"fill:var(--onBrand)\"/><text x=\"42\" y=\"23.5\" style=\"fill:var(--ink)\" font-family=\"Inter, system-ui, sans-serif\" font-size=\"23\" font-weight=\"800\" letter-spacing=\"-0.7\">Пример</text></svg>","mark":"<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 32 32\"><circle cx=\"16\" cy=\"16\" r=\"16\" style=\"fill:var(--teal)\"/><path d=\"M7 17.5c3-5 6-5 9 0s6 5 9 0\" style=\"fill:none;stroke:var(--onBrand);stroke-width:3;stroke-linecap:round\"/><circle cx=\"16\" cy=\"10\" r=\"2\" style=\"fill:var(--onBrand)\"/></svg>","app":"<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 64 64\"><defs><linearGradient id=\"g\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0\" style=\"stop-color:var(--teal)\"/><stop offset=\"1\" style=\"stop-color:var(--cyan)\"/></linearGradient></defs><rect width=\"64\" height=\"64\" rx=\"15\" fill=\"url(#g)\"/><path d=\"M17 35c5-8 10-8 15 0s10 8 15 0\" style=\"fill:none;stroke:var(--onBrand);stroke-width:4.5;stroke-linecap:round\"/><circle cx=\"32\" cy=\"24\" r=\"3.2\" style=\"fill:var(--onBrand)\"/></svg>"}
  };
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
