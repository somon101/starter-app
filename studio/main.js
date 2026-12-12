// Студия для ПК (Electron). Читает репозиторий Студии, следит за изменениями,
// проверяет и принимает обновления через git.
const { app, BrowserWindow, ipcMain, dialog, shell, protocol } = require('electron');
const fs = require('fs');
const path = require('path');
const { execFile } = require('child_process');
const { loadCatalog, writeTokens } = require('./lib/catalog');
const { serializeRules } = require('./lib/rules');

// Своя папка настроек: %APPDATA%/Studio (Windows), ~/.config/Studio (Linux)
app.setName('Studio');
app.setPath('userData', path.join(app.getPath('appData'), 'Studio'));

// DartPad (Flutter-превью) использует новые исключения WebAssembly
app.commandLine.appendSwitch('js-flags', '--experimental-wasm-exnref');

// studio://app/... — файлы окна, studio://repo/... — папка Студии (нужно для Flutter-превью: wasm и fetch не работают с file://)
protocol.registerSchemesAsPrivileged([{ scheme: 'studio', privileges: { standard: true, secure: true, supportFetchAPI: true, corsEnabled: true, stream: true } }]);
const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.wasm': 'application/wasm', '.png': 'image/png', '.svg': 'image/svg+xml', '.ttf': 'font/ttf', '.otf': 'font/otf', '.woff2': 'font/woff2', '.bin': 'application/octet-stream', '.map': 'application/json', '.symbols': 'text/plain' };

// Макеты тянут шрифты с fonts.googleapis.com. Обычная <link rel=stylesheet> блокирует отрисовку:
// если Google недоступен или медленный, макет остаётся пустым. Грузим шрифты в фоне — страница видна сразу.
const softFonts = (html) => html
  .replace(/<link rel="preconnect"[^>]*fonts\.g[^>]*>/g, '')
  .replace(/<link([^>]*fonts\.googleapis\.com[^>]*)>/g, (m, a) => (/rel="stylesheet"/.test(a) ? `<link${a} media="print" onload="this.media='all'">` : m));

const DEFAULT_URL = 'https://github.com/somon101/starter-app.git';
const settingsFile = () => path.join(app.getPath('userData'), 'settings.json');
const loadSettings = () => { try { return JSON.parse(fs.readFileSync(settingsFile(), 'utf8')); } catch { return {}; } };
const saveSettings = (s) => fs.writeFileSync(settingsFile(), JSON.stringify(s, null, 2));
const isStudio = (dir) => !!dir && fs.existsSync(path.join(dir, 'tokens', 'tokens.json'));

// Откуда читать: 1) папка из настроек; 2) сам репозиторий (запуск из исходников); 3) копия внутри программы.
function source() {
  const s = loadSettings();
  if (isStudio(s.repo)) return { root: s.repo, kind: 'repo' };
  const dev = path.resolve(__dirname, '..');
  if (!app.isPackaged && isStudio(dev)) return { root: dev, kind: 'repo' };
  return { root: path.join(process.resourcesPath, 'studio-data'), kind: 'bundled' };
}

function git(args, cwd) {
  return new Promise((resolve, reject) => {
    execFile('git', args, { cwd, windowsHide: true, maxBuffer: 20 * 1024 * 1024 }, (err, stdout, stderr) => {
      if (err) reject(new Error((stderr || err.message).trim()));
      else resolve(stdout);
    });
  });
}
const isGit = async (dir) => { try { await git(['rev-parse', '--is-inside-work-tree'], dir); return true; } catch { return false; } };

let win;
let watcher;
let pending = null; // последнее найденное обновление

function watch(root) {
  if (watcher) watcher.close();
  let t;
  try {
    watcher = fs.watch(root, { recursive: true }, (_e, f) => {
      if (!f || /^(\.git|studio[\\/]|node_modules)/.test(f)) return;
      clearTimeout(t);
      t = setTimeout(() => win && win.webContents.send('changed'), 300);
    });
  } catch { watcher = null; }
}

