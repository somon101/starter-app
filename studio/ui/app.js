// Студия: окно витрины. Данные берёт из программы (window.studio) или из catalog.js (веб-режим).
{
const desk = window.studio || null;
const $ = (id) => document.getElementById(id);
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

const IC = {
  palette: '<circle cx="12" cy="12" r="9"/><circle cx="8" cy="10" r="1.3"/><circle cx="12" cy="7.5" r="1.3"/><circle cx="16" cy="10" r="1.3"/>',
  box: '<rect x="4" y="9" width="16" height="7" rx="3.5"/>', motion: '<path d="M3 12h4l3-7 4 14 3-7h4"/>',
  screen: '<rect x="6" y="2" width="12" height="20" rx="3"/><path d="M10 18h4"/>', folder: '<path d="M3 6h6l2 2h10v11H3z"/>',
  shield: '<path d="M12 3l8 3v6c0 5-4 8-8 9-4-1-8-4-8-9V6z"/>', copy: '<rect x="8" y="8" width="12" height="12" rx="3"/><path d="M16 8V5a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v10a1 1 0 0 0 1 1h3"/>',
  check: '<path d="M5 12l5 5 9-10"/>', play: '<path d="M7 4l13 8-13 8z"/>', plus: '<path d="M12 5v14M5 12h14"/>', gear: '<circle cx="12" cy="12" r="3"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M5 5l2 2M17 17l2 2M5 19l2-2M17 7l2-2"/>',
  sync: '<path d="M20 11a8 8 0 0 0-14-5l-2 2M4 13a8 8 0 0 0 14 5l2-2M4 4v4h4M20 20v-4h-4"/>', up: '<path d="M12 19V5M6 11l6-6 6 6"/>', open: '<path d="M14 4h6v6M20 4l-9 9M18 14v6H4V6h6"/>',
};
document.head.insertAdjacentHTML('beforeend', '<style>' + Object.entries(IC).map(([k, p]) =>
  `.ic-${k}{--m:url("data:image/svg+xml,${encodeURIComponent(`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${p}</svg>`)}")}`).join('') + '</style>');
const ic = (k) => `<span class="ic ic-${k}"></span>`;

const SECTION_ICON = { 'Компоненты': 'box', 'Анимации': 'motion', 'Стилизация': 'motion', 'Шаблоны': 'screen' };
const SECTION_ORDER = ['Компоненты', 'Стилизация', 'Анимации', 'Шаблоны'];
const pref = (k, d) => { try { return localStorage.getItem('studio.' + k) || d; } catch { return d; } };
const setPref = (k, v) => { try { localStorage.setItem('studio.' + k, v); } catch {} };

const S = { cat: null, page: pref('page', 'button'), plat: pref('plat', 'html'), pv: pref('pv', 'dark'), tab: {}, upd: null, marks: {}, running: {} };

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
function pages() {
  const list = [{ id: 'colors', g: 'Основа', t: 'Цвета и размеры', i: 'palette' }];
  const secs = [...new Set(comps().map((c) => c.section))].sort((a, b) => (SECTION_ORDER.indexOf(a) + 99) % 99 - (SECTION_ORDER.indexOf(b) + 99) % 99 || a.localeCompare(b));
  for (const s of secs) comps().filter((c) => c.section === s).sort((a, b) => a.order - b.order || a.title.localeCompare(b.title))
    .forEach((c) => list.push({ id: c.id, g: s, t: c.title, i: SECTION_ICON[s] || 'box' }));
  list.push({ id: 'projects', g: 'Проекты', t: 'Проекты', i: 'folder' }, { id: 'rules', g: 'Проекты', t: 'Правила студии', i: 'shield' });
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
function previewDoc(c, v) {
  const { css, js } = webParts(c);
  return `<!DOCTYPE html><html data-theme="${S.pv}"><head><meta charset="utf-8">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap">
<style>${S.cat.tokens.css}
*{box-sizing:border-box}html,body{margin:0;min-height:100%}
body{min-height:100vh;display:flex;flex-wrap:wrap;gap:12px;align-items:center;justify-content:center;padding:24px;background:var(--bg);color:var(--ink);font-family:var(--font-family)}
${css}</style></head><body>${v.html}<script>${js.replace(/<\/script/gi, '<\\/script')}<\/script></body></html>`;
}

// ---------- код карточки ----------
function codeTabs(c, v) {
  if (S.plat === 'html') {
    const t = [['Пример', v.html]];
    if (c.web.css) t.push([c.web.css.file.split('/').pop(), c.web.css.code]);
    if (c.web.js) t.push([c.web.js.file.split('/').pop(), c.web.js.code]);
    t.push(['tokens.css', S.cat.tokens.css]);
    return t;
  }
  const t = [['Пример', v.dart]];
  if (c.flutter) t.push([c.flutter.file.split('/').pop(), c.flutter.code]);
  t.push(['tokens.dart', S.cat.tokens.dart]);
  t.push(['Файл для DartPad', window.dartProgram(S.cat, c, v.dart, S.pv)]);
  return t;
}

function card(c, v, k) {
  const key = `${c.id}:${k}:${S.plat}`;
  const tabs = codeTabs(c, v);
  const ti = Math.min(S.tab[key] || 0, tabs.length - 1);
  let stage;
  if (S.plat === 'html') {
    stage = `<iframe class="stage${S.pv === 'light' ? ' lt' : ''}" sandbox="allow-scripts" title="${esc(v.name)}" style="height:${c.wide ? 720 : c.height || 210}px" data-doc="${k}"></iframe>`;
  } else if (S.running[key]) {
    stage = `<iframe class="dartpad" src="https://dartpad.dev/?embed=true&theme=${S.pv}" data-dart="${k}" allow="clipboard-write" title="DartPad"></iframe>
      <div class="hint">${ic('play')}Нажмите <b>Run</b> справа вверху в DartPad: код компонента уже вставлен. Первый запуск 10–40 с.</div>`;
  } else {
    stage = `<div class="dart${S.pv === 'light' ? ' lt' : ''}"><div>Настоящий Flutter-виджет соберёт DartPad (нужен интернет)</div><div><button class="pill acc" data-run="${k}">${ic('play')}Запустить во Flutter</button></div></div>`;
  }
  return `<div class="card${c.wide || S.plat === 'dart' ? ' wide' : ''}">
    <div class="card-h">${esc(v.name)}<small>${esc(S.plat === 'html' ? (c.web.css ? c.web.css.file.replace(/\.css$/, '') : '') : (c.flutter ? c.flutter.file : ''))}</small></div>
    ${stage}
    <div class="code"><div class="code-b"><div class="tabs">${tabs.map((t, i) => `<button data-tab="${key}" data-i="${i}" class="${i === ti ? 'on' : ''}">${esc(t[0])}</button>`).join('')}</div>
      <button class="pill sm" data-copy="${k}">${ic('copy')}<span>Копировать</span></button></div>
      <pre><code data-code="${k}"></code></pre></div>
  </div>`;
}

// ---------- страницы ----------
function navHtml() {
  let g = '', h = '<div class="logo"><b>S</b>Студия</div>';
  for (const p of pages()) {
    if (p.g !== g) { g = p.g; h += `<div class="grp-t">${esc(g)}</div>`; }
    const m = S.marks[p.id];
    const tag = m ? `<span class="tag ${m === 'new' ? '' : 'mod'}">${m === 'new' ? 'новое' : 'обновлено'}</span>` : '';
    h += `<button class="nv${p.id === S.page ? ' on' : ''}" data-go="${esc(p.id)}">${ic(p.i)}<span class="lb">${esc(p.t)}</span>${tag}</button>`;
  }
  const s = S.cat.source;
  const where = s.kind === 'web' ? 'веб-режим (только просмотр)' : s.kind === 'bundled' ? 'копия внутри программы' : s.root;
  h += `<div class="src">Источник<b>${esc(where)}</b>${s.git ? `<span>ветка ${esc(s.branch)}</span>` : ''}${desk ? `<button class="pill sm" data-act="settings">${ic('gear')}Настройки</button>` : ''}</div>`;
  return h;
}

function updButton() {
  const b = $('upd');
  if (!desk || !S.cat.source.git) { b.hidden = true; return; }
  b.hidden = false;
  const n = S.upd && S.upd.ok ? S.upd.changes.length : 0;
  b.className = 'pill' + (n ? ' acc' : '');
  b.innerHTML = n ? `<span class="dot"></span>Обновление · ${n}` : `${ic('sync')}Проверить обновления`;
}

function render() {
  const all = pages();
  if (!all.some((p) => p.id === S.page)) S.page = 'button';
  if (!all.some((p) => p.id === S.page)) S.page = all[0].id;
  const p = all.find((x) => x.id === S.page);
  $('side').innerHTML = navHtml();
  $('ttl').textContent = p.t;
  document.title = p.t + ' · Студия';
  const isComp = !!comp(p.id);
  $('plat').style.display = isComp || p.id === 'colors' ? '' : 'none';
  $('pvt').style.display = isComp ? '' : 'none';
  document.querySelectorAll('[data-plat]').forEach((b) => b.classList.toggle('on', b.dataset.plat === S.plat));
  document.querySelectorAll('[data-pv]').forEach((b) => b.classList.toggle('on', b.dataset.pv === S.pv));
  updButton();
  const B = $('body');
  if (p.id === 'colors') B.innerHTML = colorsPage();
  else if (p.id === 'projects') B.innerHTML = projectsPage();
  else if (p.id === 'rules') B.innerHTML = `<p class="lead">Обязательны для каждого агента и каждого проекта. Файл <b>AGENTS.md</b> в корне Студии: дописывайте сами или просите агента.</p><div class="md">${md(S.cat.rules)}</div>`;
  else B.innerHTML = compPage(comp(p.id));
  fill();
}

function compPage(c) {
  const actions = desk && S.cat.source.kind === 'repo' ? `<button class="pill sm" data-open="library/${esc(c.id)}">${ic('open')}Открыть папку</button>` : '';
  return `<p class="lead">${esc(c.about)}</p>
    <div class="bar"><ul class="rules">${c.rules.map((r) => `<li>${esc(r)}</li>`).join('')}</ul>${actions}</div>
    ${c.uses.length ? `<p class="note">Использует: ${c.uses.map((u) => esc((comp(u) || {}).title || u)).join(', ')}</p>` : ''}
    <div class="grid${S.plat === 'dart' ? ' one' : ''}">${c.variants.map((v, k) => card(c, v, k)).join('') || '<div class="empty">В info.json нет вариантов</div>'}</div>`;
}

// вставляет код и превью после отрисовки (textContent — без разметки)
function fill() {
  const c = comp(S.page);
  const B = $('body');
  if (c) {
    B.querySelectorAll('[data-doc]').forEach((f) => { f.srcdoc = previewDoc(c, c.variants[+f.dataset.doc]); });
    B.querySelectorAll('[data-code]').forEach((el) => {
      const k = +el.dataset.code, key = `${c.id}:${k}:${S.plat}`, tabs = codeTabs(c, c.variants[k]);
      el.textContent = tabs[Math.min(S.tab[key] || 0, tabs.length - 1)][1];
    });
  }
  B.querySelectorAll('[data-tokcode]').forEach((el) => { el.textContent = S.plat === 'html' ? S.cat.tokens.css : S.cat.tokens.dart; });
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
    <div class="card"><div class="code" style="border:0"><div class="code-b"><div class="tabs"><button class="on">${S.plat === 'html' ? 'tokens.css' : 'tokens.dart'}</button></div>
      <button class="pill sm" data-copytok="1">${ic('copy')}<span>Копировать</span></button></div><pre><code data-tokcode="1"></code></pre></div></div>`;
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
    if (/^```/.test(l)) { flush(); const buf = []; while (++i < lines.length && !/^```/.test(lines[i])) buf.push(lines[i]); out.push(`<pre><code>${esc(buf.join('\n'))}</code></pre>`); continue; }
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
    <p class="note">«Принять» скачает эти изменения в папку Студии (git merge), и они сразу появятся здесь. Dart-код показывается через DartPad.</p>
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
  if (!silent) { b.disabled = true; b.innerHTML = ic('sync') + 'Проверяю…'; }
  S.upd = await desk.check();
  b.disabled = false;
  updButton();
  if (!silent) updDialog();
}

async function copy(text, btn) {
  try { await navigator.clipboard.writeText(text); if (btn) btn.lastChild.textContent = 'Скопировано'; else toast('Скопировано'); }
  catch { if (btn) btn.lastChild.textContent = 'Не удалось'; }
  if (btn) setTimeout(() => { btn.lastChild.textContent = 'Копировать'; }, 1500);
}

// ---------- события ----------
document.addEventListener('click', async (e) => {
  const t = e.target;
  const q = (s) => t.closest(s);
  let el;
  if ((el = q('[data-go]'))) { S.page = el.dataset.go; setPref('page', S.page); render(); $('main').scrollTop = 0; return; }
  if ((el = q('[data-plat]'))) { S.plat = el.dataset.plat; setPref('plat', S.plat); render(); return; }
  if ((el = q('[data-pv]'))) { S.pv = el.dataset.pv; setPref('pv', S.pv); S.running = {}; render(); return; }
  if ((el = q('[data-tab]'))) { S.tab[el.dataset.tab] = +el.dataset.i; render(); return; }
  if ((el = q('[data-run]'))) { S.running[`${S.page}:${el.dataset.run}:dart`] = true; render(); return; }
  if ((el = q('[data-copy]'))) {
    const c = comp(S.page), k = +el.dataset.copy, key = `${c.id}:${k}:${S.plat}`, tabs = codeTabs(c, c.variants[k]);
    copy(tabs[Math.min(S.tab[key] || 0, tabs.length - 1)][1], el); return;
  }
  if ((el = q('[data-copytok]'))) { copy(S.plat === 'html' ? S.cat.tokens.css : S.cat.tokens.dart, el); return; }
  if ((el = q('[data-tok]'))) { const n = el.dataset.tok; copy(S.plat === 'html' ? `var(--${n})` : `context.pal.${n}`); toast('Скопировано: ' + (S.plat === 'html' ? `var(--${n})` : `context.pal.${n}`)); return; }
  if ((el = q('[data-open]'))) { desk && desk.openPath(el.dataset.open); return; }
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
  e.preventDefault();
  const f = e.target;
  if (f.id === 'pf') {
    const name = $('pn').value.trim();
    if (!name) return;
    const r = await desk.createProject({ name, platform: f.querySelector('[name=pl]:checked').value, uses: [...f.querySelectorAll('[name=cp]:checked')].map((x) => x.value) });
    if (!r.ok) { $('perr').textContent = r.error; return; }
    closeLayer(); toast(`Проект «${name}» создан`); S.cat = await desk.catalog(); render();
  } else if (f.dataset.pr) {
    const inp = f.querySelector('input'), v = inp.value.trim();
    if (!v) return;
    const r = await desk.addRule(f.dataset.pr, v);
    if (!r.ok) { toast(r.error); return; }
    S.cat = await desk.catalog(); render();
  }
});
document.addEventListener('keydown', (e) => { if (e.key === 'Escape') closeLayer(); });

// DartPad: когда он готов, отправляем ему код варианта
window.addEventListener('message', (e) => {
  if (e.origin !== 'https://dartpad.dev' || !e.data || e.data.type !== 'ready') return;
  const f = [...document.querySelectorAll('iframe[data-dart]')].find((x) => x.contentWindow === e.source);
  const c = comp(S.page);
  if (!f || !c) return;
  f.contentWindow.postMessage({ type: 'sourceCode', sourceCode: window.dartProgram(S.cat, c, c.variants[+f.dataset.dart].dart, S.pv) }, 'https://dartpad.dev');
});

if (desk) {
  // агент поменял файлы в папке — перечитываем сразу
  desk.onChanged(async () => { const running = S.running; S.cat = await desk.catalog(); S.running = running; if (S.plat === 'html' || !Object.keys(running).length) render(); else $('side').innerHTML = navHtml(); });
  desk.onUpdates((u) => { const had = S.upd && S.upd.changes ? S.upd.changes.length : 0; S.upd = u; updButton(); if (u.changes.length && u.changes.length !== had) toast(`Пришло обновление: ${u.changes.length}`); });
}
load();
}
