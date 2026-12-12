// Студия для ПК (Electron). Читает репозиторий Студии, следит за изменениями,
// проверяет и принимает обновления через git.
const { app, BrowserWindow, ipcMain, dialog, shell, protocol, safeStorage } = require('electron');
const fs = require('fs');
const path = require('path');
const { execFile } = require('child_process');
const { loadCatalog, writeTokens } = require('./lib/catalog');
const { serializeRules } = require('./lib/rules');
const gh = require('./lib/github');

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
// ---------- GitHub: вход, проекты, репозитории ----------
// Вход по коду (device flow): Client ID приложения GitHub вводится в Настройках один раз, секрета не нужно.
// Токен хранится в settings.json в зашифрованном виде (safeStorage), в открытом виде не записывается никогда.
const GH = { token: null, user: null, login: null, timer: null, cache: null, meta: new Map(), self: undefined };
function ghLoad() {
  const s = loadSettings();
  GH.user = s.ghUser || null;
  if (s.ghToken && safeStorage.isEncryptionAvailable()) { try { GH.token = safeStorage.decryptString(Buffer.from(s.ghToken, 'base64')); } catch { GH.token = null; } }
  if (!GH.token) GH.user = null;
}
function ghSave() {
  const s = loadSettings();
  delete s.ghToken; delete s.ghUser;
  if (GH.token && safeStorage.isEncryptionAvailable()) { s.ghToken = safeStorage.encryptString(GH.token).toString('base64'); s.ghUser = GH.user; }
  saveSettings(s);
}
function ghState() {
  const s = loadSettings();
  return { client: !!s.ghClient, clientId: s.ghClient || '', connected: !!GH.token, user: GH.user, memoryOnly: !!GH.token && !safeStorage.isEncryptionAvailable(),
    login: GH.login ? { code: GH.login.code, uri: GH.login.uri, error: GH.login.error || '' } : null };
}
const ghEmit = () => { if (win && !win.isDestroyed()) win.webContents.send('gh:state', ghState()); };
const ghStop = () => { clearTimeout(GH.timer); GH.timer = null; };
function ghPoll() {
  const L = GH.login;
  if (!L || L.error) return;
  GH.timer = setTimeout(async () => {
    if (GH.login !== L) return;
    if (Date.now() > L.until) { L.error = 'Код устарел. Нажми «Войти через GitHub» ещё раз.'; ghEmit(); return; }
    try {
      const r = await gh.devicePoll(loadSettings().ghClient, L.device);
      if (GH.login !== L) return;
      if (r.token) {
        const u = await gh.me(r.token);
        GH.token = r.token; GH.user = { login: u.login, name: u.name || '' }; GH.login = null; GH.cache = null; GH.meta.clear(); ghSave(); ghEmit();
        return;
      }
      if (r.error) { L.error = r.error; ghEmit(); return; }
      if (r.slow) L.every += 5;
    } catch (e) { L.error = e.message; ghEmit(); return; }
    ghPoll();
  }, L.every * 1000);
}
// имя репозитория самой Студии: его нельзя сделать проектом
async function ghSelf() {
  if (GH.self !== undefined) return GH.self;
  const { root, kind } = source();
  GH.self = null;
  if (kind === 'repo') { try { GH.self = ((await git(['remote', 'get-url', 'origin'], root)).match(/github\.com[/:][^/]+\/([^/\s]+?)(?:\.git)?\s*$/) || [])[1] || null; } catch {} }
  return GH.self;
}
const ghNeed = () => { if (!GH.token || !GH.user) throw new Error('Войди в GitHub в Настройках.'); return { tok: GH.token, owner: GH.user.login, root: source().root }; };
// обработчик с понятной ошибкой; если GitHub не принял вход, выходим из аккаунта
function ghHandle(name, fn) {
  ipcMain.handle(name, async (_e, ...a) => {
    try { return await fn(...a); } catch (e) {
      if (e && e.status === 401 && GH.token) { GH.token = null; GH.user = null; ghSave(); ghEmit(); }
      return { ok: false, error: e.message || String(e) };
    }
  });
}
ghHandle('gh:state', () => ghState());
ghHandle('gh:client', (id) => {
  id = String(id || '').trim();
  if (!/^[A-Za-z0-9._-]{8,40}$/.test(id)) return { ok: false, error: 'Client ID выглядит иначе: это 20 букв и цифр со страницы приложения на GitHub.' };
  const s = loadSettings(); s.ghClient = id; saveSettings(s); ghEmit();
  return { ok: true };
});
ghHandle('gh:login', async () => {
  const id = loadSettings().ghClient;
  if (!id) return { ok: false, error: 'Сначала вставь Client ID приложения GitHub.' };
  ghStop();
  const d = await gh.deviceStart(id);
  GH.login = { code: d.user_code, uri: d.verification_uri, device: d.device_code, every: Math.max(5, d.interval || 5), until: Date.now() + (d.expires_in || 900) * 1000 };
  if (/^https:\/\//.test(d.verification_uri)) shell.openExternal(d.verification_uri);
  ghPoll(); ghEmit();
  return { ok: true };
});
ghHandle('gh:cancel', () => { ghStop(); GH.login = null; ghEmit(); return { ok: true }; });
ghHandle('gh:logout', () => { ghStop(); GH.login = null; GH.token = null; GH.user = null; GH.cache = null; GH.meta.clear(); ghSave(); ghEmit(); return { ok: true }; });

// Все репозитории аккаунта: у проектов Студии в корне есть studio.json
ghHandle('gh:projects', async (force) => {
  const { tok, owner, root } = ghNeed();
  if (!force && GH.cache && Date.now() - GH.cache.at < 60000) return GH.cache.data;
  const repos = await gh.listRepos(tok);
  const self = await ghSelf();
  const items = await gh.pool(repos, 8, async (r) => {
    let meta = null, own = r.name === self;
    if (!own) {
      const prev = GH.meta.get(r.full_name);
      if (prev && prev.pushed === r.pushed_at) { meta = prev.meta; own = prev.own; }
      else {
        meta = await gh.studioMeta(tok, owner, r.name);
        // репозиторий самой Студии узнаём по её файлам, если папка Студии не выбрана
        if (!meta && !self) own = !!(await gh.readFile(tok, owner, r.name, 'tools/build-flutter.js')) && !!(await gh.readFile(tok, owner, r.name, 'studio/main.js'));
        GH.meta.set(r.full_name, { pushed: r.pushed_at, meta, own });
      }
    }
    let old = [];
    if (meta) { try { old = await gh.staleGroups(tok, owner, r.name, r.default_branch, root, meta); } catch {} }
    return { id: r.name, name: (meta && meta.name) || r.name, priv: r.private, plat: (meta && meta.platform) || '', uses: (meta && meta.uses) || [], old, when: r.pushed_at, studio: !!meta, self: own, lang: r.language || '', branch: r.default_branch, url: r.html_url };
  });
  items.sort((a, b) => (b.studio - a.studio) || String(b.when).localeCompare(String(a.when)));
  const data = { ok: true, user: GH.user, at: Date.now(), items };
  GH.cache = { at: Date.now(), data };
  return data;
});
const ghDrop = () => { GH.cache = null; };
const ghMeta = async (tok, owner, id) => { const m = await gh.studioMeta(tok, owner, id); if (!m) throw new Error('В репозитории нет studio.json: это не проект Студии.'); return m; };
ghHandle('gh:detail', async (id, branch) => {
  const { tok, owner, root } = ghNeed();
  const meta = await ghMeta(tok, owner, id);
  const [commits, rules, old] = await Promise.all([gh.lastCommits(tok, owner, id, 4), gh.readFile(tok, owner, id, 'RULES.md'), gh.staleGroups(tok, owner, id, branch || 'HEAD', root, meta)]);
  return { ok: true, meta, commits, rules: gh.rulesOf(rules && rules.text), old };
});
ghHandle('gh:create', async (p) => {
  const { tok, owner, root } = ghNeed();
  const name = String(p.name || '').trim(), id = gh.slugify(name);
  if (!name || !id) return { ok: false, error: 'Нужно название.' };
  if (!gh.PLATFORMS.includes(p.plat)) return { ok: false, error: 'Неверная платформа.' };
  const r = await gh.createProject(tok, owner, root, { name, id, plat: p.plat, uses: p.uses || [], priv: p.priv !== false }, (i) => win && win.webContents.send('gh:step', i));
  ghDrop();
  return { ok: true, id: r.name };
});
ghHandle('gh:connect', async (p) => {
  const { tok, owner, root } = ghNeed();
  if (!gh.PLATFORMS.includes(p.plat)) return { ok: false, error: 'Неверная платформа.' };
  await gh.connectProject(tok, owner, root, p.id, p.branch || 'main', { name: p.id, plat: p.plat, uses: p.uses || [] });
  GH.meta.delete(owner + '/' + p.id); ghDrop();
  return { ok: true };
});
ghHandle('gh:rename', async (id, to) => {
  const { tok, owner, root } = ghNeed();
  const nid = gh.slugify(to);
  if (!nid) return { ok: false, error: 'Нужно название.' };
  const meta = await gh.studioMeta(tok, owner, id);
  const r = nid === id ? { data: { name: id, default_branch: 'HEAD' } } : await gh.rename(tok, owner, id, nid);
  if (meta) await gh.commitFiles(tok, owner, r.data.name, r.data.default_branch, [{ path: 'studio.json', content: Buffer.from(JSON.stringify({ ...meta, name: String(to).trim() }, null, 2) + '\n') }], 'Студия: проект переименован');
  GH.meta.delete(owner + '/' + id); ghDrop();
  return { ok: true, id: r.data.name };
});
ghHandle('gh:visibility', async (id, priv) => { const { tok, owner } = ghNeed(); await gh.setPrivate(tok, owner, id, priv); ghDrop(); return { ok: true }; });
ghHandle('gh:delete', async (id, confirm) => {
  const { tok, owner } = ghNeed();
  if (String(confirm || '').trim() !== id) return { ok: false, error: 'Название не совпало.' };
  await gh.remove(tok, owner, id); GH.meta.delete(owner + '/' + id); ghDrop();
  return { ok: true };
});
ghHandle('gh:update', async (id, branch, groups) => {
  const { tok, owner, root } = ghNeed();
  const meta = await ghMeta(tok, owner, id);
  const stale = await gh.staleGroups(tok, owner, id, branch, root, meta);
  const want = groups && groups.length ? stale.filter((g) => groups.includes(g)) : stale;
  if (!want.length) return { ok: true, files: 0 };
  const r = await gh.updateProject(tok, owner, id, branch, root, meta, want);
  ghDrop();
  return { ok: true, files: r.files };
});
ghHandle('gh:uses', async (id, branch, uses) => {
  const { tok, owner, root } = ghNeed();
  const meta = await ghMeta(tok, owner, id);
  await gh.setUses(tok, owner, id, branch, root, meta, uses || []);
  GH.meta.delete(owner + '/' + id); ghDrop();
  return { ok: true };
});
ghHandle('gh:rule', async (id, text) => {
  const { tok, owner } = ghNeed();
  if (!String(text || '').trim()) return { ok: false, error: 'Пустое правило.' };
  await gh.addRule(tok, owner, id, text);
  return { ok: true };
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
  ghLoad();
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
