// Студия для ПК (Electron). Читает репозиторий Студии, следит за изменениями,
// проверяет и принимает обновления через git.
const { app, BrowserWindow, ipcMain, dialog, shell } = require('electron');
const fs = require('fs');
const path = require('path');
const { execFile } = require('child_process');
const { loadCatalog } = require('./lib/catalog');

// Своя папка настроек: %APPDATA%/Studio (Windows), ~/.config/Studio (Linux)
app.setName('Studio');
app.setPath('userData', path.join(app.getPath('appData'), 'Studio'));

// DartPad (Flutter-превью) использует новые исключения WebAssembly
app.commandLine.appendSwitch('js-flags', '--experimental-wasm-exnref');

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
  if (gitOk) { try { branch = (await git(['rev-parse', '--abbrev-ref', 'HEAD'], src.root)).trim(); } catch {} }
  watch(src.root);
  return { ...cat, source: { root: src.root, kind: src.kind, git: gitOk, branch } };
}

// Что пришло в удалённой ветке: группируем по компонентам
async function checkUpdates() {
  const { root, kind } = source();
  if (kind !== 'repo' || !(await isGit(root))) return { ok: false, reason: 'nogit' };
  try {
    await git(['fetch', '--quiet'], root);
    const behind = +(await git(['rev-list', '--count', 'HEAD..@{u}'], root)).trim();
    if (!behind) { pending = null; return { ok: true, behind: 0, changes: [], commits: [] }; }
    const commits = (await git(['log', 'HEAD..@{u}', '--format=%h%x09%an%x09%ar%x09%s'], root))
      .trim().split('\n').filter(Boolean).map((l) => { const [hash, who, when, msg] = l.split('\t'); return { hash, who, when, msg }; });
    const files = (await git(['diff', '--name-status', 'HEAD...@{u}'], root)).trim().split('\n').filter(Boolean)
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
      else if ((m = file.match(/^projects\/([^/]+)\//))) put('p:' + m[1], 'Проект ' + m[1], file.endsWith('project.json') ? kindOf : 'mod', file);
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
ipcMain.handle('updates:accept', async () => {
  const { root } = source();
  try {
    await git(['merge', '--ff-only', '@{u}'], root);
    pending = null;
    return { ok: true };
  } catch (e) {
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

app.whenReady().then(() => {
  win = new BrowserWindow({
    width: 1360, height: 880, minWidth: 900, minHeight: 600,
    backgroundColor: '#0B0B0D', title: 'Студия', autoHideMenuBar: true,
    webPreferences: { preload: path.join(__dirname, 'preload.js'), contextIsolation: true, nodeIntegration: false },
  });
  win.loadFile(path.join(__dirname, 'ui', 'index.html'));
  // ссылки наружу — в браузер
  win.webContents.setWindowOpenHandler(({ url }) => { if (/^https:\/\//.test(url)) shell.openExternal(url); return { action: 'deny' }; });
  setTimeout(poll, 3000);
  setInterval(poll, 5 * 60 * 1000);
});
app.on('window-all-closed', () => app.quit());
