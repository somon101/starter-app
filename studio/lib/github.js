// GitHub для Студии: вход по коду (device flow), список репозиториев, проекты Студии.
// Чистый Node без Electron: работает через fetch, поэтому его можно проверить с подставным fetch.
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

const API = 'https://api.github.com';
const SCOPE = 'repo delete_repo';

class GhError extends Error {
  constructor(msg, status) { super(msg); this.status = status; }
}

async function http(url, { method = 'GET', token, body, form } = {}) {
  const headers = { Accept: 'application/vnd.github+json', 'User-Agent': 'Studio', 'X-GitHub-Api-Version': '2022-11-28' };
  if (token) headers.Authorization = 'Bearer ' + token;
  if (body) headers['Content-Type'] = 'application/json';
  if (form) { headers.Accept = 'application/json'; headers['Content-Type'] = 'application/json'; }
  const res = await fetch(url, { method, headers, body: body ? JSON.stringify(body) : form ? JSON.stringify(form) : undefined });
  const text = await res.text();
  let data = null;
  try { data = text ? JSON.parse(text) : null; } catch { data = text; }
  return { status: res.status, ok: res.ok, data, headers: res.headers };
}

const msgOf = (r) => {
  if (r.status === 401) return 'GitHub не принял вход. Войди в Настройках заново.';
  if (r.status === 403) return (r.data && r.data.message) || 'GitHub не разрешил это действие.';
  if (r.status === 404) return 'Не найдено на GitHub.';
  if (r.status === 422) return (r.data && (r.data.errors && r.data.errors[0] && r.data.errors[0].message || r.data.message)) || 'GitHub не принял данные.';
  return (r.data && r.data.message) || 'Ошибка GitHub ' + r.status;
};
async function api(token, method, p, body, okStatuses = []) {
  const r = await http(p.startsWith('http') ? p : API + p, { method, token, body });
  if (!r.ok && !okStatuses.includes(r.status)) throw new GhError(msgOf(r), r.status);
  return r;
}

// ---------- вход по коду ----------
async function deviceStart(clientId) {
  const r = await http('https://github.com/login/device/code', { method: 'POST', form: { client_id: clientId, scope: SCOPE } });
  if (!r.ok || !r.data || !r.data.device_code) throw new GhError((r.data && (r.data.error_description || r.data.error)) || 'Не удалось начать вход. Проверь Client ID.', r.status);
  return r.data; // device_code, user_code, verification_uri, expires_in, interval
}
// → { token } | { wait: true, slow?: true } | { error }
async function devicePoll(clientId, deviceCode) {
  const r = await http('https://github.com/login/oauth/access_token', { method: 'POST', form: { client_id: clientId, device_code: deviceCode, grant_type: 'urn:ietf:params:oauth:grant-type:device_code' } });
  const d = r.data || {};
  if (d.access_token) return { token: d.access_token };
  if (d.error === 'authorization_pending') return { wait: true };
  if (d.error === 'slow_down') return { wait: true, slow: true };
  if (d.error === 'expired_token') return { error: 'Код устарел. Нажми «Войти через GitHub» ещё раз.' };
  if (d.error === 'access_denied') return { error: 'Вход отменён на GitHub.' };
  return { error: d.error_description || d.error || 'Вход не удался.' };
}
const me = async (token) => (await api(token, 'GET', '/user')).data;

// ---------- репозитории ----------
async function listRepos(token) {
  const out = [];
  for (let page = 1; page <= 5; page++) {
    const r = (await api(token, 'GET', `/user/repos?per_page=100&page=${page}&sort=pushed&affiliation=owner`)).data;
    out.push(...r);
    if (r.length < 100) break;
  }
  return out.filter((x) => !x.fork && !x.archived);
}
async function readFile(token, owner, repo, file) {
  const r = await api(token, 'GET', `/repos/${owner}/${repo}/contents/${encodeURIComponent(file).replace(/%2F/g, '/')}`, null, [404, 409]);
  if (!r.ok || !r.data || !r.data.content) return null;
  return { text: Buffer.from(r.data.content, 'base64').toString('utf8'), sha: r.data.sha };
}
async function studioMeta(token, owner, repo) {
  const f = await readFile(token, owner, repo, 'studio.json');
  if (!f) return null;
  try { const j = JSON.parse(f.text); return j && j.studio ? j : null; } catch { return null; }
}
async function tree(token, owner, repo, branch) {
  const r = await api(token, 'GET', `/repos/${owner}/${repo}/git/trees/${encodeURIComponent(branch)}?recursive=1`, null, [404, 409]);
  const m = new Map();
  if (r.ok && r.data && r.data.tree) for (const t of r.data.tree) if (t.type === 'blob') m.set(t.path, t.sha);
  return m;
}
const blobSha = (buf) => crypto.createHash('sha1').update(Buffer.concat([Buffer.from(`blob ${buf.length}\0`), buf])).digest('hex');

