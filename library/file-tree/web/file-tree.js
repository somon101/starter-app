// Дерево файлов: папки и файлы с линиями вложенности, поиск, метки происхождения.
// FileTree(элемент, { items, open, selected, search, legend, query, emptyText, onPick }).
// items: [{ name, children?: [...], mark?: 'studio' | 'edit' | 'agent' }].
// Разметка <div data-file-tree='{"items":[...]}'></div> оживает сама.
function FileTree(root, o) {
  const S = { open: new Set(o.open || []), sel: o.selected || null, q: '' };
  const TIP = { studio: 'из Студии', edit: 'из Студии, правили в проекте', agent: 'создал агент' };
  const I = {
    dir: '<svg class="ftr__ic" viewBox="0 0 24 24"><path d="M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/></svg>',
    open: '<svg class="ftr__ic ftr__ic--open" viewBox="0 0 24 24"><path d="M3 7a2 2 0 0 1 2-2h4l2 2h7a2 2 0 0 1 2 2v1H8.5a2 2 0 0 0-1.9 1.4L4 19.5A2 2 0 0 1 3 18z"/><path d="M6.6 11.4A2 2 0 0 1 8.5 10H21a1 1 0 0 1 1 1.3l-2.2 7.1a2 2 0 0 1-1.9 1.6H5a1 1 0 0 1-1-1.3z" style="opacity:.6"/></svg>',
    file: '<svg class="ftr__ic" viewBox="0 0 24 24"><path d="M6 3h8l4 4v14H6z"/><path d="M14 3v4h4"/></svg>',
    code: '<svg class="ftr__ic" viewBox="0 0 24 24"><path d="M8 8l-4 4 4 4M16 8l4 4-4 4"/></svg>',
    img: '<svg class="ftr__ic" viewBox="0 0 24 24"><rect x="4" y="4" width="16" height="16" rx="2"/><circle cx="9" cy="9" r="1.5"/><path d="M20 15l-5-5-9 9"/></svg>',
  };
  const esc = s => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/"/g, '&quot;');
  const isDir = n => Array.isArray(n.children);
  const sort = a => [...a].sort((x, y) => isDir(y) - isDir(x));
  const count = n => isDir(n) ? n.children.reduce((s, c) => s + (isDir(c) ? count(c) : 1), 0) : 1;
  (function link(list, p) { list.forEach(n => { n.path = p ? p + '/' + n.name : n.name; n.dir = p; if (isDir(n)) link(n.children, n.path); }); })(o.items || [], '');
  const icon = n => isDir(n) ? (S.open.has(n.path) ? I.open : I.dir) : /\.(dart|js|ts|css|html|json|ya?ml)$/.test(n.name) ? I.code : /\.(png|jpe?g|svg|gif|webp)$/.test(n.name) ? I.img : I.file;
  const hl = t => { const q = S.q; const i = q ? t.toLowerCase().indexOf(q) : -1; return i < 0 ? esc(t) : esc(t.slice(0, i)) + '<mark>' + esc(t.slice(i, i + q.length)) + '</mark>' + esc(t.slice(i + q.length)); };
  function row(n, dep, anc, last, flat) {
    const x = 8 + dep * 22;
    let g = '';
    anc.forEach((a, k) => { if (!a) g += '<i class="ftr__v" style="left:' + (16 + k * 22) + 'px"></i>'; });
    if (dep > 0) { const lx = 16 + (dep - 1) * 22; if (!last) g += '<i class="ftr__v" style="left:' + lx + 'px"></i>'; g += '<i class="ftr__e" style="left:' + lx + 'px"></i>'; }
    const mark = n.mark ? '<span class="ftr__dot ftr__dot--' + n.mark + '" title="' + TIP[n.mark] + '"></span>' : '';
    const num = isDir(n) ? '<span class="ftr__n">' + count(n) + '</span>' : '';
    return '<button class="ftr__row' + (S.sel === n.path ? ' is-on' : '') + '" style="--x:' + x + 'px" data-p="' + esc(n.path) + '"' + (isDir(n) ? ' aria-expanded="' + S.open.has(n.path) + '"' : '') + '>' + g + icon(n) +
      '<span class="ftr__nm">' + hl(n.name) + (flat && n.dir ? '<small>' + esc(n.dir) + '/</small>' : '') + '</span>' + mark + num + '</button>';
  }
  function find(p, list = o.items) { for (const n of list) { if (n.path === p) return n; if (isDir(n)) { const r = find(p, n.children); if (r) return r; } } return null; }
  function list() {
    let h = '';
    if (!(o.items || []).length) return '<div class="ftr__empty"><b>0 файлов</b>' + esc(o.emptyText || 'Здесь появятся файлы, когда агент сделает первый коммит.') + '</div>';
    if (S.q) {
      const all = []; (function walk(l) { l.forEach(n => { if (n.name.toLowerCase().includes(S.q)) all.push(n); if (isDir(n)) walk(n.children); }); })(o.items);
      return all.map(n => row(n, 0, [], true, true)).join('') || '<div class="ftr__empty"><b>Найдено 0</b>Ищите по имени файла или папки.</div>';
    }
    (function walk(l, dep, anc) { const s = sort(l); s.forEach((n, j) => { const last = j === s.length - 1; h += row(n, dep, anc, last); if (isDir(n) && S.open.has(n.path)) walk(n.children, dep + 1, dep > 0 ? [...anc, last] : []); }); })(o.items, 0, []);
    return h;
  }
  const marks = new Set(); (function w(l) { (l || []).forEach(n => { if (n.mark) marks.add(n.mark); if (isDir(n)) w(n.children); }); })(o.items);
  root.innerHTML = '<div class="ftr">' +
    (o.search ? '<div class="ftr__search"><label><svg width="15" height="15" viewBox="0 0 24 24"><circle cx="11" cy="11" r="6"/><path d="M20 20l-4.5-4.5"/></svg><input placeholder="' + esc(o.placeholder || 'Найти файл') + '" value="' + esc(o.query || '') + '"></label></div>' : '<div></div>') +
    '<div class="ftr__list" role="tree"></div>' +
    (o.legend && marks.size ? '<div class="ftr__legend">' + ['studio', 'edit', 'agent'].filter(m => marks.has(m)).map(m => '<span><i class="ftr__dot ftr__dot--' + m + '"></i>' + TIP[m] + '</span>').join('') + '</div>' : '<div></div>') + '</div>';
  const box = root.querySelector('.ftr__list'), inp = root.querySelector('input');
  const draw = () => { box.innerHTML = list(); };
  if (inp) { S.q = inp.value.trim().toLowerCase(); inp.addEventListener('input', () => { S.q = inp.value.trim().toLowerCase(); draw(); }); }
  box.addEventListener('click', e => {
    const b = e.target.closest('.ftr__row'); if (!b) return;
    const n = find(b.dataset.p);
    if (isDir(n) && !S.q) { if (S.open.has(n.path) && S.sel === n.path) S.open.delete(n.path); else S.open.add(n.path); }
    S.sel = n.path; draw(); box.querySelector('[data-p="' + CSS.escape(n.path) + '"]')?.focus();
    o.onPick && o.onPick(n.path, n);
  });
  box.addEventListener('keydown', e => {
    const rows = [...box.querySelectorAll('.ftr__row')], i = rows.indexOf(document.activeElement); if (i < 0) return;
    const n = find(rows[i].dataset.p);
    if (e.key === 'ArrowDown') rows[i + 1]?.focus();
    else if (e.key === 'ArrowUp') rows[i - 1]?.focus();
    else if (e.key === 'ArrowRight' && isDir(n) && !S.open.has(n.path)) { S.open.add(n.path); draw(); box.querySelector('[data-p="' + CSS.escape(n.path) + '"]').focus(); }
    else if (e.key === 'ArrowLeft' && isDir(n) && S.open.has(n.path)) { S.open.delete(n.path); draw(); box.querySelector('[data-p="' + CSS.escape(n.path) + '"]').focus(); }
    else return;
    e.preventDefault();
  });
  draw();
}

document.querySelectorAll('[data-file-tree]').forEach((el) => FileTree(el, JSON.parse(el.dataset.fileTree || '{}')));
