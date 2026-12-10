// Студия: окно витрины. Данные берёт из программы (window.studio) или из catalog.js (веб-режим).
{
const desk = window.studio || null;
const $ = (id) => document.getElementById(id);
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const hl = window.highlight;

const IC = {
  palette: '<circle cx="12" cy="12" r="9"/><circle cx="8" cy="10" r="1.3"/><circle cx="12" cy="7.5" r="1.3"/><circle cx="16" cy="10" r="1.3"/>',
  box: '<rect x="4" y="9" width="16" height="7" rx="3.5"/>', motion: '<path d="M3 12h4l3-7 4 14 3-7h4"/>',
  screen: '<rect x="6" y="2" width="12" height="20" rx="3"/><path d="M10 18h4"/>', folder: '<path d="M3 6h6l2 2h10v11H3z"/>',
  shield: '<path d="M12 3l8 3v6c0 5-4 8-8 9-4-1-8-4-8-9V6z"/>', copy: '<rect x="8" y="8" width="12" height="12" rx="3"/><path d="M16 8V5a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v10a1 1 0 0 0 1 1h3"/>',
  check: '<path d="M5 12l5 5 9-10"/>', play: '<path d="M7 4l13 8-13 8z"/>', plus: '<path d="M12 5v14M5 12h14"/>', gear: '<circle cx="12" cy="12" r="3"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M5 5l2 2M17 17l2 2M5 19l2-2M17 7l2-2"/>',
  sync: '<path d="M20 11a8 8 0 0 0-14-5l-2 2M4 13a8 8 0 0 0 14 5l2-2M4 4v4h4M20 20v-4h-4"/>', up: '<path d="M12 19V5M6 11l6-6 6 6"/>', open: '<path d="M14 4h6v6M20 4l-9 9M18 14v6H4V6h6"/>',
  code: '<path d="M8 7l-5 5 5 5M16 7l5 5-5 5"/>', x: '<path d="M6 6l12 12M18 6L6 18"/>', newc: '<rect x="4" y="4" width="16" height="16" rx="5"/><path d="M12 8v8M8 12h8"/>',
};
document.head.insertAdjacentHTML('beforeend', '<style>' + Object.entries(IC).map(([k, p]) =>
  `.ic-${k}{--m:url("data:image/svg+xml,${encodeURIComponent(`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${p}</svg>`)}")}`).join('') + '</style>');
const ic = (k) => `<span class="ic ic-${k}"></span>`;
window.studioIcon = ic;

const SECTION_ICON = { 'Компоненты': 'box', 'Анимации': 'motion', 'Стилизация': 'motion', 'Шаблоны': 'screen' };
const SECTION_ORDER = ['Компоненты', 'Стилизация', 'Анимации', 'Шаблоны'];
const pref = (k, d) => { try { return localStorage.getItem('studio.' + k) || d; } catch { return d; } };
const setPref = (k, v) => { try { localStorage.setItem('studio.' + k, v); } catch {} };
const FLUTTER_BASE = desk ? 'studio://repo/previews/flutter/' : new URL('../../previews/flutter/', location.href).href;

const S = { cat: null, page: pref('page', 'button'), plat: pref('plat', 'html'), pv: pref('pv', 'dark'), open: {}, upd: null, marks: {} };
window.Studio = S;

// ---------- данные ----------
async function load() {
  try {
    S.cat = desk ? await desk.catalog() : { ...window.STUDIO_CATALOG, source: { kind: 'web' } };
  } catch (e) {
    $('body').innerHTML = `<p class="err">Не удалось прочитать Студию: ${esc(e.message)}</p>`;
    return;
  }
  if (!S.cat || !S.cat.tokens) { $('body').innerHTML = '<p class="err">Нет каталога. Запустите: node tools/build.js</p>'; return; }
  render();
}
const comps = () => S.cat.components;
const comp = (id) => comps().find((c) => c.id === id);
function sections() {
  return [...new Set(comps().map((c) => c.section))].sort((a, b) => (SECTION_ORDER.indexOf(a) + 99) % 99 - (SECTION_ORDER.indexOf(b) + 99) % 99 || a.localeCompare(b));
}
function pages() {
  const list = [{ id: 'colors', g: 'Основа', t: 'Цвета и размеры', i: 'palette' }];
  for (const s of sections()) comps().filter((c) => c.section === s).sort((a, b) => a.order - b.order || a.title.localeCompare(b.title))
    .forEach((c) => list.push({ id: c.id, g: s, t: c.title, i: SECTION_ICON[s] || 'box' }));
  list.push({ id: 'projects', g: 'Проекты', t: 'Проекты', i: 'folder' }, { id: 'rules', g: 'Проекты', t: 'Правила студии', i: 'shield' });
  if (desk) list.push({ id: 'new', g: '', t: 'Новый компонент', i: 'newc', hidden: true });
  return list;
}

// ---------- превью HTML ----------
function webParts(c, seen = new Set()) {
  if (seen.has(c.id)) return { css: '', js: '' };
  seen.add(c.id);
  let css = '', js = '';
  for (const u of c.uses || []) { const d = comp(u); if (d) { const r = webParts(d, seen); css += r.css; js += r.js; } }
  if (c.web.css) css += '\n' + c.web.css.code;
  if (c.web.js) js += '\n;' + c.web.js.code;
  return { css, js };
}
function previewDoc(c, html, theme, parts) {
  const { css, js } = parts || webParts(c);
  return `<!DOCTYPE html><html data-theme="${theme}"><head><meta charset="utf-8">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap">
<style>${S.cat.tokens.css}
*{box-sizing:border-box}html,body{margin:0;min-height:100%}
body{min-height:100vh;display:flex;flex-wrap:wrap;gap:12px;align-items:center;justify-content:center;padding:20px;background:var(--bg);color:var(--ink);font-family:var(--font-family)}
${css}</style></head><body>${html}<script>${js.replace(/<\/script/gi, '<\\/script')}<\/script></body></html>`;
}
window.studioPreviewDoc = previewDoc;

// ---------- Flutter-превью: собрано ли ----------
function flutterState(c) {
  const pv = S.cat.flutterPreview;
  if (!pv || !pv.components[c.id]) return 'none';
  return pv.components[c.id] === c.dartHash ? 'ok' : 'stale';
}

// ---------- карточка ----------
function tabsOf(c, v) {
  const t = [['Описание', null, null], ['HTML', v.html, 'html']];
  if (c.web.css) t.push(['CSS', c.web.css.code, 'css']);
  if (c.web.js) t.push(['JS', c.web.js.code, 'js']);
  t.push(['Dart', v.dart, 'dart']);
  if (c.flutter) t.push([c.flutter.file.split('/').pop(), c.flutter.code, 'dart']);
  return t;
}
const stageH = (c) => (c.wide ? 720 : c.height || 252);

function cardHtml(c, v, k) {
  const key = `${c.id}:${k}`;
  const t = S.open[key];
  const tabs = tabsOf(c, v);
  const cur = tabs.find((x) => x[0] === t) || tabs[0];
  const head = `<div class="ch"><span class="nm">${esc(v.name)}</span>${S.plat === 'dart' && flutterState(c) === 'stale' ? '<span class="tag mod">устарело</span>' : ''}<span class="sp"></span>
    ${t ? `${cur[1] != null ? `<button class="icb" data-copy="${key}" title="Копировать" aria-label="Копировать">${ic('copy')}</button>` : ''}<button class="icb" data-close="${key}" title="Закрыть" aria-label="Закрыть">${ic('x')}</button>`
      : `<button class="pill sm" data-code="${key}">${ic('code')}Код</button>`}</div>`;
  const back = t ? `<div class="back" style="height:${stageH(c)}px"><div class="tabs">${tabs.map((x) => `<button data-tab="${key}" data-t="${esc(x[0])}" class="${x[0] === cur[0] ? 'on' : ''}">${esc(x[0])}</button>`).join('')}</div>
    <div class="pane">${cur[1] == null ? infoHtml(c) : `<pre><code>${hl(cur[1], cur[2])}</code></pre>`}</div></div>` : '';
  return `<div class="card${c.wide ? ' wide' : ''}" data-card="${key}">${head}${back}<div class="stagebox" data-k="${k}"${t ? ' hidden' : ''}></div></div>`;
}

function infoHtml(c) {
  const files = [c.web.css && c.web.css.file, c.web.js && c.web.js.file, c.flutter && c.flutter.file].filter(Boolean);
  return `<div class="info"><p>${esc(c.about)}</p>
    ${c.rules.length ? `<b>Правила</b><ul>${c.rules.map((r) => `<li>${esc(r)}</li>`).join('')}</ul>` : ''}
    ${c.uses.length ? `<p>Использует: ${c.uses.map((u) => esc((comp(u) || {}).title || u)).join(', ')}</p>` : ''}
    <small>Файлы: library/${esc(c.id)}/info.json, ${files.map((f) => esc(f.replace(`library/${c.id}/`, ''))).join(', ')}</small></div>`;
}

// создаёт живой элемент в карточке (один раз; при открытии кода он не пересоздаётся)
function makeStage(c, v, k) {
  const h = stageH(c);
  if (S.plat === 'html') {
    const f = document.createElement('iframe');
    f.className = 'stage';
    f.setAttribute('sandbox', 'allow-scripts');
    f.title = v.name;
    f.style.height = h + 'px';
    f.srcdoc = previewDoc(c, v.html, S.pv);
    return f;
  }
  const d = document.createElement('div');
  d.className = 'fstage';
  d.style.height = h + 'px';
  const st = flutterState(c);
  if (st === 'none') {
    d.innerHTML = `<div class="fmsg">${ic('sync')}<b>Flutter-превью ещё не собрано</b><span>Соберётся в GitHub Actions за 2–3 минуты после отправки, затем «Проверить обновления → Принять».</span></div>`;
    return d;
  }
  d.innerHTML = '<div class="fmsg"><span class="spin"></span></div>';
  queueMicrotask(() => window.StudioFlutter.mount(FLUTTER_BASE, d, { c: c.id, v: k, theme: S.pv })
    .then(() => { const m = d.querySelector('.fmsg'); if (m) m.remove(); })
    .catch((e) => { d.innerHTML = `<div class="fmsg"><b>Flutter-превью недоступно</b><span>${esc(desk ? e.message : 'Откройте Студию в программе для ПК.')}</span></div>`; }));
  return d;
}

function redrawCard(key) {
  const [id, k] = key.split(':');
  const c = comp(id), old = document.querySelector(`[data-card="${CSS.escape(key)}"]`);
  if (!c || !old) return;
  const stage = old.querySelector('.stagebox');
  const tmp = document.createElement('div');
  tmp.innerHTML = cardHtml(c, c.variants[+k], +k);
  const nc = tmp.firstElementChild;
  stage.hidden = !!S.open[key];
  nc.querySelector('.stagebox').replaceWith(stage);
  old.replaceWith(nc);
}

// ---------- страницы ----------
function navHtml() {
  let g = '', h = '<div class="logo"><b>S</b>Студия</div>';
  for (const p of pages()) {
    if (p.hidden) continue;
    if (p.g !== g) {
      if (p.g === 'Проекты') h += newBtn();
      g = p.g; h += `<div class="grp-t">${esc(g)}</div>`;
    }
    const m = S.marks[p.id];
    const tag = m ? `<span class="tag ${m === 'new' ? '' : 'mod'}">${m === 'new' ? 'новое' : 'обновлено'}</span>` : '';
    h += `<button class="nv${p.id === S.page ? ' on' : ''}" data-go="${esc(p.id)}">${ic(p.i)}<span class="lb">${esc(p.t)}</span>${tag}</button>`;
  }
  const s = S.cat.source;
  const where = s.kind === 'web' ? 'веб-режим (только просмотр)' : s.kind === 'bundled' ? 'копия внутри программы' : s.root;
  h += `<div class="src">Источник<b>${esc(where)}</b>${s.git ? `<span>ветка ${esc(s.branch)}</span>` : ''}${desk ? `<button class="pill sm" data-act="settings">${ic('gear')}Настройки</button>` : ''}</div>`;
  return h;
}
function newBtn() {
  return desk && S.cat.source.kind === 'repo' ? `<button class="nv add${S.page === 'new' ? ' on' : ''}" data-go="new">${ic('newc')}<span class="lb">Новый компонент</span></button>` : '';
}

function updButton() {
  const b = $('upd');
  if (!desk || !S.cat.source.git) { b.hidden = true; return; }
  b.hidden = false;
  const n = S.upd && S.upd.ok ? S.upd.changes.length : 0;
  b.className = n ? 'pill acc' : 'icb big';
  b.title = n ? '' : 'Проверить обновления';
  b.setAttribute('aria-label', n ? 'Обновление' : 'Проверить обновления');
  b.innerHTML = n ? `<span class="dot"></span>Обновление · ${n}` : ic('sync');
}

function render() {
  window.StudioFlutter && window.StudioFlutter.sweep(true);
  const all = pages();
  if (!all.some((p) => p.id === S.page)) S.page = 'button';
  if (!all.some((p) => p.id === S.page)) S.page = all[0].id;
  const p = all.find((x) => x.id === S.page);
  $('side').innerHTML = navHtml();
  $('ttl').textContent = p.t;
  document.title = p.t + ' · Студия';
  const c = comp(p.id);
  $('acts').innerHTML = c && desk && S.cat.source.kind === 'repo'
    ? `<button class="pill" data-edit="${esc(c.id)}">${ic('code')}Изменить</button><button class="pill" data-open="library/${esc(c.id)}">${ic('open')}Открыть папку</button>` : '';
  $('plat').style.display = c || p.id === 'colors' ? '' : 'none';
  $('pvt').style.display = c ? '' : 'none';
  document.querySelectorAll('[data-plat]').forEach((b) => b.classList.toggle('on', b.dataset.plat === S.plat));
  document.querySelectorAll('[data-pv]').forEach((b) => b.classList.toggle('on', b.dataset.pv === S.pv));
  updButton();
  const B = $('body');
  if (p.id === 'colors') { B.innerHTML = colorsPage(); B.querySelector('[data-tokcode]').innerHTML = hl(S.plat === 'html' ? S.cat.tokens.css : S.cat.tokens.dart, S.plat === 'html' ? 'css' : 'dart'); }
  else if (p.id === 'projects') B.innerHTML = projectsPage();
  else if (p.id === 'rules') B.innerHTML = `<p class="lead">Обязательны для каждого агента и каждого проекта. Файл <b>AGENTS.md</b> в корне Студии: дописывайте сами или просите агента.</p><div class="md">${md(S.cat.rules)}</div>`;
  else if (p.id === 'new') window.StudioEditor.render(B, S, desk);
  else compPage(B, c);
}

function compPage(B, c) {
  const note = S.plat === 'dart' && flutterState(c) === 'stale'
    ? '<p class="note">Dart-код изменился, а Flutter-превью ещё старое: новое соберётся в GitHub Actions. Код во вкладках уже новый.</p>' : '';
  B.innerHTML = `${note}<div class="grid">${c.variants.map((v, k) => cardHtml(c, v, k)).join('') || '<div class="empty">В info.json нет вариантов</div>'}</div>`;
  B.querySelectorAll('.stagebox').forEach((box) => { const k = +box.dataset.k; box.append(makeStage(c, c.variants[k], k)); });
}

function colorsPage() {
  const t = S.cat.tokens.json;
  const light = (h) => { const x = h.replace('#', ''); const n = parseInt(x.slice(0, 6), 16); return ((n >> 16) * 299 + ((n >> 8) & 255) * 587 + (n & 255) * 114) / 1000 > 140; };
  return `<p class="lead">Источник: <b>tokens/tokens.json</b>. Из него собираются <b>tokens.css</b> (сайт) и <b>tokens.dart</b> (Flutter) в library/_tokens/. Нажмите на цвет, чтобы скопировать его имя для ${S.plat === 'html' ? 'HTML' : 'Dart'}. Слева тёмная тема, справа светлая.</p>
    <div class="sw">${Object.entries(t.color).map(([k, v]) => `<button class="swc" data-tok="${esc(k)}"><div class="halves">
      <div style="background:${esc(v.dark)};color:${light(v.dark) ? '#000' : '#fff'}">${esc(v.dark)}</div>
      <div style="background:${esc(v.light)};color:${light(v.light) ? '#000' : '#fff'}">${esc(v.light)}</div></div>
      <p><b>${esc(k)}</b>${esc(v.use || '')}</p></button>`).join('')}</div>
    <div class="kv">${Object.entries(t.radius).map(([k, v]) => `<span>Скругление ${esc(k)} <b>${esc(v)}</b></span>`).join('')}
      ${Object.entries(t.space).map(([k, v]) => `<span>Отступ ${esc(k)} <b>${esc(v)}</b></span>`).join('')}
      <span>Шрифт <b>${esc(t.font.family)}</b></span><span>Анимация <b>${esc(t.motion.normal)} мс</b></span></div>
    <div class="card"><div class="ch"><span class="nm">${S.plat === 'html' ? 'tokens.css' : 'tokens.dart'}</span><span class="sp"></span><button class="icb" data-copytok="1" title="Копировать">${ic('copy')}</button></div>
      <div class="pane" style="max-height:420px"><pre><code data-tokcode="1"></code></pre></div></div>`;
}

function projectsPage() {
  const can = desk && S.cat.source.kind === 'repo';
  const pr = S.cat.projects;
  return `<p class="lead">Проект берёт компоненты из Студии и добавляет свои правила. Агент проекта читает сначала <b>AGENTS.md</b> Студии, потом <b>projects/имя/RULES.md</b>.</p>
    <div class="bar">${can ? `<button class="pill acc" data-act="newproj">${ic('plus')}Новый проект</button>` : ''}
      ${can && S.cat.source.git ? `<button class="pill" data-act="push">${ic('up')}Отправить проекты в GitHub</button>` : ''}
      ${!can ? '<p class="note">Создавать проекты можно в программе Студии с подключённой папкой репозитория.</p>' : ''}</div>
    ${pr.length ? `<div class="grid">${pr.map((p) => `<div class="card proj"><h3>${esc(p.name)}${p.platform ? `<small>${esc(p.platform)}</small>` : ''}</h3>
      <div class="note">Компоненты из Студии</div>
      <div class="chips">${p.uses.map((u) => `<span>${esc((comp(u) || {}).title || u)}</span>`).join('') || '<span>пока нет</span>'}</div>
      <div class="md">${md(p.rules)}</div>
      ${can ? `<form class="addr" data-pr="${esc(p.id)}"><input type="text" placeholder="Новое правило проекта" aria-label="Новое правило"><button class="pill">Добавить</button></form>
      <div class="bar"><button class="pill sm" data-open="projects/${esc(p.id)}">${ic('open')}Открыть папку</button></div>` : ''}</div>`).join('')}</div>`
    : '<div class="empty">Проектов пока 0. Нажмите «Новый проект»: создастся папка projects/имя с правилами и списком компонентов.</div>'}`;
}

// маленький Markdown: заголовки, списки, код, абзацы
function md(src) {
  const out = [];
  const lines = String(src || '').replace(/\r/g, '').split('\n');
  const inline = (s) => esc(s).replace(/`([^`]+)`/g, '<code>$1</code>').replace(/\*\*([^*]+)\*\*/g, '<b>$1</b>');
  let list = null, para = [];
  const flush = () => { if (para.length) { out.push(`<p>${inline(para.join(' '))}</p>`); para = []; } if (list) { out.push(`<${list.t}>${list.items.map((i) => `<li>${inline(i)}</li>`).join('')}</${list.t}>`); list = null; } };
  for (let i = 0; i < lines.length; i++) {
    const l = lines[i];
    if (/^```/.test(l)) { flush(); const lang = l.slice(3).trim(); const buf = []; while (++i < lines.length && !/^```/.test(lines[i])) buf.push(lines[i]); out.push(`<pre><code>${hl(buf.join('\n'), lang)}</code></pre>`); continue; }
    let m;
    if ((m = l.match(/^(#{1,3})\s+(.*)/))) { flush(); out.push(`<h${m[1].length}>${inline(m[2])}</h${m[1].length}>`); continue; }
    if ((m = l.match(/^\s*([-*]|\d+\.)\s+(.*)/))) { if (para.length) { out.push(`<p>${inline(para.join(' '))}</p>`); para = []; } const t = /\d/.test(m[1]) ? 'ol' : 'ul'; if (!list || list.t !== t) { flush(); list = { t, items: [] }; } list.items.push(m[2]); continue; }
    if (!l.trim()) { flush(); continue; }
    if (list) flush();
    para.push(l.trim());
  }
  flush();
  return out.join('');
}

// ---------- окна ----------
function toast(t) { document.querySelectorAll('.stoast').forEach((x) => x.remove()); const e = document.createElement('div'); e.className = 'stoast'; e.textContent = t; document.body.append(e); setTimeout(() => e.remove(), 2600); }
window.studioToast = toast;
const closeLayer = () => { $('layer').innerHTML = ''; };
const dialog = (html) => { $('layer').innerHTML = `<div class="ov" data-act="close"><div class="dlg" role="dialog">${html}</div></div>`; };

function updDialog() {
  const u = S.upd;
  if (!u || !u.ok) { dialog(`<h2>Обновления</h2><p class="err">${esc(u && u.error ? u.error : 'Не удалось проверить.')}</p><div class="row-end"><button class="pill" data-act="close">Закрыть</button></div>`); return; }
  if (!u.changes.length) { dialog(`<h2>Обновлений нет</h2><p class="note">Ветка ${esc(S.cat.source.branch)} совпадает с GitHub.</p><div class="row-end"><button class="pill" data-act="close">Закрыть</button></div>`); return; }
  const kindName = { new: 'новое', mod: 'изменено', del: 'удалено' };
  dialog(`<h2>Пришли изменения · ${u.behind} ${u.behind === 1 ? 'коммит' : 'коммитов'}</h2>
    <div class="cm">${u.commits.slice(0, 6).map((c) => `<span><b>${esc(c.msg)}</b> · ${esc(c.who)}, ${esc(c.when)} · ${esc(c.hash)}</span>`).join('')}</div>
    ${u.changes.map((g) => `<div class="chg"><em class="${g.kind}">${kindName[g.kind]}</em><div><b>${esc(g.key.startsWith('c:') ? ((comp(g.title) || {}).title || g.title) : g.title)}</b><small>${esc(g.files.slice(0, 4).join(', '))}${g.files.length > 4 ? ' …' : ''}</small></div></div>`).join('')}
    <p class="note">«Принять» скачает эти изменения в папку Студии (git merge), и они сразу появятся здесь.</p>
    <p class="err" id="uerr"></p>
    <div class="row-end"><button class="pill" data-act="close">Позже</button><button class="pill acc" data-act="accept">${ic('check')}Принять</button></div>`);
}

function settingsDialog() {
  const s = S.cat.source;
  dialog(`<h2>Настройки</h2>
    <p class="note">Сейчас: <b>${esc(s.kind === 'bundled' ? 'копия внутри программы (без обновлений)' : s.root)}</b>${s.git ? ' · ветка ' + esc(s.branch) : ''}</p>
    <p class="note">Чтобы видеть изменения агентов и принимать обновления, Студии нужна папка репозитория (git). Выберите уже скачанную папку или скачайте заново.</p>
    <div class="bar"><button class="pill" data-act="choose">${ic('folder')}Выбрать папку</button>${s.kind === 'repo' ? `<button class="pill" data-open="">${ic('open')}Открыть текущую</button>` : ''}</div>
    <div class="addr"><input type="text" id="curl" value="https://github.com/somon101/starter-app.git" aria-label="Адрес репозитория"><button class="pill" data-act="clone">Скачать</button></div>
    <p class="note">Для закрытого репозитория git спросит вход в GitHub (на Windows: окно Git Credential Manager). Нужен установленный git.</p>
    <p class="err" id="serr"></p>
    <div class="row-end">${s.kind === 'repo' ? '<button class="pill" data-act="reset">Отключить папку</button>' : ''}<button class="pill acc" data-act="close">Готово</button></div>`);
}

function projDialog() {
  dialog(`<form id="pf" style="display:grid;gap:14px"><h2>Новый проект</h2>
    <input type="text" id="pn" placeholder="Название, например «Искра»" aria-label="Название" required>
    <div class="note">Платформа</div>
    <div class="opts">${['Flutter', 'Сайт', 'Flutter + сайт', 'Python backend'].map((x, i) => `<label><input type="radio" name="pl" value="${x}"${i ? '' : ' checked'}>${x}</label>`).join('')}</div>
    <div class="note">Что взять из Студии</div>
    <div class="opts">${comps().map((c) => `<label><input type="checkbox" name="cp" value="${esc(c.id)}" checked>${esc(c.title)}</label>`).join('')}</div>
    <p class="note">Создастся папка projects/имя/ с project.json (что взято) и RULES.md (свои правила). Правила Студии подключаются сами.</p>
    <p class="err" id="perr"></p>
    <div class="row-end"><button type="button" class="pill" data-act="close">Отмена</button><button class="pill acc">Создать</button></div></form>`);
  $('pn').focus();
}

async function check(silent) {
  if (!desk) return;
  const b = $('upd');
  if (!silent) { b.disabled = true; b.classList.add('busy'); }
  S.upd = await desk.check();
  b.disabled = false; b.classList.remove('busy');
  updButton();
  if (!silent) updDialog();
}

async function copy(text, btn) {
  try { await navigator.clipboard.writeText(text); if (btn) { btn.classList.add('ok'); setTimeout(() => btn.classList.remove('ok'), 1200); } else toast('Скопировано'); }
  catch { toast('Не удалось скопировать'); }
}
window.studioCopy = copy;
window.studioReload = async (page) => { S.cat = await desk.catalog(); if (page) { S.page = page; setPref('page', page); } render(); };

// ---------- события ----------
document.addEventListener('click', async (e) => {
  const t = e.target;
  const q = (s) => t.closest(s);
  let el;
  if ((el = q('[data-go]'))) { S.page = el.dataset.go; setPref('page', S.page); render(); $('main').scrollTop = 0; return; }
  if ((el = q('[data-plat]'))) { S.plat = el.dataset.plat; setPref('plat', S.plat); render(); return; }
  if ((el = q('[data-pv]'))) { S.pv = el.dataset.pv; setPref('pv', S.pv); render(); return; }
  if ((el = q('[data-code]'))) { S.open[el.dataset.code] = 'Описание'; redrawCard(el.dataset.code); return; }
  if ((el = q('[data-close]'))) { delete S.open[el.dataset.close]; redrawCard(el.dataset.close); return; }
  if ((el = q('[data-tab]'))) { S.open[el.dataset.tab] = el.dataset.t; redrawCard(el.dataset.tab); return; }
  if ((el = q('[data-copy]'))) {
    const [id, k] = el.dataset.copy.split(':'), c = comp(id), tabs = tabsOf(c, c.variants[+k]);
    const cur = tabs.find((x) => x[0] === S.open[el.dataset.copy]) || tabs[0];
    copy(cur[1], el); return;
  }
  if ((el = q('[data-copytok]'))) { copy(S.plat === 'html' ? S.cat.tokens.css : S.cat.tokens.dart, el); return; }
  if ((el = q('[data-tok]'))) { const n = el.dataset.tok, txt = S.plat === 'html' ? `var(--${n})` : `context.pal.${n}`; await copy(txt, el); toast('Скопировано: ' + txt); return; }
  if ((el = q('[data-open]'))) { desk && desk.openPath(el.dataset.open); return; }
  if ((el = q('[data-edit]'))) { window.StudioEditor.edit(el.dataset.edit); S.page = 'new'; render(); return; }
  if (q('#upd')) { if (S.upd && S.upd.ok && S.upd.changes.length) updDialog(); else check(false); return; }
  if (!(el = q('[data-act]'))) return;
  const a = el.dataset.act;
  if (a === 'close') { if (t === el || el.tagName === 'BUTTON') closeLayer(); return; }
  if (a === 'settings') return settingsDialog();
  if (a === 'newproj') return projDialog();
  if (a === 'accept') {
    el.disabled = true;
    const before = new Set(comps().map((c) => c.id));
    const changes = S.upd.changes;
    const r = await desk.accept();
    if (!r.ok) { $('uerr').textContent = 'Не получилось: ' + r.error; el.disabled = false; return; }
    S.upd = null; closeLayer();
    S.cat = await desk.catalog();
    for (const g of changes) if (g.key.startsWith('c:')) S.marks[g.title] = before.has(g.title) ? 'mod' : 'new';
    const first = changes.find((g) => g.key.startsWith('c:') && comp(g.title));
    if (first) S.page = first.title;
    render(); toast('Изменения приняты');
    return;
  }
  if (a === 'choose') { const r = await desk.chooseRepo(); if (r.ok) { closeLayer(); await load(); check(true); } else if (r.error) $('serr').textContent = r.error; return; }
  if (a === 'clone') {
    el.disabled = true; el.textContent = 'Скачиваю…';
    const r = await desk.cloneRepo($('curl').value.trim());
    if (r.ok) { closeLayer(); await load(); toast('Репозиторий скачан'); check(true); } else { $('serr').textContent = r.error; el.disabled = false; el.textContent = 'Скачать'; }
    return;
  }
  if (a === 'reset') { await desk.resetRepo(); closeLayer(); load(); return; }
  if (a === 'push') {
    el.disabled = true;
    const r = await desk.pushProjects();
    el.disabled = false;
    toast(r.ok ? (r.nothing ? 'Нечего отправлять: всё уже в GitHub' : 'Проекты отправлены в GitHub') : 'Ошибка: ' + r.error);
  }
});

document.addEventListener('submit', async (e) => {
  const f = e.target;
  if (f.id !== 'pf' && !f.dataset.pr) return;
  e.preventDefault();
  if (f.id === 'pf') {
    const name = $('pn').value.trim();
    if (!name) return;
    const r = await desk.createProject({ name, platform: f.querySelector('[name=pl]:checked').value, uses: [...f.querySelectorAll('[name=cp]:checked')].map((x) => x.value) });
    if (!r.ok) { $('perr').textContent = r.error; return; }
    closeLayer(); toast(`Проект «${name}» создан`); S.cat = await desk.catalog(); render();
  } else {
    const inp = f.querySelector('input'), v = inp.value.trim();
    if (!v) return;
    const r = await desk.addRule(f.dataset.pr, v);
    if (!r.ok) { toast(r.error); return; }
    S.cat = await desk.catalog(); render();
  }
});
document.addEventListener('keydown', (e) => { if (e.key === 'Escape') closeLayer(); });

if (desk) {
  // агент поменял файлы в папке — перечитываем сразу (редактор нового компонента не трогаем)
  desk.onChanged(async () => { S.cat = await desk.catalog(); if (S.page === 'new') $('side').innerHTML = navHtml(); else render(); });
  desk.onUpdates((u) => { const had = S.upd && S.upd.changes ? S.upd.changes.length : 0; S.upd = u; updButton(); if (u.changes.length && u.changes.length !== had) toast(`Пришло обновление: ${u.changes.length}`); });
}
load();
}
