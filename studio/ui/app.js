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
  code: '<path d="M8 7l-5 5 5 5M16 7l5 5-5 5"/>', help: '<circle cx="12" cy="12" r="9.5"/><path d="M9.5 9.5a2.5 2.5 0 1 1 3.5 2.3c-.7.3-1 .9-1 1.7M12 17h.01"/>',
  mock: '<rect x="3" y="4" width="18" height="16" rx="3"/><path d="M3 9h18M8 9v11"/>', chev: '<path d="M6 9l6 6 6-6"/>', chevu: '<path d="M6 15l6-6 6 6"/>',
  edit: '<path d="M4 20h4L19 9l-4-4L4 16v4z"/>', back: '<path d="M15 5l-7 7 7 7"/>', fwd: '<path d="M9 5l7 7-7 7"/>', pc: '<rect x="3" y="4" width="18" height="12" rx="2"/><path d="M8 20h8M12 16v4"/>',
  tablet: '<rect x="4" y="3" width="16" height="18" rx="2"/>', phone: '<rect x="7" y="2" width="10" height="20" rx="2.5"/>', chat: '<path d="M4 5h16v11H9l-5 4z"/>', x: '<path d="M6 6l12 12M18 6L6 18"/>', newc: '<rect x="4" y="4" width="16" height="16" rx="5"/><path d="M12 8v8M8 12h8"/>',
};
document.head.insertAdjacentHTML('beforeend', '<style>' + Object.entries(IC).map(([k, p]) =>
  `.ic-${k}{--m:url("data:image/svg+xml,${encodeURIComponent(`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${p}</svg>`)}")}`).join('') + '</style>');
const ic = (k) => `<span class="ic ic-${k}"></span>`;
window.studioIcon = ic;
document.getElementById('helpb').innerHTML = ic('help');

const SECTION_ICON = { 'Компоненты': 'box', 'Анимации': 'motion', 'Стилизация': 'motion', 'Шаблоны': 'screen' };
const SECTION_ORDER = ['Компоненты', 'Стилизация', 'Анимации', 'Шаблоны'];
const pref = (k, d) => { try { return localStorage.getItem('studio.' + k) || d; } catch { return d; } };
const setPref = (k, v) => { try { localStorage.setItem('studio.' + k, v); } catch {} };
const FLUTTER_BASE = desk ? 'studio://repo/previews/flutter/' : new URL('../../previews/flutter/', location.href).href;

const S = { cat: null, page: pref('page', 'button'), plat: pref('plat', 'html'), pv: pref('pv', 'dark'), open: {}, upd: null, marks: {}, fBuilt: null, vsel: {}, cs: 'u', ask: null };
try { S.marks = JSON.parse(sessionStorage.getItem('studio.marks') || '{}'); sessionStorage.removeItem('studio.marks'); } catch {}
// Flutter-движок грузится один раз. Пришла новая сборка превью — перезапускаем окно, иначе новые экраны не появятся.
function flutterFresh() {
  const built = S.cat.flutterPreview && S.cat.flutterPreview.built;
  if (!S.fBuilt || !built || built === S.fBuilt) return true;
  try { sessionStorage.setItem('studio.marks', JSON.stringify(S.marks)); } catch {}
  setPref('page', S.page);
  location.reload();
  return false;
}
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
  const list = [{ id: 'colors', g: 'Основа', t: 'Цвета', i: 'palette' }, { id: 'sizes', g: 'Основа', t: 'Размеры', i: 'box' }];
  for (const s of sections()) comps().filter((c) => c.section === s).sort((a, b) => a.order - b.order || a.title.localeCompare(b.title))
    .forEach((c) => list.push({ id: c.id, g: s, t: c.title, i: SECTION_ICON[s] || 'box' }));
  list.push({ id: 'projects', g: 'Проекты', t: 'Проекты', i: 'folder' }, { id: 'rules', g: 'Проекты', t: 'Правила студии', i: 'shield' },
    { id: 'mockups', g: 'Проекты', t: 'Макеты', i: 'mock' });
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
${c.phone ? 'body{display:block;padding:0;scrollbar-width:none}body::-webkit-scrollbar{display:none}' : ''}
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
const stageH = (c) => (c.phone ? 692 : c.wide ? 720 : c.height || 252);