async function catalog() {
  const src = source();
  const cat = loadCatalog(src.root);
  delete cat.root;
  let branch = '';
  const gitOk = src.kind === 'repo' && (await isGit(src.root));
  let owner = (DEFAULT_URL.match(/github\.com[/:]([^/]+)\//) || [])[1] || '';
  if (gitOk) {
    try { branch = (await git(['rev-parse', '--abbrev-ref', 'HEAD'], src.root)).trim(); } catch {}
    try { owner = ((await git(['remote', 'get-url', 'origin'], src.root)).match(/github\.com[/:]([^/]+)\//) || [])[1] || owner; } catch {}
  }
  watch(src.root);
  return { ...cat, source: { root: src.root, kind: src.kind, git: gitOk, branch, owner } };
}

// С чем сравнивать: с основной веткой репозитория на GitHub (origin/HEAD), а не с веткой, на которой стоит папка.
// Тогда не важно, как называется локальная ветка: Студия всегда видит то, что влито в основную.
async function upstreamRef(root) {
  try { await git(['remote', 'set-head', 'origin', '-a'], root); } catch {}
  try { return (await git(['symbolic-ref', '--short', 'refs/remotes/origin/HEAD'], root)).trim(); } catch { return '@{u}'; }
}

// Что пришло в удалённой ветке: группируем по компонентам
async function checkUpdates() {
  const { root, kind } = source();
  if (kind !== 'repo' || !(await isGit(root))) return { ok: false, reason: 'nogit' };
  try {
    await git(['fetch', '--quiet'], root);
    const up = await upstreamRef(root);
    const behind = +(await git(['rev-list', '--count', `HEAD..${up}`], root)).trim();
    if (!behind) { pending = null; return { ok: true, behind: 0, changes: [], commits: [] }; }
    const commits = (await git(['log', `HEAD..${up}`, '--format=%h%x09%an%x09%ar%x09%s'], root))
      .trim().split('\n').filter(Boolean).map((l) => { const [hash, who, when, msg] = l.split('\t'); return { hash, who, when, msg }; });
    const files = (await git(['diff', '--name-status', `HEAD...${up}`], root)).trim().split('\n').filter(Boolean)
      .map((l) => { const [st, ...p] = l.split('\t'); return { st: st[0], file: p[p.length - 1] }; });
    const groups = new Map();
    const put = (key, title, kind2, file) => {
      const g = groups.get(key) || { key, title, kind: kind2, files: [] };
      if (kind2 === 'new') g.kind = 'new';
      if (kind2 === 'del') g.kind = 'del';
      g.files.push(file);
      groups.set(key, g);
    };
    for (const { st, file } of files) {
      let m;
      const kindOf = st === 'A' ? 'new' : st === 'D' ? 'del' : 'mod';
      if ((m = file.match(/^library\/([^/]+)\//)) && !m[1].startsWith('_')) put('c:' + m[1], m[1], file.endsWith('info.json') ? kindOf : 'mod', file);
      else if (file.startsWith('tokens/')) put('tokens', 'Токены (цвета, размеры)', 'mod', file);
      else if (file === 'AGENTS.md') put('rules', 'Правила студии', 'mod', file);
      else if ((m = file.match(/^mockups\/([^/]+)\//))) put('m:' + m[1], m[1], file.endsWith('index.html') ? kindOf : 'mod', file);
      else if ((m = file.match(/^projects\/([^/]+)\//))) put('p:' + m[1], 'Проект ' + m[1], file.endsWith('project.json') ? kindOf : 'mod', file);
      else if (file.startsWith('previews/')) put('previews', 'Flutter-превью (собраны в GitHub)', 'mod', file);
      else if (file.startsWith('studio/')) put('app', 'Программа Студии (нужна новая сборка)', 'mod', file);
      else put('other', 'Прочие файлы', 'mod', file);
    }
    pending = { ok: true, behind, commits, changes: [...groups.values()] };
    return pending;
  } catch (e) {
    return { ok: false, reason: 'error', error: e.message };
  }
}

async function poll() {
  const u = await checkUpdates();
  if (win && u.ok) win.webContents.send('updates', u);
}

ipcMain.handle('catalog', () => catalog());
ipcMain.handle('updates:check', () => checkUpdates());
// Возвращает отложенные правки. Если с новым файлом они спорят, остаётся версия из репозитория,
// а правки лежат в git stash и ничего не теряется.
async function restoreStash(root, stashed) {
  if (!stashed) return null;
  try { await git(['stash', 'pop'], root); return null; } catch {}
  try { await git(['reset', '--hard', 'HEAD'], root); } catch {}
  return 'Ваши правки статусов и заметок не легли поверх нового и сохранены в git stash. Показана версия из репозитория.';
}
ipcMain.handle('updates:accept', async () => {
  const { root } = source();
  let stashed = false;
  try {
    // свои правки (статусы и заметки макетов) убираем в сторону, чтобы обновление их не затирало
    if ((await git(['status', '--porcelain'], root)).trim()) {
      await git(['stash', 'push', '-u', '-m', 'Студия: до обновления'], root);
      stashed = true;
    }
    let moved = false;
    const up = await upstreamRef(root);
    // папка стоит не на основной ветке: переходим на неё (правки в файлах сохраняются)
    if (up !== '@{u}') {
      const def = up.replace(/^origin\//, '');
      const cur = (await git(['rev-parse', '--abbrev-ref', 'HEAD'], root)).trim();
      if (cur !== def) {
        try { await git(['checkout', '-B', def, '--track', up], root); moved = true; } catch {}
      }
    }
    if (!moved) await git(['merge', '--ff-only', up], root);
    pending = null;
    return { ok: true, note: await restoreStash(root, stashed) };
  } catch (e) {
    await restoreStash(root, stashed);
    return { ok: false, error: e.message };
  }
});
ipcMain.handle('repo:choose', async () => {
  const r = await dialog.showOpenDialog(win, { title: 'Папка репозитория Студии', properties: ['openDirectory'] });
  if (r.canceled || !r.filePaths[0]) return { ok: false };
  if (!isStudio(r.filePaths[0])) return { ok: false, error: 'В этой папке нет tokens/tokens.json: это не репозиторий Студии.' };
  saveSettings({ ...loadSettings(), repo: r.filePaths[0] });
  return { ok: true };
});
ipcMain.handle('repo:clone', async (_e, url) => {
  const dest = path.join(app.getPath('userData'), 'repo');
  try {
    if (fs.existsSync(dest)) fs.rmSync(dest, { recursive: true, force: true });
    await git(['clone', url || DEFAULT_URL, dest], app.getPath('userData'));
    saveSettings({ ...loadSettings(), repo: dest });
    return { ok: true, path: dest };
  } catch (e) {
    return { ok: false, error: e.message };
  }
});
ipcMain.handle('repo:reset', () => { const s = loadSettings(); delete s.repo; saveSettings(s); return { ok: true }; });
ipcMain.handle('open:path', (_e, rel) => shell.openPath(path.join(source().root, rel || '')));
ipcMain.handle('open:url', (_e, url) => (/^https:\/\//.test(url) ? shell.openExternal(url) : null));

const slug = (s) => s.toLowerCase().replace(/[^a-z0-9а-яё]+/gi, '-').replace(/^-|-$/g, '') || 'project';
ipcMain.handle('project:create', (_e, p) => {
  const { root, kind } = source();
  if (kind !== 'repo') return { ok: false, error: 'Подключите папку репозитория, чтобы создавать проекты.' };
  const id = slug(p.id || p.name);
  const dir = path.join(root, 'projects', id);
  if (fs.existsSync(dir)) return { ok: false, error: 'Проект с таким именем уже есть.' };
  fs.mkdirSync(dir, { recursive: true });
  fs.writeFileSync(path.join(dir, 'project.json'), JSON.stringify({ name: p.name, platform: p.platform, uses: p.uses }, null, 2) + '\n');
  fs.writeFileSync(path.join(dir, 'RULES.md'),
    `# ${p.name}: правила проекта\n\nСначала прочитай правила Студии: ../../AGENTS.md. Эти правила их дополняют и не отменяют.\n\nПлатформа: ${p.platform}.\nКомпоненты из Студии: ${p.uses.join(', ') || 'пока нет'} (код в ../../library/).\n\n## Правила\n`);
  return { ok: true, id };
});
ipcMain.handle('project:rule', (_e, id, text) => {
  const f = path.join(source().root, 'projects', id, 'RULES.md');
  if (!fs.existsSync(f)) return { ok: false, error: 'Нет файла правил проекта.' };
  fs.appendFileSync(f, `- ${String(text).replace(/\n/g, ' ').trim()}\n`);
  return { ok: true };
});
// Правила студии: редактор присылает разделы, пишем AGENTS.md (вступление файла сохраняем)
ipcMain.handle('rules:save', (_e, doc) => {
  const { root, kind } = source();
  if (kind !== 'repo') return { ok: false, error: 'Подключите папку репозитория в настройках.' };
  try {
    const f = path.join(root, 'AGENTS.md');
    const { parseRules } = require('./lib/rules');
    const cur = parseRules(fs.existsSync(f) ? fs.readFileSync(f, 'utf8') : '# Правила Студии (обязательны для всех агентов)');
    const sections = (doc.sections || []).map((s) => ({
      name: String(s.name || 'Раздел').trim(), intro: (s.intro || []).map(String),
      rules: (s.rules || []).map((r) => ({ t: String(r.t || '').trim(), x: String(r.x || ''), s: (r.s || []).map(String) })).filter((r) => r.t),
    }));
    fs.writeFileSync(f, serializeRules({ preamble: cur.preamble, sections }));
    return { ok: true };
  } catch (e) {
    return { ok: false, error: e.message };
  }
});
ipcMain.handle('rules:push', async () => {
  const { root } = source();
  try {
    const st = (await git(['status', '--porcelain', '--', 'AGENTS.md'], root)).trim();
    if (!st) return { ok: true, nothing: true };
    await git(['add', '--', 'AGENTS.md'], root);
    await git(['commit', '-m', 'Студия: правила обновлены', '--', 'AGENTS.md'], root);
    await git(['push'], root);
    return { ok: true };
  } catch (e) {
    return { ok: false, error: e.message };
  }
});
// Макет: статус и заметка владельца пишутся в mockups/<id>/info.json
ipcMain.handle('mockup:meta', (_e, id, patch) => {
  const { root, kind } = source();
  if (kind !== 'repo') return { ok: false, error: 'Подключите папку репозитория в настройках.' };
  if (!/^[\w.-]+$/.test(id || '')) return { ok: false, error: 'Неверное имя макета.' };
  const f = path.join(root, 'mockups', id, 'info.json');
  try {
    const cur = fs.existsSync(f) ? JSON.parse(fs.readFileSync(f, 'utf8')) : { title: id };
    if (patch.status && ['ok', 'run', 'bad'].includes(patch.status)) cur.status = patch.status;
    if (typeof patch.note === 'string') cur.note = patch.note;
    fs.writeFileSync(f, JSON.stringify(cur, null, 2) + '\n');
    return { ok: true };
  } catch (e) {
    return { ok: false, error: e.message };
  }
});
ipcMain.handle('projects:push', async () => {
  const { root } = source();
  try {
    const st = (await git(['status', '--porcelain', '--', 'projects'], root)).trim();
    if (!st) return { ok: true, nothing: true };
    await git(['add', '--', 'projects'], root);
    await git(['commit', '-m', 'Студия: проекты и их правила'], root);
    await git(['push'], root);
    return { ok: true };
  } catch (e) {
    return { ok: false, error: e.message };
  }
});

// Новый компонент из окна «Новый компонент»: пишем library/<id>/ и (по желанию) отправляем в GitHub
// «Взять» свободный цвет: из free в color с подписью «для чего», токены пересобираются, commit и push
ipcMain.handle('tokens:take', async (_e, key, use) => {
  const { root, kind } = source();
  if (kind !== 'repo') return { ok: false, error: 'Подключите папку репозитория в настройках.' };
  use = String(use || '').trim().slice(0, 60);
  if (!/^[a-z][a-zA-Z0-9]*$/.test(key || '') || !use) return { ok: false, error: 'Нужно имя цвета и подпись.' };
  const f = path.join(root, 'tokens', 'tokens.json');
  try {
    const t = JSON.parse(fs.readFileSync(f, 'utf8'));
    const c = t.free && t.free[key];
    if (!c || (t.color && t.color[key])) return { ok: false, error: 'Этого цвета нет среди доступных.' };
    t.color[key] = { dark: c.dark, light: c.light, use };
    delete t.free[key];
    fs.writeFileSync(f, JSON.stringify(t, null, 2) + '\n');
    writeTokens(root, loadCatalog(root));
  } catch (e) {
    return { ok: false, error: 'Не удалось записать: ' + e.message };
  }
  if (!(await isGit(root))) return { ok: true };
  try {
    const files = ['tokens/tokens.json', 'library/_tokens'];
    await git(['add', '--', ...files], root);
    await git(['commit', '-m', `Студия: цвет ${key} — ${use}`, '--', ...files], root);
    await git(['push'], root);
    return { ok: true, pushed: true };
  } catch (e) {
    return { ok: true, pushError: e.message };
  }
});
ipcMain.handle('component:save', async (_e, c, push) => {
  const { root, kind } = source();
  if (kind !== 'repo') return { ok: false, error: 'Подключите папку репозитория в настройках.' };
  if (!/^[a-z0-9][a-z0-9-]*$/.test(c.id || '')) return { ok: false, error: 'Неверное имя папки.' };
  const dir = path.join(root, 'library', c.id);
  try {
    const old = fs.existsSync(path.join(dir, 'info.json')) ? JSON.parse(fs.readFileSync(path.join(dir, 'info.json'), 'utf8')) : null;
    const rel = (f) => path.join(dir, f);
    const web = {};
    const cssFile = (old && old.web && old.web.css) || `web/${c.id}.css`;
    const jsFile = (old && old.web && old.web.js) || `web/${c.id}.js`;
    const dartFile = (old && old.flutter) || `flutter/${c.id.replace(/-/g, '_')}.dart`;
    fs.mkdirSync(rel('web'), { recursive: true });
    fs.mkdirSync(path.dirname(rel(dartFile)), { recursive: true });
    if (c.css.trim()) { fs.writeFileSync(rel(cssFile), c.css.replace(/\s*$/, '\n')); web.css = cssFile; } else if (fs.existsSync(rel(cssFile))) fs.rmSync(rel(cssFile));
    if (c.js.trim()) { fs.writeFileSync(rel(jsFile), c.js.replace(/\s*$/, '\n')); web.js = jsFile; } else if (fs.existsSync(rel(jsFile))) fs.rmSync(rel(jsFile));
    fs.writeFileSync(rel(dartFile), c.dart.replace(/\s*$/, '\n'));
    const info = { title: c.title, section: c.section, order: c.order || 100 };
    if (c.height) info.height = c.height;
    if (c.wide) info.wide = true;
    Object.assign(info, { about: c.about, rules: c.rules, uses: c.uses, web, flutter: dartFile, variants: c.variants.map((v) => ({ name: v.name, html: v.html, dart: v.dart })) });
    fs.writeFileSync(rel('info.json'), JSON.stringify(info, null, 2) + '\n');
  } catch (e) {
    return { ok: false, error: 'Не удалось записать файлы: ' + e.message };
  }
  if (!push) return { ok: true };
  try {
    await git(['add', '--', path.join('library', c.id)], root);
    await git(['commit', '-m', `Студия: компонент «${c.title}» (${c.id})`, '--', path.join('library', c.id)], root);
    await git(['push'], root);
    return { ok: true, pushed: true };
  } catch (e) {
    return { ok: true, pushError: e.message };
  }
});

app.whenReady().then(() => {
  protocol.handle('studio', (req) => {
    const u = new URL(req.url);
    const base = u.hostname === 'app' ? __dirname : u.hostname === 'repo' ? source().root : null;
    if (!base) return new Response('Not found', { status: 404 });
    const file = path.resolve(base, '.' + decodeURIComponent(u.pathname));
    if (file !== base && !file.startsWith(base + path.sep)) return new Response('Forbidden', { status: 403 });
    if (!fs.existsSync(file) || fs.statSync(file).isDirectory()) return new Response('Not found', { status: 404 });
    const type = MIME[path.extname(file).toLowerCase()] || 'application/octet-stream';
    if (type === 'text/html') return new Response(softFonts(fs.readFileSync(file, 'utf8')), { headers: { 'content-type': 'text/html; charset=utf-8', 'cache-control': 'no-cache' } });
    return new Response(fs.readFileSync(file), { headers: { 'content-type': type, 'cache-control': 'no-cache' } });
  });

  win = new BrowserWindow({
    width: 1360, height: 880, minWidth: 900, minHeight: 600,
    backgroundColor: '#0B0B0D', title: 'Студия', autoHideMenuBar: true,
    webPreferences: { preload: path.join(__dirname, 'preload.js'), contextIsolation: true, nodeIntegration: false },
  });
  win.loadURL('studio://app/ui/index.html');
  // ссылки наружу — в браузер
  win.webContents.setWindowOpenHandler(({ url }) => { if (/^https:\/\//.test(url)) shell.openExternal(url); return { action: 'deny' }; });
  setTimeout(poll, 3000);
  setInterval(poll, 5 * 60 * 1000);
});
app.on('window-all-closed', () => app.quit());
