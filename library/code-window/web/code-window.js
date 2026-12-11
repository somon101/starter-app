// Окно кода. Разметка: <div class="codewin" data-file="colors.css"><pre>код</pre></div>
// Скрипт сам добавит точки, имя файла, «Копировать всё», номера строк и подсветку.
// Закрытие (необязательно): добавьте data-close — появится ✕, окно шлёт событие 'close'.
(function () {
  const COPY = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="9" y="9" width="11" height="11" rx="3"/><path d="M5 15V6a2 2 0 0 1 2-2h9"/></svg>';
  const X = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><path d="M6 6l12 12M18 6L6 18"/></svg>';
  const esc = (s) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;');
  const RX = /(\/\*.*?\*\/|\/\/.*$)|(--[\w-]+)(?=\s*:)|(#[0-9A-Fa-f]{6,8}\b)|\b(static|const|final|class|import|return|double|int|void|var|let|function)\b|\b([A-Z][A-Za-z0-9]+)\b|(0x[0-9A-Fa-f]+|\b\d+(?:\.\d+)?(?:px|ms|s|%)?\b)|('[^']*'|"[^"]*")|(^\s*[:.\[\w][^{]*(?=\{\s*$))/g;
  function line(l) {
    let o = '', i = 0;
    l.replace(RX, (m, com, prop, hex, key, type, num, str, sel, at) => {
      o += esc(l.slice(i, at)); i = at + m.length;
      if (com) o += `<span class="c-com">${esc(m)}</span>`;
      else if (prop) o += `<span class="c-prop">${m}</span>`;
      else if (hex) o += `<span class="c-sw" style="background:${m}"></span><span class="c-str">${m}</span>`;
      else if (key) o += `<span class="c-key">${m}</span>`;
      else if (type) o += `<span class="c-type">${m}</span>`;
      else if (num) o += `<span class="c-num">${m}</span>`;
      else if (str) o += `<span class="c-str">${esc(m)}</span>`;
      else o += `<span class="c-sel">${esc(m)}</span>`;
      return m;
    });
    return o + esc(l.slice(i));
  }
  function mount(w) {
    if (w.dataset.ready) return; w.dataset.ready = '1';
    const src = (w.querySelector('pre') || w).textContent.replace(/^\n+|\s+$/g, '');
    const L = src.split('\n');
    w.innerHTML = `<div class="codewin__bar"><span class="codewin__dots"><i></i><i></i><i></i></span>
      <span class="codewin__file">${esc(w.dataset.file || 'код')}</span><span class="codewin__sp"></span>
      <button class="codewin__copy" type="button" aria-label="Копировать всё" title="Копировать всё">${COPY}<span>Копировать всё</span></button>${w.hasAttribute('data-close') ? `<button class="codewin__close" type="button" aria-label="Закрыть" title="Закрыть">${X}</button>` : ''}</div>
      <div class="codewin__body"><pre class="codewin__ln">${L.map((_, k) => k + 1).join('\n')}</pre><pre class="codewin__code">${L.map(line).join('\n')}</pre></div>`;
    w.querySelector('.codewin__copy').onclick = () => {
      navigator.clipboard && navigator.clipboard.writeText(src).catch(() => {});
      if (window.toast) window.toast('Скопировано: ' + (w.dataset.file || 'код'));
    };
    const x = w.querySelector('.codewin__close');
    if (x) x.onclick = () => w.dispatchEvent(new Event('close'));
  }
  const all = () => document.querySelectorAll('.codewin').forEach(mount);
  window.codeWindow = all;
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', all); else all();
})();