function cardHtml(c, v, k) {
  const key = `${c.id}:${k}`;
  const t = S.open[key];
  const tabs = tabsOf(c, v);
  const cur = tabs.find((x) => x[0] === t) || tabs[0];
  const multi = c.variants.length > 1;
  const many = c.variants.length >= 5;
  const title = !multi ? `<span class="nm">${esc(v.name)}</span>`
    : many ? `<button class="vddb" data-vdd="${esc(c.id)}" aria-haspopup="listbox" aria-label="Вариант"><span>${esc(v.name)}</span><em>${k + 1} из ${c.variants.length}</em>${ic('chev')}</button>`
    : `<div class="vw"><div class="vs" role="tablist">${c.variants.map((x, i) => `<button role="tab" data-vsel="${esc(c.id)}" data-k="${i}" class="${i === k ? 'on' : ''}" aria-selected="${i === k}">${esc(x.name)}</button>`).join('')}</div><span class="vf l"><button data-vscroll="-1" aria-label="Назад">${ic('back')}</button></span><span class="vf r"><button data-vscroll="1" aria-label="Дальше">${ic('fwd')}</button></span></div>`;
  const stale = S.plat === 'dart' && flutterState(c) === 'stale' && !t;
  const head = `<div class="ch${multi ? ' multi' : ''}">${title}<span class="sp"></span>
    ${t ? `${cur[1] != null ? `<button class="icb" data-copy="${key}" title="Копировать" aria-label="Копировать">${ic('copy')}</button>` : ''}<button class="icb" data-close="${key}" title="Закрыть" aria-label="Закрыть">${ic('x')}</button>`
      : `<button class="icb" data-code="${key}" title="Код" aria-label="Код">${ic('code')}</button>`}</div>${stale ? '<button class="sdot" title="Flutter-превью обновляется" aria-label="Flutter-превью обновляется"><i></i><span>Flutter-превью обновляется</span></button>' : ''}`;
  const back = t ? `<div class="back" style="height:${stageH(c)}px"><div class="tabs">${tabs.map((x) => `<button data-tab="${key}" data-t="${esc(x[0])}" class="${x[0] === cur[0] ? 'on' : ''}">${esc(x[0])}</button>`).join('')}</div>
    <div class="pane">${cur[1] == null ? infoHtml(c) : `<pre><code>${hl(cur[1], cur[2])}</code></pre>`}</div></div>` : '';
  return `<div class="card${c.wide ? ' wide' : ''}${c.phone ? ' phone' : ''}" data-card="${key}">${head}${back}<div class="stagebox" data-k="${k}"${t ? ' hidden' : ''}></div></div>`;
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
  if (c.phone) {
    const fr = document.createElement('div');
    fr.className = 'pframe';
    const bg = S.cat.tokens.json.color.bg[S.pv], ink = S.cat.tokens.json.color.ink[S.pv];
    fr.innerHTML = `<div class="notch"></div><div class="psb" style="background:${bg};color:${ink}"><span>9:41</span><span>5G</span></div>`;
    fr.append(makeScreen(c, v, k, 626));
    return fr;
  }
  return makeScreen(c, v, k, stageH(c));
}
function makeScreen(c, v, k, h) {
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
  if (!S.fBuilt) S.fBuilt = S.cat.flutterPreview.built;
  queueMicrotask(() => window.StudioFlutter.mount(FLUTTER_BASE, d, { c: c.id, v: k, theme: S.pv, phone: !!c.phone })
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

// переключение варианта в одной карточке: меняется только живой элемент, размер карточки тот же
function switchVariant(id, k) {
  const c = comp(id), old = document.querySelector(`[data-card^="${CSS.escape(id)}:"]`);
  if (!c || !old || !c.variants[k]) return;
  const prev = old.dataset.card;
  S.vsel[id] = k;
  const key = `${id}:${k}`;
  if (S.open[prev]) { S.open[key] = S.open[prev]; delete S.open[prev]; }
  const tmp = document.createElement('div');
  tmp.innerHTML = cardHtml(c, c.variants[k], k);
  const nc = tmp.firstElementChild, box = nc.querySelector('.stagebox');
  box.append(makeStage(c, c.variants[k], k));
  old.replaceWith(nc);
  if (window.StudioFlutter && window.StudioFlutter.sweep) window.StudioFlutter.sweep();
  const b = nc.querySelector(`[data-vsel][data-k="${k}"]`);
  if (b) b.focus({ preventScroll: true });
}

// полоска вариантов: затемнение края и стрелки, выбранный — по центру
function vfade(sc) {
  const w = sc.parentElement;
  w.querySelector('.vf.l').classList.toggle('show', sc.scrollLeft > 2);
  w.querySelector('.vf.r').classList.toggle('show', sc.scrollLeft + sc.clientWidth < sc.scrollWidth - 2);
}
function vinit() {
  document.querySelectorAll('.vw > .vs:not([data-ok])').forEach((sc) => {
    sc.dataset.ok = '1';
    const on = sc.querySelector('.on');
    if (on) sc.scrollLeft = Math.max(0, on.offsetLeft - sc.clientWidth / 2 + on.offsetWidth / 2);
    vfade(sc);
  });
}
new MutationObserver(() => requestAnimationFrame(vinit)).observe(document.body, { childList: true, subtree: true });
document.addEventListener('scroll', (e) => { if (e.target.matches && e.target.matches('.vw > .vs')) vfade(e.target); if (!(e.target.closest && e.target.closest('#vmenu'))) closeVMenu(); }, true);
addEventListener('resize', () => { document.querySelectorAll('.vw > .vs').forEach(vfade); closeVMenu(); });
function closeVMenu() { const m = document.getElementById('vmenu'); if (m) m.remove(); document.querySelectorAll('.vddb.open').forEach((b) => b.classList.remove('open')); }
function openVMenu(b) {
  const id = b.dataset.vdd, c = comp(id); if (!c) return;
  const k = S.vsel[id] || 0, r = b.getBoundingClientRect();
  closeVMenu(); b.classList.add('open');
  const m = document.createElement('div'); m.id = 'vmenu'; m.setAttribute('role', 'listbox');
  m.innerHTML = c.variants.map((x, i) => `<button role="option" data-vsel="${esc(id)}" data-k="${i}" class="${i === k ? 'on' : ''}" aria-selected="${i === k}">${esc(x.name)}</button>`).join('');
  document.body.append(m);
  const h = m.offsetHeight, below = innerHeight - r.bottom - 8;
  m.style.left = Math.min(r.left, innerWidth - m.offsetWidth - 8) + 'px';
  m.style.top = (below >= h || below > r.top ? r.bottom + 6 : r.top - h - 6) + 'px';
  const on = m.querySelector('.on'); if (on) on.focus({ preventScroll: true });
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
    const disc = p.id === 'mockups' ? (S.cat.mockups || []).filter((x) => x.status === 'run').length : 0;
    const tag = disc && !m ? `<span class="tag mod" title="Обсуждаем">${disc}</span>` : m ? `<span class="tag ${m === 'new' ? '' : 'mod'}">${m === 'new' ? 'новое' : 'обновлено'}</span>` : '';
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
  if (!flutterFresh()) return;
  window.StudioFlutter && window.StudioFlutter.sweep(true);
  const all = pages();
  if (!all.some((p) => p.id === S.page)) S.page = 'button';
  if (!all.some((p) => p.id === S.page)) S.page = all[0].id;
  const p = all.find((x) => x.id === S.page);
  $('side').innerHTML = navHtml();
  $('ttl').textContent = p.t;
  document.title = p.t + ' · Студия';
  const c = comp(p.id);
  const repo = desk && S.cat.source.kind === 'repo';
  $('acts').innerHTML = c && repo
    ? `<button class="pill" data-edit="${esc(c.id)}">${ic('code')}Изменить</button><button class="pill" data-open="library/${esc(c.id)}">${ic('open')}Открыть папку</button>`
    : p.id === 'rules' && repo ? `<button class="pill acc add" data-rnew="1">${ic('plus')}Правило</button>`
    : p.id === 'colors' || p.id === 'sizes' ? `<button class="pill" data-tcode="${p.id}">${ic('code')}Код</button>` : '';
  $('helpb').dataset.page = p.id;
  closeHelp();
  $('plat').style.display = c || p.id === 'colors' || p.id === 'sizes' ? '' : 'none';
  $('pvt').style.display = c ? '' : 'none';
  document.querySelectorAll('[data-plat]').forEach((b) => b.classList.toggle('on', b.dataset.plat === S.plat));
  document.querySelectorAll('[data-pv]').forEach((b) => b.classList.toggle('on', b.dataset.pv === S.pv));
  updButton();
  const B = $('body');
  if (p.id === 'colors') B.innerHTML = colorsPage();
  else if (p.id === 'sizes') B.innerHTML = sizesPage();
  else if (p.id === 'projects') B.innerHTML = projectsPage();
  else if (p.id === 'rules') rulesPage(B);
  else if (p.id === 'mockups') mockupsPage(B);
  else if (p.id === 'new') window.StudioEditor.render(B, S, desk);
  else compPage(B, c);
}

function compPage(B, c) {
  const note = S.plat === 'dart' && flutterState(c) === 'stale'
    ? '<p class="note">Dart-код изменился, а Flutter-превью ещё старое: новое соберётся в GitHub Actions. Код во вкладках уже новый.</p>' : '';
  const sel = Math.min(S.vsel[c.id] || 0, Math.max(0, c.variants.length - 1));
  const card = c.variants.length ? cardHtml(c, c.variants[sel], sel) : '<div class="empty">В info.json нет вариантов</div>';
  B.innerHTML = `${note}<div class="grid${c.phone ? ' phones' : ''}">${card}</div>`;
  B.querySelectorAll('.stagebox').forEach((box) => { const k = +box.dataset.k; box.append(makeStage(c, c.variants[k], k)); });
}

// ---------- цвета и размеры ----------
const isLight = (h) => { const x = h.replace('#', ''); const n = parseInt(x.slice(0, 6), 16); return ((n >> 16) * 299 + ((n >> 8) & 255) * 587 + (n & 255) * 114) / 1000 > 140; };
const colorName = (k) => (S.plat === 'html' ? `var(--${k})` : `context.pal.${k}`);
function halvesHtml(d, l) {
  const h = (c, w) => `<button class="hx" data-n="${esc(c)}" data-w="${w}" style="background:${esc(c)};color:${isLight(c) ? '#000' : '#fff'}"><span>${esc(c)}</span>${ic('copy')}</button>`;
  return `<div class="halves">${h(d, 'тёмная тема')}${h(l, 'светлая тема')}</div>`;
}
// живой пример, где стоит цвет (в тёмной теме)
function colorExample(k, t) {
  const c = (n) => (t.color[n] || {}).dark || '#888';
  const chip = (txt, col) => `<span class="xchip" style="background:${col}22;color:${col}">${esc(txt)}</span>`;
  const E = {
    bg: `<span class="xbox" style="background:${c('bg')};border:1px solid ${c('line')}">весь экран</span>`,
    card: `<span class="xbox" style="background:${c('card')};border:1px solid ${c('line')}">Карточка</span>`,
    card2: `<span class="xbox" style="background:${c('card')}">карточка <i style="background:${c('card2')}">внутри</i></span>`,
    ink: `<b style="color:${c('ink')};font-size:14px">Купить молоко</b>`,
    mut: `<span style="color:${c('mut')}">Сегодня, 18:00</span>`,
    line: `<span class="xrows" style="color:${c('mut')}"><span>Строка 1</span><span style="border-color:${c('line')}">Строка 2</span></span>`,
    accent: `<span class="xbtn" style="background:${c('accent')};color:${c('onAccent')}">Сохранить</span>`,
    onAccent: `<span class="xbtn" style="background:${c('accent')};color:${c('onAccent')}">текст на кнопке</span>`,
    ok: chip('готово', c('ok')),
    bad: chip('просрочено', c('bad')) + `<span style="color:${c('bad')};font-weight:600;font-size:12px">Удалить</span>`,
    run: chip('идёт', c('run')) + chip('ожидание', c('run')),
    info: `<span class="xbars">${[10, 18, 14, 24].map((h, i) => `<i style="height:${h}px;background:${c('info')};opacity:${i % 2 ? 1 : 0.6}"></i>`).join('')}</span>`,
    plan: chip('работа', c('plan')) + chip('дом', c('plan')),
    off: `<span class="xtg" style="background:${c('off')}"><i></i></span><span style="color:${c('mut')}">выкл</span>`,
  };
  return E[k] || chip(t.color[k].use || k, c(k));
}
function colorsPage() {
  const t = S.cat.tokens.json, free = Object.entries(t.free || {}).filter(([k]) => !t.color[k]);
  const used = Object.entries(t.color).map(([k, v]) => `<div class="swc">${halvesHtml(v.dark, v.light)}
      <div class="xr">${colorExample(k, t)}</div>
      <button class="nmb" data-n="${esc(colorName(k))}" data-w="имя для кода"><p><b>${esc(k)}</b>${esc(v.use || '')}</p><code>${esc(colorName(k))}</code>${ic('copy')}</button></div>`).join('');
  const can = canEdit();
  const fr = free.map(([k, v]) => `<div class="swc">${halvesHtml(v.dark, v.light)}
      <div class="fr"><p><b>${esc(k)}</b>свободен</p>${can && S.ask !== k ? `<button class="pill sm" data-take="${esc(k)}">Взять</button>` : ''}</div>
      ${S.ask === k ? `<form class="ask" data-ask="${esc(k)}"><input placeholder="Для чего? например: важное" maxlength="40" required><button class="pill sm acc">Добавить</button></form>` : ''}</div>`).join('');
  const f = S.cs === 'f';
  return `<div class="cseg"><div class="seg"><button data-cs="u" class="${f ? '' : 'on'}">Используются <b>${Object.keys(t.color).length}</b></button><button data-cs="f" class="${f ? 'on' : ''}">Доступные <b>${free.length}</b></button></div>
      <span>${f ? (can ? 'Свободные цвета: «Взять» и написать, для чего' : 'Свободные цвета. Взять можно в программе с папкой репозитория') : 'У каждого цвета пример, где он стоит'}</span></div>
    ${f ? (fr ? `<div class="sw">${fr}</div>` : '<div class="empty">Все свободные цвета разобраны. Новые добавляются в tokens.json, раздел free.</div>') : `<div class="sw">${used}</div>`}`;
}

function sizesPage() {
  const t = S.cat.tokens.json, h = S.plat === 'html';
  const tile = (n, k, v, u, demo, extra = '') => `<button class="ezc" data-n="${esc(n)}" data-w="имя для кода"><div class="est"${extra}>${demo}</div><p><b>${esc(k)} · ${esc(v)}</b>${esc(u)}</p><code>${esc(n)}</code></button>`;
  const gp = (w, vert) => `<span class="gp" style="${vert ? `height:${w}px;align-self:stretch` : `width:${w}px`}"></span>`;
  const RU = { item: ['кнопки, поля, строки', '<span class="zbtn">Сохранить</span>'], card: ['карточки', '<div class="emc"><b>Купить молоко</b>Сегодня, 18:00</div>'], menu: ['меню и нижние листы', '<div class="emm"><span>Изменить</span><span>Удалить</span></div>'], pill: ['чипы, переключатели: круглые края', '<span class="echip">Готово</span>'] };
  const GU = {
    xs: ['иконка и текст в кнопке', (v) => `<span class="zbtn"><span class="eico"></span>${gp(v)}Добавить</span>`],
    sm: ['между чипами', (v) => `<span class="erow"><span class="echip">Все</span>${gp(v)}<span class="echip">Готово</span></span>`],
    md: ['между карточками', (v) => `<span class="erow" style="width:100%"><span class="emc">Задача</span>${gp(v)}<span class="emc">Задача</span></span>`],
    lg: ['внутри карточки, от края до текста', (v) => `<div class="epad" style="padding:${v}px"><div>Заголовок</div></div>`],
    xl: ['между разделами экрана', (v) => `<div class="ecol"><span class="emc">Раздел 1</span>${gp(v, 1)}<span class="emc">Раздел 2</span></div>`],
  };
  const FU = { title: ['заголовок экрана', 'font-size:28px;font-weight:800;letter-spacing:-.02em', 'Задачи'], body: ['обычный текст', 'font-size:15px', 'Купить молоко и хлеб'], button: ['текст на кнопках', 'font-size:15px;font-weight:600', 'Сохранить'], small: ['подписи, время', 'font-size:13px;color:var(--mut)', 'Сегодня, 18:00'] };
  const MU = { fast: 'нажатие на кнопку', normal: 'открытие меню, переключение' };
  const rad = Object.entries(t.radius).map(([k, v]) => tile(h ? `var(--radius-${k})` : `Radii.${k}`, k, v, (RU[k] || [''])[0], (RU[k] || ['', `<span class="zbtn">${k}</span>`])[1].replace(/class="(zbtn|emc|emm|echip)"/, `class="$1" style="border-radius:${v}px"`))).join('');
  const gap = Object.entries(t.space).map(([k, v]) => tile(h ? `var(--space-${k})` : `Space.${k}`, k, v, (GU[k] || ['отступ'])[0], (GU[k] || ['', (x) => `<span class="erow"><span class="echip">А</span>${gp(x)}<span class="echip">Б</span></span>`])[1](v))).join('');
  const font = Object.entries(t.font).filter(([k]) => k !== 'family').map(([k, v]) => tile(h ? `var(--font-${k})` : `FontSize.${k}`, k, v, `${(FU[k] || ['текст'])[0]}, шрифт ${t.font.family}`, `<span style="${(FU[k] || ['', `font-size:${v}px`])[1]}">${esc((FU[k] || ['', '', 'Текст'])[2])}</span>`, ' style="height:80px"')).join('');
  const mot = ['fast', 'normal'].map((k) => tile(h ? `var(--motion-${k})` : `Motion.${k}`, k, t.motion[k] + ' мс', MU[k], `<span class="zbtn emove" style="transition:transform ${t.motion[k]}ms cubic-bezier(${t.motion.curve.join(',')})">Нажми</span>`, ' style="height:80px"')).join('');
  return `<div class="szh">Скругления <i>· насколько закруглены углы</i></div><div class="ez">${rad}</div>
    <div class="szh">Отступы <i>· зелёным показано расстояние</i></div><div class="ez">${gap}</div>
    <div class="szh">Текст</div><div class="ez">${font}</div>
    <div class="szh">Анимация <i>· нажмите на кнопку</i></div><div class="ez">${mot}</div>`;
}

// окно кода токенов: colors / sizes, css / dart
function openTokCode(page) {
  const html = S.plat === 'html', T = S.cat.tokens;
  const file = (page === 'sizes' ? 'sizes' : 'colors') + (html ? '.css' : '.dart');
  const code = page === 'sizes' ? (html ? T.sizesCss : T.sizesDart) : (html ? T.colorsCss : T.colorsDart);
  const lines = code.replace(/\n+$/, '').split('\n');
  closeTokCode();
  const d = document.createElement('div');
  d.className = 'tcm'; d.id = 'tcm';
  d.innerHTML = `<div class="tcw" role="dialog" aria-label="${file}"><div class="tcb"><span class="dots"><i></i><i></i><i></i></span><span class="tcf">${file}</span><span class="sp"></span>
      <button class="pill sm" data-tcopy="1">${ic('copy')}Копировать всё</button><button class="icb" data-tclose="1" title="Закрыть" aria-label="Закрыть">${ic('x')}</button></div>
    <div class="tcbody"><pre class="ln">${lines.map((_, i) => i + 1).join('\n')}</pre><pre class="cs"><code>${hl(lines.join('\n'), html ? 'css' : 'dart')}</code></pre></div></div>`;
  d.dataset.code = code;
  document.body.append(d);
  d.querySelector('[data-tclose]').focus();
}
function closeTokCode() { const d = document.getElementById('tcm'); if (d) d.remove(); }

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

// ---------- подсказки «?» ----------
const HELP = {
  colors: ['Цвета', 'Единый источник: <b>tokens/tokens.json</b>. Из него собираются colors.css (сайт) и colors.dart (Flutter).', ['«Используются»: под каждым цветом пример, где он стоит.', '«Доступные»: свободные цвета. «Взять» — написать, для чего, и цвет сразу попадёт в tokens.json.', 'Нажмите на тёмную или светлую половину: скопируется #цвет. На имя: имя для HTML или Dart.', 'Кнопка «Код» показывает весь файл.']],
  sizes: ['Размеры', 'Скругления, отступы, текст и анимация из <b>tokens/tokens.json</b>. Собираются в sizes.css и sizes.dart.', ['Каждый размер показан на живом примере.', 'Нажмите на плитку: скопируется имя для HTML или Dart.', 'Кнопка «Код» показывает весь файл.']],
  comp: ['Компонент', 'Каждая карточка — настоящий живой элемент: нажимайте, переключайте, вводите.', ['<b>Код</b> в карточке: Описание, HTML, CSS, JS и Dart с подсветкой и копированием.', '<b>HTML / Dart</b> вверху: один и тот же компонент на сайте и во Flutter.', '<b>Изменить</b> открывает компонент в редакторе, <b>Открыть папку</b> — его файлы.', 'Устарело: Dart-код изменился, новое Flutter-превью соберётся в GitHub за 2–3 минуты.']],
  phone: ['Экран', 'Шаблон экрана показывается телефоном. Внутри всё работает как в настоящем приложении.', ['Нижнее меню переключает вкладки, задачи отмечаются и добавляются.', '<b>Код</b> в карточке: HTML и Dart этого экрана.', 'HTML и Dart рисуют один и тот же экран.']],
  projects: ['Проекты', 'Проект берёт компоненты из Студии и добавляет свои правила.', ['Агент проекта читает правила Студии, потом <b>projects/имя/RULES.md</b>.', 'Правила проекта только дополняют правила Студии.']],
  rules: ['Правила студии', 'Правила, которые <b>обязан</b> прочитать каждый агент перед работой со Студией и любым проектом.', ['Хранятся в <b>AGENTS.md</b> в корне Студии. Всё, что меняете здесь, сразу пишется туда.', 'Нажмите на правило: раскроется пояснение и подпункты. <b>Изменить</b> правит каждую деталь.', '<b>+ Правило</b> вверху: раздел, заголовок, пояснение, подпункты.', 'Чтобы агенты увидели правку, отправьте изменения в GitHub (кнопка в окне правила).']],
  mockups: ['Макеты', 'Все макеты, которые агент делает в чате, сохраняются в репозиторий Студии и видны здесь живыми.', ['Каждый макет: <b>mockups/имя/index.html</b> и <b>info.json</b>.', 'Новый макет приходит как обычное «Обновление».', 'Нажмите на карточку: макет откроется целиком, его можно нажимать и смотреть как ПК, планшет или телефон.', '<b>Статус</b> и <b>заметка</b> пишутся в info.json. Агент читает их перед правкой.']],
  new: ['Новый компонент', 'Компонент сохраняется сразу в двух видах: HTML и Dart.', ['HTML-превью видно сразу.', '<b>Компилировать</b> проверяет Dart в DartPad (нужен интернет), там нажмите Run.', '<b>Сохранить</b> пишет папку library/имя и отправляет её в GitHub, там один раз соберётся Flutter-превью.']],
};
function closeHelp() { const h = document.getElementById('helpbox'); if (h) h.remove(); const b = $('helpb'); if (b) b.classList.remove('on'); }
function openHelp() {
  const id = $('helpb').dataset.page, c = comp(id);
  const h = HELP[c ? (c.phone ? 'phone' : 'comp') : id] || HELP.comp;
  document.body.insertAdjacentHTML('beforeend', `<div class="helpbox" id="helpbox" role="dialog"><h4>${h[0]}</h4><span>${h[1]}</span><ul>${h[2].map((x) => `<li>${x}</li>`).join('')}</ul></div>`);
  $('helpb').classList.add('on');
}

// ---------- правила студии ----------
const R = { open: new Set(['0.0']), edit: null, draft: null, dirty: false };
const rkey = (si, ri) => `${si}.${ri}`;
const inl = (s) => esc(s).replace(/`([^`]+)`/g, '<code>$1</code>').replace(/\*\*([^*]+)\*\*/g, '<b>$1</b>');
const canEdit = () => desk && S.cat.source.kind === 'repo';

function rulesPage(B) {
  const doc = S.cat.rulesDoc;
  if (!doc || !doc.sections.length) { B.innerHTML = `<div class="md">${md(S.cat.rules)}</div>`; return; }
  let n = 0;
  B.innerHTML = `<div class="rules">${doc.sections.map((sec, si) => `<div class="rsec">${esc(sec.name)}<span>${sec.rules.length}</span></div>
    ${sec.intro.length ? `<p class="note">${inl(sec.intro.join(' '))}</p>` : ''}
    ${sec.rules.map((r, ri) => ruleHtml(si, ri, ++n)).join('') || '<div class="empty">0 правил в разделе. Нажмите «+ Правило» вверху справа.</div>'}`).join('')}
    ${R.dirty && S.cat.source.git ? `<div class="rpush"><span>Правила изменены. Агенты в GitHub увидят их после отправки.</span><button class="pill acc" data-rpush="1">${ic('up')}Отправить в GitHub</button></div>` : ''}</div>`;
}
function ruleHtml(si, ri, n) {
  const r = S.cat.rulesDoc.sections[si].rules[ri], k = rkey(si, ri), editing = R.edit === k, open = R.open.has(k) || editing;
  const body = editing ? ruleForm(R.draft, true) : `<div class="rin">
      ${r.x ? `<p>${inl(r.x)}</p>` : ''}
      ${r.s.length ? `<ul>${r.s.map((x) => `<li>${inl(x)}</li>`).join('')}</ul>` : ''}
      ${canEdit() ? `<div class="bar end"><button class="icb" data-rmove="${k}" data-d="-1" title="Выше" aria-label="Выше">${ic('chevu')}</button><button class="icb" data-rmove="${k}" data-d="1" title="Ниже" aria-label="Ниже">${ic('chev')}</button></div>` : ''}</div>`;
  return `<div class="rule${open ? ' open' : ''}" data-r="${k}">
    <div class="rh" data-rtog="${k}" role="button" tabindex="0" aria-expanded="${open}"><span class="num">${n}</span><span class="rt">${esc(r.t)}</span>
      ${r.s.length ? `<span class="cnt">${r.s.length} подп.</span>` : ''}
      ${canEdit() && !editing ? `<button class="pill sm ebtn" data-redit="${k}">${ic('edit')}Изменить</button>` : ''}<span class="chev">${ic('chev')}</span></div>
    <div class="rb"><div>${body}</div></div></div>`;
}
function ruleForm(d, inline) {
  const secs = S.cat.rulesDoc.sections;
  return `<form class="red" data-rform="${inline ? 'inline' : 'new'}">
    ${inline ? '' : `<label class="fl"><span>Раздел</span><select name="sec">${secs.map((x, i) => `<option value="${i}">${esc(x.name)}</option>`).join('')}<option value="new">Новый раздел…</option></select></label>
      <label class="fl" data-newsec hidden><span>Название раздела</span><input type="text" name="secname" placeholder="Например, Анимации"></label>`}
    <label class="fl"><span>Заголовок правила</span><input type="text" name="t" value="${esc(d.t)}" placeholder="Коротко, например «Кнопки не шире экрана»" required></label>
    <label class="fl"><span>Пояснение</span><textarea name="x" rows="3" placeholder="Что именно и почему">${esc(d.x)}</textarea></label>
    <div class="fl"><span>Подпункты</span><div class="subs">${d.s.map((x, i) => `<div class="sub"><input type="text" data-sub="${i}" value="${esc(x)}" placeholder="Подпункт"><button type="button" class="icb" data-subdel="${i}" aria-label="Убрать подпункт">${ic('x')}</button></div>`).join('')}
      <div><button type="button" class="pill sm" data-subadd="1">${ic('plus')}Подпункт</button></div></div></div>
    <p class="err" data-rerr></p>
    <div class="bar">${inline ? '<button type="button" class="pill sm bad" data-rdel="1">Удалить правило</button>' : ''}<span class="sp"></span>
      <button type="button" class="pill" data-rcancel="1">Отмена</button><button class="pill acc">Сохранить</button></div></form>`;
}
function readRuleForm(f) {
  R.draft.t = f.querySelector('[name=t]').value;
  R.draft.x = f.querySelector('[name=x]').value;
  R.draft.s = [...f.querySelectorAll('[data-sub]')].map((x) => x.value);
}
function redrawRuleForm(f) {
  const sec = f.querySelector('[name=sec]'), secv = sec && sec.value, secn = f.querySelector('[name=secname]'), secnv = secn && secn.value;
  const t = document.createElement('div'); t.innerHTML = ruleForm(R.draft, f.dataset.rform === 'inline');
  const nf = t.firstElementChild; f.replaceWith(nf);
  if (sec) { nf.querySelector('[name=sec]').value = secv; nf.querySelector('[name=secname]').value = secnv; nf.querySelector('[data-newsec]').hidden = secv !== 'new'; }
  return nf;
}
async function saveRules(doc, msg) {
  const r = await desk.saveRules(doc);
  if (!r.ok) { toast('Не сохранилось: ' + r.error); return false; }
  S.cat = await desk.catalog(); R.dirty = true; S.busy = false; render(); if (msg) toast(msg);
  return true;
}
const cloneDoc = () => JSON.parse(JSON.stringify(S.cat.rulesDoc));

// ---------- макеты ----------
const MOCK_BASE = desk ? 'studio://repo/mockups/' : new URL('../../mockups/', location.href).href;
const STN = { run: 'Обсуждаем', ok: 'Одобрен', bad: 'Отклонён' };
const DEV = { pc: ['ПК', '100%', '100%'], tablet: ['Планшет', '820px', '1100px'], phone: ['Телефон', '390px', '800px'] };
const MK = { ver: 0, flt: 'all', open: null, dev: 'pc', code: false };
function mockupsPage(B) {
  const all = S.cat.mockups || [];
  const n = (k) => all.filter((m) => k === 'all' || m.status === k).length;
  const list = all.filter((m) => MK.flt === 'all' || m.status === MK.flt);
  B.innerHTML = `<div class="bar"><div class="seg">${[['all', 'Все'], ['run', 'Обсуждаем'], ['ok', 'Одобрены'], ['bad', 'Отклонены']].map(([k, t]) => `<button data-mflt="${k}" class="${MK.flt === k ? 'on' : ''}">${t} <b>${n(k)}</b></button>`).join('')}</div></div>
    ${list.length ? `<div class="grid mgrid">${list.map((m) => `<button class="mc" data-mopen="${esc(m.id)}">
      <div class="thumb">${S.marks['m:' + m.id] ? '<span class="tag mnew">новое</span>' : ''}<iframe src="${MOCK_BASE}${encodeURIComponent(m.id)}/index.html" loading="lazy" tabindex="-1" title="" sandbox="allow-scripts allow-same-origin"></iframe></div>
      <div class="mi"><div class="mt"><span>${esc(m.title)}</span><em class="st ${m.status}">${STN[m.status]}</em></div>
        <div class="md2">${esc(m.about)}</div>
        <div class="meta"><span>${esc(m.date)}</span><span>версий: ${m.versions.length || 1}</span><span>mockups/${esc(m.id)}/</span></div></div></button>`).join('')}</div>`
      : `<div class="empty">0 макетов${MK.flt === 'all' ? '. Попросите агента: каждый макет он сохраняет в mockups/имя/ и отправляет в GitHub.' : ' в этом фильтре.'}</div>`}`;
  fitThumbs();
}
function fitThumbs() { document.querySelectorAll('.thumb iframe').forEach((f) => { f.style.transform = `scale(${f.parentElement.clientWidth / 1440})`; }); }
addEventListener('resize', fitThumbs);
async function mockView() {
  const m = (S.cat.mockups || []).find((x) => x.id === MK.open);
  if (!m) { closeLayer(); return; }
  delete S.marks['m:' + m.id];
  if (!m.devices.includes(MK.dev)) MK.dev = m.devices[0];
  const vers = m.versions.length ? m.versions : [{ name: 'Текущая', file: 'index.html' }];
  if (!vers[MK.ver] || !vers[MK.ver].file) MK.ver = 0;
  const old = MK.ver > 0;
  const url = `${MOCK_BASE}${encodeURIComponent(m.id)}/${vers[MK.ver].file.split('/').map(encodeURIComponent).join('/')}`;
  let code = '';
  if (MK.code) { try { code = await (await fetch(url)).text(); } catch { code = '<!-- Код не загрузился -->'; } }
  const [, w, h] = DEV[MK.dev];
  $('layer').innerHTML = `<div class="mview">
    <div class="vbar"><button class="icb" data-mclose="1" title="Назад" aria-label="Назад">${ic('back')}</button><h2>${esc(m.title)}</h2><em class="st ${m.status}">${STN[m.status]}</em>${old ? `<span class="oldv">Старая версия: ${esc(vers[MK.ver].name)}<button class="pill sm" data-mver="0">К текущей</button></span>` : ''}<span class="sp"></span>
      <div class="seg">${m.devices.filter((d) => DEV[d]).map((d) => `<button data-mdev="${d}" class="${MK.dev === d && !MK.code ? 'on' : ''}">${ic(d)}${DEV[d][0]}</button>`).join('')}<button data-mcode="1" class="${MK.code ? 'on' : ''}">${ic('code')}Код</button></div>
      ${MK.code ? `<button class="pill sm" data-mcopy="1">${ic('copy')}Копировать</button>` : ''}</div>
    <div class="vwrap">
      ${MK.code ? `<div class="vcode"><pre><code>${hl(code, 'html')}</code></pre></div>`
        : `<div class="vstage"><iframe src="${url}" title="${esc(m.title)}" style="width:${w};height:${h}"></iframe></div>`}
      <aside class="vside">
        <div><h4>Что это</h4><p>${esc(m.about) || 'Описания нет'}</p></div>
        <div><h4>Статус</h4><div class="sts">${Object.entries(STN).map(([k, t]) => `<button class="stb ${k}${m.status === k ? ' on' : ''}" data-mstatus="${k}"${canEdit() ? '' : ' disabled'}>${t}</button>`).join('')}</div></div>
        <div><h4>Заметка для агента</h4><textarea class="mnote" data-mnote="1" rows="4" placeholder="Что поправить. Агент прочитает это вместе с макетом."${canEdit() ? '' : ' disabled'}>${esc(m.note)}</textarea></div>
        ${m.versions.length ? `<div><h4>Версии</h4><div class="hist">${m.versions.map((v, i) => `<button class="hv${i === MK.ver ? ' on' : ''}" data-mver="${i}"${v.file ? '' : ' disabled title="Копии этой версии нет"'}>${esc(v.name)}<span>${i === MK.ver ? 'открыта' : !v.file ? 'нет копии' : i ? 'раньше' : 'сейчас'}</span></button>`).join('')}</div></div>` : ''}
        <div><h4>Файлы</h4><div class="files"><b>mockups/${esc(m.id)}/</b><span>index.html</span><span>info.json</span>${m.versions.some((v) => v.file.startsWith('versions/')) ? '<span>versions/</span>' : ''}</div></div>
        <div class="bar">${desk ? `<button class="pill sm" data-open="mockups/${esc(m.id)}">${ic('folder')}Открыть папку</button>` : ''}${m.chat ? `<button class="pill sm" data-url="${esc(m.chat)}">${ic('chat')}В чате</button>` : ''}</div>
      </aside></div></div>`;
  $('side').innerHTML = navHtml();
}
async function mockMeta(patch) {
  const r = await desk.mockupMeta(MK.open, patch);
  if (!r.ok) { toast('Не сохранилось: ' + r.error); return; }
  S.cat = await desk.catalog();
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

// ---------- события: правила и макеты ----------
async function rulesClick(q, t) {
  let el;
  if ((el = q('[data-redit]'))) { const [si, ri] = el.dataset.redit.split('.').map(Number); R.edit = el.dataset.redit; R.draft = JSON.parse(JSON.stringify(S.cat.rulesDoc.sections[si].rules[ri])); S.busy = true; render(); const f = document.querySelector('.red [name=t]'); if (f) f.focus(); return true; }
  if ((el = q('[data-rtog]'))) { const k = el.dataset.rtog; if (R.edit === k) return true; R.open.has(k) ? R.open.delete(k) : R.open.add(k); const rr = el.closest('.rule'); rr.classList.toggle('open'); el.setAttribute('aria-expanded', rr.classList.contains('open')); return true; }
  if ((el = q('[data-rmove]'))) {
    const [si, ri] = el.dataset.rmove.split('.').map(Number), to = ri + +el.dataset.d, doc = cloneDoc(), list = doc.sections[si].rules;
    if (to < 0 || to >= list.length) return true;
    [list[ri], list[to]] = [list[to], list[ri]];
    R.open.delete(rkey(si, ri)); R.open.add(rkey(si, to));
    await saveRules(doc); return true;
  }
  if (q('[data-rnew]')) { R.draft = { t: '', x: '', s: [] }; S.busy = true; dialog(`<h2>Новое правило</h2>${ruleForm(R.draft, false)}`); $('layer').querySelector('[name=t]').focus(); return true; }
  const f = q('form.red');
  if (f && q('[data-subadd]')) { readRuleForm(f); R.draft.s.push(''); redrawRuleForm(f).querySelector(`[data-sub="${R.draft.s.length - 1}"]`).focus(); return true; }
  if (f && (el = q('[data-subdel]'))) { readRuleForm(f); R.draft.s.splice(+el.dataset.subdel, 1); redrawRuleForm(f); return true; }
  if (f && q('[data-rcancel]')) { R.edit = null; R.draft = null; S.busy = false; if (f.dataset.rform === 'new') closeLayer(); else render(); return true; }
  if (f && q('[data-rdel]')) {
    const [si, ri] = R.edit.split('.').map(Number), doc = cloneDoc(), t2 = doc.sections[si].rules[ri].t;
    if (!confirm(`Удалить правило «${t2}»?`)) return true;
    doc.sections[si].rules.splice(ri, 1); R.edit = null; R.open.clear();
    await saveRules(doc, `Правило «${t2}» удалено`); return true;
  }
  if ((el = q('[data-rpush]'))) {
    el.disabled = true;
    const r = await desk.pushRules();
    el.disabled = false;
    if (r.ok) { R.dirty = false; render(); toast(r.nothing ? 'Нечего отправлять: всё уже в GitHub' : 'Правила отправлены в GitHub'); } else toast('Ошибка: ' + r.error);
    return true;
  }
  return false;
}
async function mockClick(q) {
  let el;
  if ((el = q('[data-mflt]'))) { MK.flt = el.dataset.mflt; render(); return true; }
  if ((el = q('[data-mopen]'))) { MK.open = el.dataset.mopen; MK.code = false; MK.ver = 0; mockView(); return true; }
  if ((el = q('[data-mver]'))) { MK.ver = +el.dataset.mver; mockView(); return true; }
  if (q('[data-mclose]')) { MK.open = null; closeLayer(); render(); return true; }
  if ((el = q('[data-mdev]'))) { MK.dev = el.dataset.mdev; MK.code = false; mockView(); return true; }
  if (q('[data-mcode]')) { MK.code = !MK.code; mockView(); return true; }
  if ((el = q('[data-mcopy]'))) { copy(document.querySelector('.vcode pre').textContent, el); return true; }
  if ((el = q('[data-mstatus]'))) { await mockMeta({ status: el.dataset.mstatus }); mockView(); toast('Статус: ' + STN[el.dataset.mstatus]); return true; }
  if ((el = q('[data-url]'))) { if (desk) desk.openUrl(el.dataset.url); else window.open(el.dataset.url, '_blank', 'noopener'); return true; }
  return false;
}
document.addEventListener('change', async (e) => {
  const t = e.target;
  if (t.name === 'sec' && t.closest('form.red')) { const n = t.form.querySelector('[data-newsec]'); n.hidden = t.value !== 'new'; if (!n.hidden) n.querySelector('input').focus(); }
  if (t.dataset.mnote && MK.open) { await mockMeta({ note: t.value }); toast('Заметка сохранена'); }
});

// ---------- события ----------
document.addEventListener('click', async (e) => {
  const t = e.target;
  const q = (s) => t.closest(s);
  let el;
  if (q('#helpb')) { if ($('helpbox')) closeHelp(); else openHelp(); return; }
  if ($('helpbox') && !q('#helpbox')) closeHelp();
  if (await rulesClick(q, t)) return;
  if (await mockClick(q)) return;
  if ((el = q('[data-go]'))) { S.page = el.dataset.go; setPref('page', S.page); render(); $('main').scrollTop = 0; return; }
  if ((el = q('[data-plat]'))) { S.plat = el.dataset.plat; setPref('plat', S.plat); render(); return; }
  if ((el = q('[data-pv]'))) { S.pv = el.dataset.pv; setPref('pv', S.pv); render(); return; }
  if ((el = q('[data-vdd]'))) { if (el.classList.contains('open')) closeVMenu(); else openVMenu(el); return; }
  if ((el = q('[data-vscroll]'))) { const sc = el.closest('.vw').querySelector('.vs'); sc.scrollBy({ left: +el.dataset.vscroll * sc.clientWidth * 0.7, behavior: 'smooth' }); return; }
  if ((el = q('[data-vsel]'))) { closeVMenu(); switchVariant(el.dataset.vsel, +el.dataset.k); const nb = document.querySelector(`[data-vdd="${CSS.escape(el.dataset.vsel)}"]`); if (nb) nb.focus({ preventScroll: true }); return; }
  if (document.getElementById('vmenu')) closeVMenu();
  if ((el = q('[data-code]'))) { S.open[el.dataset.code] = 'Описание'; redrawCard(el.dataset.code); return; }
  if ((el = q('[data-close]'))) { delete S.open[el.dataset.close]; redrawCard(el.dataset.close); return; }
  if ((el = q('[data-tab]'))) { S.open[el.dataset.tab] = el.dataset.t; redrawCard(el.dataset.tab); return; }
  if ((el = q('[data-copy]'))) {
    const [id, k] = el.dataset.copy.split(':'), c = comp(id), tabs = tabsOf(c, c.variants[+k]);
    const cur = tabs.find((x) => x[0] === S.open[el.dataset.copy]) || tabs[0];
    copy(cur[1], el); return;
  }
  if ((el = q('[data-tcode]'))) { openTokCode(el.dataset.tcode); return; }
  if ((el = q('[data-tclose]')) || e.target.id === 'tcm') { closeTokCode(); return; }
  if ((el = q('[data-tcopy]'))) { await copy(document.getElementById('tcm').dataset.code, el); toast('Файл скопирован'); return; }
  if ((el = q('[data-cs]'))) { S.cs = el.dataset.cs; S.ask = null; render(); return; }
  if ((el = q('[data-take]'))) { S.ask = el.dataset.take; render(); const i = document.querySelector('.ask input'); if (i) i.focus(); return; }
  if (S.ask && !q('.ask')) { S.ask = null; if (!q('[data-go]')) { render(); return; } }
  if ((el = q('[data-n]'))) { await copy(el.dataset.n, el); toast(`Скопировано${el.dataset.w ? ' (' + el.dataset.w + ')' : ''}: ${el.dataset.n}`); return; }
  if ((el = q('.ezc'))) return;
  if ((el = q('[data-open]'))) { desk && desk.openPath(el.dataset.open); return; }
  if ((el = q('[data-edit]'))) { window.StudioEditor.edit(el.dataset.edit); S.page = 'new'; render(); return; }
  if (q('#upd')) { if (S.upd && S.upd.ok && S.upd.changes.length) updDialog(); else check(false); return; }
  if (!(el = q('[data-act]'))) return;
  const a = el.dataset.act;
  if (a === 'close') { if (t === el || el.tagName === 'BUTTON') { closeLayer(); S.busy = false; R.draft = null; } return; }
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
    for (const g of changes) if (g.key.startsWith('m:')) { S.marks['m:' + g.title] = 'new'; S.marks.mockups = 'new'; }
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
  if (f.dataset.ask) {
    e.preventDefault();
    const key = f.dataset.ask, use = f.querySelector('input').value.trim();
    if (!use || !desk) return;
    f.querySelector('button').disabled = true;
    const r = await desk.takeColor(key, use);
    if (!r.ok) { toast(r.error || 'Не получилось'); f.querySelector('button').disabled = false; return; }
    S.ask = null; S.cs = 'u';
    S.cat = await desk.catalog(); render();
    toast(r.pushed ? `${key} теперь «${use}». Отправлено в GitHub` : r.pushError ? `${key} сохранён, но не отправлен: ${r.pushError}` : `${key} теперь «${use}»`);
    return;
  }
  if (f.dataset.rform) {
    e.preventDefault(); readRuleForm(f);
    const r = { t: R.draft.t.trim(), x: R.draft.x.trim(), s: R.draft.s.map((x) => x.trim()).filter(Boolean) };
    if (!r.t) { f.querySelector('[data-rerr]').textContent = 'Нужен заголовок.'; return; }
    const doc = cloneDoc();
    if (f.dataset.rform === 'inline') { const [si, ri] = R.edit.split('.').map(Number); doc.sections[si].rules[ri] = r; R.edit = null; await saveRules(doc, 'Правило сохранено'); return; }
    let si = f.querySelector('[name=sec]').value;
    if (si === 'new') { const name = f.querySelector('[name=secname]').value.trim(); if (!name) { f.querySelector('[data-rerr]').textContent = 'Нужно название раздела.'; return; } doc.sections.push({ name, intro: [], rules: [] }); si = doc.sections.length - 1; } else si = +si;
    doc.sections[si].rules.push(r); R.open.add(rkey(si, doc.sections[si].rules.length - 1)); closeLayer();
    if (await saveRules(doc, 'Правило добавлено')) { const el = document.querySelector(`[data-r="${rkey(si, doc.sections[si].rules.length - 1)}"]`); if (el) el.scrollIntoView({ block: 'center', behavior: 'smooth' }); }
    return;
  }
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
document.addEventListener('keydown', (e) => {
  if ((e.key === 'Enter' || e.key === ' ') && e.target.matches && e.target.matches('.rh')) { e.preventDefault(); e.target.click(); return; }
  if (e.key !== 'Escape') return;
  if (document.getElementById('vmenu')) { closeVMenu(); return; }
  if (document.getElementById('tcm')) { closeTokCode(); return; }
  if (S.ask) { S.ask = null; render(); return; }
  if ($('helpbox')) { closeHelp(); return; }
  if (MK.open) { MK.open = null; closeLayer(); render(); return; }
  if (R.draft && $('layer').innerHTML) { R.draft = null; S.busy = false; }
  closeLayer();
});

if (desk) {
  // агент поменял файлы в папке — перечитываем сразу (редактор нового компонента не трогаем)
  desk.onChanged(async () => { S.cat = await desk.catalog(); if (S.page === 'new' || S.busy || MK.open) $('side').innerHTML = navHtml(); else render(); });
  desk.onUpdates((u) => { const had = S.upd && S.upd.changes ? S.upd.changes.length : 0; S.upd = u; updButton(); if (u.changes.length && u.changes.length !== had) toast(`Пришло обновление: ${u.changes.length}`); });
}
load();
}