// ---------- какие файлы кладутся в проект ----------
const wantsFlutter = (plat) => /flutter/i.test(plat || '');
const wantsWeb = (plat) => /сайт/i.test(plat || '');
function readInfo(root, id) {
  try { return JSON.parse(fs.readFileSync(path.join(root, 'library', id, 'info.json'), 'utf8')); } catch { return null; }
}
// id компонентов вместе с теми, что они используют
function withUses(root, ids) {
  const seen = new Set();
  const add = (id) => { if (seen.has(id)) return; const i = readInfo(root, id); if (!i) return; (i.uses || []).forEach(add); seen.add(id); };
  ids.forEach(add);
  return [...seen];
}
// → [{ path, content: Buffer, group }]; group — 'tokens' или id компонента
function componentFiles(root, plat, ids) {
  const files = [];
  const put = (rel, dest, group) => {
    const f = path.join(root, rel);
    if (fs.existsSync(f)) files.push({ path: dest, content: fs.readFileSync(f), group });
  };
  if (wantsFlutter(plat)) for (const n of ['tokens.dart', 'colors.dart', 'sizes.dart']) put(`library/_tokens/${n}`, `lib/ui/${n}`, 'tokens');
  if (wantsWeb(plat)) put('library/_tokens/tokens.css', 'studio/tokens.css', 'tokens');
  for (const id of withUses(root, ids)) {
    const i = readInfo(root, id);
    if (wantsFlutter(plat) && i.flutter) put(`library/${id}/${i.flutter}`, `lib/ui/${path.basename(i.flutter)}`, id);
    if (wantsWeb(plat) && i.web) for (const k of ['css', 'js']) if (i.web[k]) put(`library/${id}/${i.web[k]}`, `studio/${path.basename(i.web[k])}`, id);
  }
  return files;
}
const studioJson = (name, plat, uses) => JSON.stringify({ studio: 1, name, platform: plat, uses }, null, 2) + '\n';
const rulesTemplate = (name, plat, uses) =>
  `# ${name}: правила проекта\n\nСначала прочитай правила Студии: AGENTS.md в этом репозитории. Эти правила их дополняют и не отменяют.\n\nПлатформа: ${plat}.\nКомпоненты из Студии: ${uses.join(', ') || 'пока нет'}.\n\n## Правила\n`;
function agentsText(root, name) {
  let rules = '';
  try { rules = fs.readFileSync(path.join(root, 'AGENTS.md'), 'utf8'); } catch {}
  return `# Проект «${name}»\n\nЭто проект Студии. Сначала правила Студии (ниже), потом RULES.md этого проекта. Компоненты из Студии лежат в lib/ui (Flutter) и studio (сайт): не придумывай своих.\n\n---\n\n${rules || '(копия правил Студии не найдена, возьми AGENTS.md из репозитория Студии)'}\n`;
}
function projectFiles(root, name, plat, uses) {
  const all = withUses(root, uses);
  return [
    { path: 'studio.json', content: Buffer.from(studioJson(name, plat, uses)), group: 'meta' },
    { path: 'AGENTS.md', content: Buffer.from(agentsText(root, name)), group: 'meta' },
    { path: 'RULES.md', content: Buffer.from(rulesTemplate(name, plat, all)), group: 'meta' },
    ...componentFiles(root, plat, uses),
  ];
}

// ---------- один commit со многими файлами ----------
async function commitFiles(token, owner, repo, branch, files, message) {
  if (!files.length) return null;
  const ref = (await api(token, 'GET', `/repos/${owner}/${repo}/git/ref/heads/${encodeURIComponent(branch)}`)).data;
  const base = (await api(token, 'GET', `/repos/${owner}/${repo}/git/commits/${ref.object.sha}`)).data;
  const items = [];
  for (const f of files) {
    const b = (await api(token, 'POST', `/repos/${owner}/${repo}/git/blobs`, { content: f.content.toString('base64'), encoding: 'base64' })).data;
    items.push({ path: f.path, mode: '100644', type: 'blob', sha: b.sha });
  }
  const t = (await api(token, 'POST', `/repos/${owner}/${repo}/git/trees`, { base_tree: base.tree.sha, tree: items })).data;
  const c = (await api(token, 'POST', `/repos/${owner}/${repo}/git/commits`, { message, tree: t.sha, parents: [ref.object.sha] })).data;
  await api(token, 'PATCH', `/repos/${owner}/${repo}/git/refs/heads/${encodeURIComponent(branch)}`, { sha: c.sha });
  return c.sha;
}

async function createProject(token, owner, root, { name, id, plat, uses, priv }, onStep = () => {}) {
  onStep(0);
  const r = (await api(token, 'POST', '/user/repos', { name: id, private: !!priv, auto_init: true, description: `Проект Студии «${name}»` })).data;
  onStep(1);
  const files = projectFiles(root, name, plat, uses);
  onStep(2);
  await commitFiles(token, r.owner.login, r.name, r.default_branch, files, 'Студия: проект создан');
  onStep(3);
  return { name: r.name, branch: r.default_branch, owner: r.owner.login };
}

