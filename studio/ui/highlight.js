// Цветная подсветка кода (HTML, CSS, JS, Dart). Одно регулярное выражение на язык.
window.highlight = (() => {
  const esc = (s) => String(s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  const JS_KW = /\b(?:const|let|var|function|return|if|else|for|of|in|new|class|extends|import|export|from|async|await|true|false|null|undefined|this|typeof|try|catch|throw|switch|case|break)\b/;
  const RULES = {
    html: [['com', /<!--[\s\S]*?-->/], ['tag', /<\/?[a-zA-Z][\w-]*|\/?>/], ['attr', /[\w:-]+(?==)/], ['str', /"[^"]*"|'[^']*'/]],
    css: [['com', /\/\*[\s\S]*?\*\//], ['kw', /@[\w-]+/], ['var', /var\(--[\w-]+\)|--[\w-]+/], ['prop', /[\w-]+(?=\s*:)/],
      ['sel', /[.#][\w-]+(?=[^{};]*\{)/], ['num', /#[0-9a-fA-F]{3,8}\b|-?\d*\.?\d+(?:px|ms|s|%|em|rem|deg)?/], ['str', /"[^"]*"|'[^']*'/], ['p', /[{}();,]/]],
    js: [['com', /\/\/.*|\/\*[\s\S]*?\*\//], ['str', /`(?:\\.|[^`\\])*`|'(?:\\.|[^'\\])*'|"(?:\\.|[^"\\])*"/], ['kw', JS_KW], ['type', /\b[A-Z]\w*/],
      ['num', /\b\d+(?:\.\d+)?\b/], ['p', /=>|[{}()[\],;]/]],
    dart: [['com', /\/\/.*|\/\*[\s\S]*?\*\//], ['str', /'(?:\\.|[^'\\])*'|"(?:\\.|[^"\\])*"/],
      ['kw', /\b(?:import|class|extends|with|implements|final|const|return|if|else|for|in|switch|case|default|void|late|required|this|super|static|enum|async|await|true|false|null|new|override|typedef|get|set)\b/],
      ['type', /\b[A-Z]\w*/], ['attr', /\b[a-z_]\w*(?=\s*:(?!:))/], ['num', /\b\d+(?:\.\d+)?\b/], ['p', /=>|[{}()[\],;]/]],
  };
  const cache = {};
  return (src, lang) => {
    const rules = RULES[lang];
    src = String(src ?? '');
    if (!rules) return esc(src);
    const re = cache[lang] || (cache[lang] = new RegExp(rules.map((r) => '(' + r[1].source + ')').join('|'), 'g'));
    re.lastIndex = 0;
    let out = '', last = 0, m;
    while ((m = re.exec(src))) {
      if (!m[0]) { re.lastIndex++; continue; }
      out += esc(src.slice(last, m.index));
      const g = m.slice(1).findIndex((x) => x !== undefined);
      out += `<span class="k-${rules[g][0]}">${esc(m[0])}</span>`;
      last = re.lastIndex;
    }
    return out + esc(src.slice(last));
  };
})();