// Подключить готовый репозиторий: чужие файлы не трогаем, добавляем только то, чего нет
async function connectProject(token, owner, root, repo, branch, { name, plat, uses }) {
  const have = await tree(token, owner, repo, branch);
  const files = projectFiles(root, name, plat, uses).filter((f) => f.path === 'studio.json' || !have.has(f.path));
  await commitFiles(token, owner, repo, branch, files, 'Студия: репозиторий подключён');
}

// Какие компоненты в проекте устарели: файла нет или он отличается от библиотеки
async function staleGroups(token, owner, repo, branch, root, meta) {
  const have = await tree(token, owner, repo, branch);
  const stale = new Set();
  for (const f of componentFiles(root, meta.platform, meta.uses || [])) if (have.get(f.path) !== blobSha(f.content)) stale.add(f.group);
  return [...stale];
}

async function updateProject(token, owner, repo, branch, root, meta, groups) {
  const want = new Set(groups);
  const files = componentFiles(root, meta.platform, meta.uses || []).filter((f) => want.has(f.group));
  const sha = await commitFiles(token, owner, repo, branch, files, 'Студия: обновлены компоненты');
  return { files: files.length, sha };
}

async function setUses(token, owner, repo, branch, root, meta, uses) {
  const j = studioJson(meta.name, meta.platform, uses);
  const old = new Set(withUses(root, meta.uses || []));
  const fresh = componentFiles(root, meta.platform, uses).filter((f) => f.group === 'tokens' || !old.has(f.group));
  await commitFiles(token, owner, repo, branch, [{ path: 'studio.json', content: Buffer.from(j), group: 'meta' }, ...fresh], 'Студия: изменён список компонентов');
}

async function addRule(token, owner, repo, text) {
  const line = `- ${String(text).replace(/\s+/g, ' ').trim()}\n`;
  const f = await readFile(token, owner, repo, 'RULES.md');
  const next = (f ? f.text.replace(/\s*$/, '\n') : '# Правила проекта\n\n## Правила\n') + line;
  await api(token, 'PUT', `/repos/${owner}/${repo}/contents/RULES.md`, { message: 'Студия: новое правило проекта', content: Buffer.from(next).toString('base64'), ...(f ? { sha: f.sha } : {}) });
}
const rulesOf = (text) => String(text || '').split('\n').filter((l) => /^\s*-\s+/.test(l)).map((l) => l.replace(/^\s*-\s+/, '').trim());

async function lastCommits(token, owner, repo, n = 4) {
  const r = await api(token, 'GET', `/repos/${owner}/${repo}/commits?per_page=${n}`, null, [409]);
  return r.ok ? r.data.map((c) => ({ msg: String(c.commit.message).split('\n')[0], when: c.commit.author && c.commit.author.date })) : [];
}

const rename = (token, owner, repo, to) => api(token, 'PATCH', `/repos/${owner}/${repo}`, { name: to });
const setPrivate = (token, owner, repo, priv) => api(token, 'PATCH', `/repos/${owner}/${repo}`, { private: !!priv });
const remove = (token, owner, repo) => api(token, 'DELETE', `/repos/${owner}/${repo}`);

// одновременно не больше n запросов
async function pool(items, n, fn) {
  const out = new Array(items.length);
  let i = 0;
  await Promise.all(Array.from({ length: Math.min(n, items.length) }, async () => {
    while (i < items.length) { const k = i++; out[k] = await fn(items[k], k); }
  }));
  return out;
}

const PLATFORMS = ['Flutter', 'Сайт', 'Flutter + сайт', 'Python backend'];
const slugify = (s) => {
  const TR = { а: 'a', б: 'b', в: 'v', г: 'g', д: 'd', е: 'e', ё: 'e', ж: 'zh', з: 'z', и: 'i', й: 'y', к: 'k', л: 'l', м: 'm', н: 'n', о: 'o', п: 'p', р: 'r', с: 's', т: 't', у: 'u', ф: 'f', х: 'h', ц: 'ts', ч: 'ch', ш: 'sh', щ: 'sch', ъ: '', ы: 'y', ь: '', э: 'e', ю: 'yu', я: 'ya' };
  return String(s).toLowerCase().split('').map((c) => (TR[c] !== undefined ? TR[c] : c)).join('').replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
};

module.exports = { GhError, deviceStart, devicePoll, me, listRepos, studioMeta, readFile, tree, blobSha, projectFiles, componentFiles, withUses, commitFiles, createProject, connectProject, staleGroups, updateProject, setUses, addRule, rulesOf, lastCommits, rename, setPrivate, remove, pool, PLATFORMS, slugify };
