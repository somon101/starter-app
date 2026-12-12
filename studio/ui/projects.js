// Студия: разделы «Проекты» (репозитории GitHub карточками «Превью») и «Настройки» (GitHub, папка Студии).
// Данные и действия идут через window.studio.gh (main.js). Карточка берёт стили из компонента library/project-preview.
window.StudioProjects = (() => {
  let C = null; // { S, desk, esc, ic, toast, dialog, closeLayer, rerender }
  let G = null; // состояние входа GitHub
  const P = { data: null, err: '', loading: false, q: '', open: null, det: null, sec: 'gh', mode: 'new', busy: false, syncing: false };

  const KIND = { 'Flutter': 'phone', 'Сайт': 'web', 'Flutter + сайт': 'phone', 'Python backend': 'server' };
  const STAGE = {
    phone: '<div class="pp-ph"><i class="pp-h"></i><i class="pp-a"></i><i></i><i style="width:80%"></i><div class="pp-nav"><b></b><b></b><b></b></div></div>',
    web: '<div class="pp-br"><div class="pp-tb"><b></b><b></b><b></b></div><div class="pp-in"><i class="pp-h"></i><i class="pp-t pp-a"></i><i class="pp-t"></i><i class="pp-t"></i></div></div>',
    code: '<div class="pp-tm"><div><span>&lt;/&gt;</span> код</div><div>&nbsp;&nbsp;<span>fn</span> main()</div><div>&nbsp;&nbsp;&nbsp;&nbsp;return 0</div><div>}</div></div>',
    server: '<div class="pp-tm"><div><span>$</span> python app.py</div><div>Сервер запущен :8000</div><div><span>GET</span> /api/list 200</div><div><span>POST</span> /api/add 201</div></div>',
  };
  // вид картинки по языку GitHub, если репозиторий ещё не проект Студии
  const LANG = { Dart: 'phone', Kotlin: 'phone', Swift: 'phone', HTML: 'web', CSS: 'web', SCSS: 'web', JavaScript: 'web', TypeScript: 'web', Vue: 'web', Svelte: 'web', Astro: 'web', PHP: 'web', Python: 'server', Go: 'server', Ruby: 'server', Java: 'server', 'C#': 'server', Rust: 'server', Shell: 'server' };
  const kindOf = (r) => (r.studio ? KIND[r.plat] || 'phone' : LANG[r.lang] || 'code');
  const platOf = (r) => (r.studio ? r.plat : r.lang === 'Dart' ? 'Flutter' : r.lang || 'Код');
  const COLS = ['plan', 'info', 'ok', 'run'];
  const colOf = (id) => COLS[[...String(id)].reduce((a, c) => a + c.charCodeAt(0), 0) % 4];
  const PLAT = ['Flutter', 'Сайт', 'Flutter + сайт', 'Python backend'];
  const TR = { а: 'a', б: 'b', в: 'v', г: 'g', д: 'd', е: 'e', ё: 'e', ж: 'zh', з: 'z', и: 'i', й: 'y', к: 'k', л: 'l', м: 'm', н: 'n', о: 'o', п: 'p', р: 'r', с: 's', т: 't', у: 'u', ф: 'f', х: 'h', ц: 'ts', ч: 'ch', ш: 'sh', щ: 'sch', ъ: '', ы: 'y', ь: '', э: 'e', ю: 'yu', я: 'ya' };
  const slug = (s) => String(s).toLowerCase().split('').map((c) => (TR[c] !== undefined ? TR[c] : c)).join('').replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');

  const esc = (s) => C.esc(s);
  const ic = (k) => C.ic(k);
  const svg = (b, z = 15) => `<svg width="${z}" height="${z}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${b}</svg>`;
  const I = {
    lock: svg('<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>', 14),
    globe: svg('<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c3 3.5 3 14.5 0 18M12 3c-3 3.5-3 14.5 0 18"/>', 14),
    more: svg('<circle cx="5" cy="12" r="1"/><circle cx="12" cy="12" r="1"/><circle cx="19" cy="12" r="1"/>', 17),
    ext: svg('<path d="M14 4h6v6M20 4l-9 9M18 14v5a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1h5"/>', 16),
    x: svg('<path d="M6 6l12 12M18 6L6 18"/>', 16),
    edit: svg('<path d="M4 20h4L19 9l-4-4L4 16z"/>'),
    trash: svg('<path d="M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13"/>'),
    box: svg('<path d="M4 8l8-4 8 4v8l-8 4-8-4z"/><path d="M4 8l8 4 8-4M12 12v8"/>', 13),
    clock: svg('<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>', 13),
    branch: svg('<circle cx="6" cy="5" r="2"/><circle cx="6" cy="19" r="2"/><circle cx="18" cy="8" r="2"/><path d="M6 7v10M18 10c0 4-6 3-12 7"/>'),
    check: svg('<path d="M5 12l5 5 9-10"/>', 14),
    dash: svg('<path d="M6 12h12"/>', 14),
    warn: svg('<path d="M12 4l9 16H3z"/><path d="M12 10v4M12 17v.5"/>', 16),
    search: svg('<circle cx="11" cy="11" r="6"/><path d="M20 20l-4.5-4.5"/>', 15),
    gh: svg('<path d="M9 19c-4 1.5-4-2-6-2.5M15 21v-3.5c0-1 .1-1.4-.5-2 2.8-.3 5.5-1.4 5.5-6a4.6 4.6 0 0 0-1.3-3.2 4.3 4.3 0 0 0-.1-3.2s-1.1-.3-3.5 1.3a12 12 0 0 0-6.2 0C6.5 2.8 5.4 3.1 5.4 3.1a4.3 4.3 0 0 0-.1 3.2A4.6 4.6 0 0 0 4 9.5c0 4.6 2.7 5.7 5.5 6-.6.6-.6 1.2-.5 2V21"/>', 17),
    sync: svg('<path d="M20 12a8 8 0 0 1-14 5.3M4 12a8 8 0 0 1 14-5.3"/><path d="M18 3v4h-4M6 21v-4h4"/>'),
    out: svg('<path d="M15 4h4a1 1 0 0 1 1 1v14a1 1 0 0 1-1 1h-4M10 16l-4-4 4-4M6 12h10"/>'),
    folder: svg('<path d="M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>', 16),
  };

  const comps = () => C.S.cat.components.filter((c) => c.variants && c.variants.length && !c.phone);
  const cname = (id) => (C.S.cat.components.find((c) => c.id === id) || { title: id }).title;
  const page = () => C.S.page;
  function ago(iso) {
    if (!iso) return '';
    const s = Math.max(0, (Date.now() - new Date(iso).getTime()) / 1000);
    const u = [[60, 'секунду', 1], [3600, 'минуту', 60], [86400, 'час', 3600], [86400 * 30, 'день', 86400], [86400 * 365, 'месяц', 86400 * 30], [Infinity, 'год', 86400 * 365]];
    if (s < 60) return 'только что';
    const rtf = new Intl.RelativeTimeFormat('ru', { numeric: 'auto' });
    const names = ['minute', 'hour', 'day', 'month', 'year'];
    for (let i = 1; i < u.length; i++) if (s < u[i][0]) return rtf.format(-Math.floor(s / u[i][2]), names[i - 1]);
    return '';
  }
  const items = () => (P.data && P.data.items) || [];
  const mine = () => items().filter((x) => x.studio);
  const find = (id) => items().find((x) => x.id === id);
  const stat = (n, one, few, many) => `${n} ${n % 10 === 1 && n % 100 !== 11 ? one : n % 10 >= 2 && n % 10 <= 4 && (n % 100 < 12 || n % 100 > 14) ? few : many}`;

  // ---------- данные ----------
  async function load(force) {
    if (!C.desk || !G || !G.connected || P.loading) return;
    P.loading = true; P.err = '';
    const r = await C.desk.gh.projects(!!force);
    P.loading = false;
    if (r.ok) P.data = r; else P.err = r.error;
    if (page() === 'projects' || page() === 'settings') C.rerender();
    if (P.open) drawSheet();
  }
  const reload = () => load(true);

  // ---------- шапка ----------
  const acts = () => (C.desk && G && G.connected ? `<button class="pill acc add" data-pj-new="1">${ic('plus')}Проект</button>` : '');
  const user = () => (G && G.connected && G.user ? G.user.login : null);

  // ---------- проекты ----------
  const empty = (html) => `<div class="empty pjempty">${html}</div>`;
  function ensureCss() {
    let st = document.getElementById('pjlib');
    const c = C.S.cat.components.find((x) => x.id === 'project-preview');
    const css = (C.S.cat.tokens && C.S.cat.tokens.css || '') + '\n' + (c && c.web && c.web.css ? c.web.css.code : '');
    if (!st) { st = document.createElement('style'); st.id = 'pjlib'; document.head.append(st); }
    if (st.textContent !== css) st.textContent = css;
  }
  function card(r) {
    const vis = r.priv ? `<span class="pp-vi" title="Закрытый">${I.lock}</span>` : `<span class="pp-vi pp-vi--pub" title="Открытый">${I.globe}</span>`;
    const dot = !r.studio ? '<span class="pp-dot pp-dot--off" title="Не подключён к Студии"></span>'
      : r.old.length ? `<span class="pp-dot" title="Есть обновления компонентов: ${r.old.length}"></span>` : '';
    return `<div class="pp" style="--pc:var(--${colOf(r.id)})" data-pj-open="${esc(r.id)}" tabindex="0" role="button" aria-label="${esc(r.name)}">
      ${dot}
      <div class="pp-stage">${STAGE[kindOf(r)]}</div>
      <div class="pp-bd"><div class="pp-w"><b class="pp-name">${esc(r.name)}</b><span class="pp-m">${esc(platOf(r))} · ${esc(ago(r.when))}</span></div>${vis}<button class="pp-more" data-pj-menu="${esc(r.id)}" aria-label="Ещё">${I.more}</button></div></div>`;
  }
  const shown = () => {
    const q = P.q.trim().toLowerCase();
    return items().filter((x) => !x.self && (!q || (x.name + ' ' + x.id).toLowerCase().includes(q)))
      .sort((a, b) => String(b.when).localeCompare(String(a.when)));
  };
  const gridHtml = () => shown().map(card).join('');
  function renderProjects(B) {
    if (!C.desk) { B.innerHTML = empty('<b class="zero">0</b>Проекты на GitHub работают в программе Студии для компьютера.'); return; }
    if (!G) { B.innerHTML = '<p class="lead">Загрузка…</p>'; return; }
    if (!G.connected) {
      B.innerHTML = empty(`<b class="zero">0</b>GitHub не подключён. Подключи его в «Настройках», и проекты появятся здесь сами.<button class="pill acc" data-pj-settings="1">Открыть настройки</button>`);
      return;
    }
    ensureCss();
    if (!P.data && !P.loading && !P.err) load(false);
    if (P.err && !P.data) { B.innerHTML = empty(`<b class="zero">0</b>${esc(P.err)}<button class="pill" data-pj-sync="1">Повторить</button>`); return; }
    if (!P.data) { B.innerHTML = '<p class="lead">Читаю репозитории…</p>'; return; }
    const n = items().filter((x) => !x.self).length;
    B.innerHTML = n
      ? `<label class="pjsrch">${I.search}<input type="text" data-pj-q="1" value="${esc(P.q)}" placeholder="Найти проект" aria-label="Найти проект"></label>
         <div class="pjgrid" id="pjgrid">${gridHtml()}</div><div class="empty pjnone" id="pjnone" hidden><b class="zero">0</b>Ничего не найдено. Измени запрос.</div>`
      : empty(`<b class="zero">0</b>Репозиториев 0. Нажми «+ Проект» вверху справа и создай первый.`);
    toggleNone();
  }
  function toggleNone() { const n = document.getElementById('pjnone'); if (n) n.hidden = !!shown().length || !P.q.trim(); }

  // ---------- шторка проекта ----------
  const closeSheet = () => { const e = document.getElementById('pjsheet'); if (e) e.remove(); P.open = null; P.det = null; };
  async function openSheet(id) {
    P.open = id; P.det = null;
    drawSheet();
    const r = find(id);
    if (!r || !r.studio) return;
    const d = await C.desk.gh.detail(id, r.branch);
    if (P.open !== id) return;
    P.det = d.ok ? d : { error: d.error };
    drawSheet();
  }
  function drawSheet() {
    const r = find(P.open);
    if (!r) { closeSheet(); return; }
    let el = document.getElementById('pjsheet');
    if (!el) { el = document.createElement('div'); el.id = 'pjsheet'; document.body.append(el); }
    const d = P.det && !P.det.error ? P.det : null;
    const old = d ? d.old : r.old;
    const rows = r.uses.map((u) => `<div class="pjli"><span class="pjdot${old.includes(u) ? ' old' : ''}"></span><span>${esc(cname(u))}</span><span class="sp"></span>${old.includes(u) ? `<span class="m">есть новее</span><button class="pill sm" data-pj-upd="${esc(u)}">Обновить</button>` : '<span class="m">свежий</span>'}</div>`).join('');
    const tok = old.includes('tokens') ? `<div class="pjli"><span class="pjdot old"></span><span>Токены (цвета, размеры)</span><span class="sp"></span><span class="m">есть новее</span><button class="pill sm" data-pj-upd="tokens">Обновить</button></div>` : '';
    el.innerHTML = `<div class="pjbg" data-pj-close="1"></div>
      <aside class="pjs" role="dialog" aria-label="${esc(r.name)}">
        <div class="pjsh"><h2>${esc(r.name)}</h2>
          <button class="pjib" data-pj-gh="${esc(r.id)}" title="Открыть на GitHub" aria-label="Открыть на GitHub">${I.ext}</button>
          <button class="pjib" data-pj-menu="${esc(r.id)}" title="Ещё" aria-label="Ещё">${I.more}</button>
          <button class="pjib" data-pj-close="1" aria-label="Закрыть">${I.x}</button></div>
        <div class="pjsb">
          <div class="pjmeta"><span>${I.gh}github.com/${esc(G.user.login)}/${esc(r.id)}</span>${r.plat ? `<span>${I.box}${esc(r.plat)}</span>` : ''}<span>${I.clock}${esc(ago(r.when))}</span></div>
          <div class="pjsec"><h4>Кто видит</h4>
            <div class="seg pjvis"><button class="${r.priv ? 'on' : ''}" data-pj-vis="priv">${I.lock} Закрытый</button><button class="${r.priv ? '' : 'on'}" data-pj-vis="pub">${I.globe} Открытый</button></div>
            <p class="note">${r.priv ? 'Только ты и те, кого ты пригласишь на GitHub.' : 'Код виден всем в интернете.'}</p></div>
          ${r.studio ? `
          <div class="pjsec"><h4>Компоненты из Студии · ${r.uses.length}</h4>
            <div class="pjbox">${rows}${tok}<div class="pjli"><button class="pill sm" data-pj-addc="1">+ Компонент</button><span class="sp"></span>${old.length ? `<button class="pill sm" data-pj-updall="1">Обновить все · ${old.length}</button>` : ''}</div></div>
            <p class="note">«Обновить» кладёт свежий код из Студии в репозиторий проекта одним коммитом.</p></div>
          <div class="pjsec"><h4>Правила проекта · RULES.md</h4>
            ${P.det === null ? '<p class="note">Читаю…</p>' : d ? `<div class="pjbox pjrules">${d.rules.length ? d.rules.map((x, i) => `<div>${i + 1}. ${esc(x)}</div>`).join('') : '<div>Правил 0. Добавь первое: агент проекта прочитает его после правил Студии.</div>'}</div>` : `<p class="err">${esc(P.det.error)}</p>`}
            <form class="addr" data-pj-rule="1"><input type="text" placeholder="Новое правило проекта" aria-label="Новое правило"><button class="pill">Добавить</button></form></div>
          <div class="pjsec"><h4>Последние изменения</h4>
            <div class="pjbox">${d ? (d.commits.map((c) => `<div class="pjli">${I.branch}<span>${esc(c.msg)}</span><span class="sp"></span><span class="m">${esc(ago(c.when))}</span></div>`).join('') || '<div class="pjli"><span class="m">Изменений 0</span></div>') : '<div class="pjli"><span class="m">Читаю…</span></div>'}</div></div>`
          : `<div class="pjsec"><h4>Не подключён к Студии</h4><p class="note">Студия положит в репозиторий studio.json, AGENTS.md и RULES.md. Твои файлы не меняются.</p><button class="pill acc" style="justify-self:start" data-pj-conn="${esc(r.id)}">Подключить к Студии</button></div>`}
        </div></aside>`;
  }

  // ---------- меню «⋯» ----------
  const unmenu = () => { const m = document.getElementById('pjmenu'); if (m) m.remove(); };
  function menu(id, btn) {
    unmenu();
    const r = find(id); if (!r) return;
    const m = document.createElement('div'); m.className = 'pjmenu'; m.id = 'pjmenu';
    m.innerHTML = `<button data-pj-gh="${esc(id)}">${I.ext} Открыть на GitHub</button>
      ${r.self ? '' : `<button data-pj-ren="${esc(id)}">${I.edit} Переименовать</button><button data-pj-vis2="${esc(id)}">${r.priv ? I.globe + ' Сделать открытым' : I.lock + ' Сделать закрытым'}</button><hr><button class="red" data-pj-del="${esc(id)}">${I.trash} Удалить репозиторий</button>`}`;
    document.body.append(m);
    const b = btn.getBoundingClientRect(), w = m.offsetWidth, h = m.offsetHeight;
    m.style.left = Math.max(8, Math.min(b.right - w, innerWidth - w - 8)) + 'px';
    m.style.top = Math.max(8, b.bottom + h + 12 > innerHeight ? b.top - h - 6 : b.bottom + 6) + 'px';
  }

  // ---------- окна ----------
  const D = (html) => C.dialog(html);
  const errP = '<p class="err" id="pjerr"></p>';
  const setErr = (t) => { const e = document.getElementById('pjerr'); if (e) e.textContent = t || ''; };
  const optsPlat = () => `<div class="opts">${PLAT.map((p, i) => `<label><input type="radio" name="pl" value="${p}"${i ? '' : ' checked'}>${p}</label>`).join('')}</div>`;
  const DEF = ['button', 'field', 'toggle'];
  const optsComps = () => `<div class="opts">${comps().slice().sort((x, y) => (x.order || 0) - (y.order || 0)).map((c) => `<label><input type="checkbox" name="cp" value="${esc(c.id)}"${DEF.includes(c.id) ? ' checked' : ''}>${esc(c.title)}</label>`).join('')}</div>`;

  function newDlg() {
    const ex = P.mode === 'old';
    const free = items().filter((x) => !x.studio && !x.self);
    D(`<form class="dlg-f" id="pjnf"><h2>Новый проект</h2>
      <div class="seg pjmode"><button type="button" class="${ex ? '' : 'on'}" data-pj-mode="new">Новый репозиторий</button><button type="button" class="${ex ? 'on' : ''}" data-pj-mode="old">Уже есть на GitHub</button></div>
      ${ex ? `<div class="lbl">Какой репозиторий подключить</div>
        <div class="pjpick">${free.length ? free.map((r, i) => `<label><input type="radio" name="ex" value="${esc(r.id)}"${i ? '' : ' checked'}><b>${esc(r.id)}</b><span>${r.priv ? 'закрытый' : 'открытый'} · ${esc(ago(r.when))}</span></label>`).join('') : '<p class="note">Подключать нечего: все твои репозитории уже проекты Студии. Репозиториев: 0.</p>'}</div>
        <div class="lbl">Платформа</div>${optsPlat()}<div class="lbl">Что взять из Студии</div>${optsComps()}
        <p class="note">Студия добавит в репозиторий studio.json, AGENTS.md и RULES.md. Твои файлы не меняются.</p>`
      : `<div class="lbl">Название</div><input class="pjin" type="text" id="pjnn" placeholder="Например, Искра" required autocomplete="off">
        <p class="note" id="pjslug">Репозиторий: <b>github.com/${esc(G.user.login)}/…</b></p>
        <div class="lbl">Платформа</div>${optsPlat()}<div class="lbl">Что взять из Студии</div>${optsComps()}
        <div class="lbl">Кто видит</div>
        <div class="pjvrow"><label><input type="radio" name="vis" value="priv" checked><b>${I.lock} Закрытый</b><span>Только ты. Можно открыть позже.</span></label>
          <label><input type="radio" name="vis" value="pub"><b>${I.globe} Открытый</b><span>Код виден всем в интернете.</span></label></div>
        <p class="note">В репозиторий сразу лягут токены, выбранные компоненты, AGENTS.md и RULES.md.</p>`}
      ${errP}
      <div class="row-end"><button type="button" class="pill" data-act="close">Отмена</button><button class="pill acc" id="pjok"${ex ? (free.length ? '' : ' disabled') : ' disabled'}>${ex ? 'Подключить' : 'Создать'}</button></div></form>`);
    const n = document.getElementById('pjnn');
    if (n) { n.focus(); n.oninput = slugCheck; }
  }
  function slugCheck() {
    const v = document.getElementById('pjnn').value, s = slug(v), taken = items().some((r) => r.id === s);
    document.getElementById('pjslug').innerHTML = `Репозиторий: <b>github.com/${esc(G.user.login)}/${esc(s || '…')}</b>${taken ? ' <span style="color:var(--bad)">· такой уже есть</span>' : ''}`;
    document.getElementById('pjok').disabled = !s || taken;
  }
  function steps(k, names, err) {
    return `<div class="pjsteps">${names.map((t, i) => `<div class="${i < k ? 'done' : i === k && !err ? 'now' : ''}"><i>${i < k ? I.check : ''}</i>${t}</div>`).join('')}</div>`;
  }
  async function createFlow(f) {
    const name = f.querySelector('#pjnn').value.trim(), id = slug(name);
    const body = { name, plat: f.querySelector('[name=pl]:checked').value, uses: [...f.querySelectorAll('[name=cp]:checked')].map((x) => x.value), priv: f.querySelector('[name=vis]:checked').value === 'priv' };
    const names = ['Создаю репозиторий на GitHub', 'Кладу токены и компоненты', 'Пишу AGENTS.md и RULES.md', 'Отправляю первый коммит'];
    const draw = (k, err) => D(`<div class="dlg-f"><h2>Создаю «${esc(name)}»</h2><p class="note">github.com/${esc(G.user.login)}/${esc(id)} · ${body.priv ? 'закрытый' : 'открытый'}</p>${steps(k, names, err)}${err ? `<p class="err">${esc(err)}</p><div class="row-end"><button class="pill" data-act="close">Закрыть</button></div>` : ''}</div>`);
    draw(0);
    C.desk.gh.onStep && (P.stepFn = (i) => draw(i));
    const r = await C.desk.gh.create(body);
    P.stepFn = null;
    if (!r.ok) { draw(0, r.error); return; }
    C.closeLayer(); P.q = ''; await reload(); C.toast(`Проект «${name}» создан`);
  }
  async function connectFlow(f) {
    const ex = f.querySelector('[name=ex]:checked'); if (!ex) return;
    const r0 = find(ex.value);
    const ok = document.getElementById('pjok'); ok.disabled = true;
    const r = await C.desk.gh.connect({ id: ex.value, branch: r0 && r0.branch, plat: f.querySelector('[name=pl]:checked').value, uses: [...f.querySelectorAll('[name=cp]:checked')].map((x) => x.value) });
    if (!r.ok) { setErr(r.error); ok.disabled = false; return; }
    C.closeLayer(); await reload(); C.toast(`«${ex.value}» подключён к Студии`);
  }
  function visDlg(id, toPub) {
    const r = find(id);
    D(`<div class="dlg-f"><h2>${toPub ? 'Сделать открытым?' : 'Сделать закрытым?'}</h2>
      ${toPub ? `<div class="pjwarn">${I.warn}<span>Код «${esc(r.name)}» и вся история изменений станут видны всем в интернете. Проверь, что в нём нет паролей и ключей.</span></div>` : '<p class="note">Код увидишь только ты и те, кого ты пригласишь.</p>'}${errP}
      <div class="row-end"><button class="pill" data-act="close">Отмена</button><button class="pill acc" data-pj-setvis="${esc(id)}" data-v="${toPub ? 'pub' : 'priv'}">${toPub ? 'Открыть' : 'Закрыть'}</button></div></div>`);
  }
  function renDlg(id) {
    const r = find(id);
    D(`<form class="dlg-f" data-pj-renf="${esc(id)}"><h2>Переименовать</h2><div class="lbl">Название</div><input class="pjin" id="pjrn" type="text" value="${esc(r.name)}" autocomplete="off">
      <p class="note">Адрес на GitHub тоже поменяется. Старый адрес GitHub будет перенаправлять на новый.</p>${errP}
      <div class="row-end"><button type="button" class="pill" data-act="close">Отмена</button><button class="pill acc">Сохранить</button></div></form>`);
    document.getElementById('pjrn').select();
  }
  function delDlg(id) {
    const r = find(id);
    D(`<form class="dlg-f" data-pj-delf="${esc(id)}"><h2>Удалить «${esc(r.name)}»?</h2>
      <div class="pjwarn bad">${I.warn}<span>Репозиторий удалится с GitHub вместе с кодом и историей. Вернуть его нельзя.</span></div>
      <div class="lbl">Чтобы подтвердить, введи <b style="color:var(--ink)">${esc(id)}</b></div><input class="pjin" id="pjdn" type="text" autocomplete="off" aria-label="Название для подтверждения">${errP}
      <div class="row-end"><button type="button" class="pill" data-act="close">Отмена</button><button class="pill pjred" id="pjdok" disabled>Удалить</button></div></form>`);
    const d = document.getElementById('pjdn'); d.focus(); d.oninput = () => { document.getElementById('pjdok').disabled = d.value.trim() !== id; };
  }
  function addcDlg() {
    const r = find(P.open); if (!r) return;
    const rest = comps().filter((c) => !r.uses.includes(c.id));
    D(`<form class="dlg-f" data-pj-addcf="${esc(r.id)}"><h2>Добавить компоненты</h2>
      ${rest.length ? `<div class="opts">${rest.map((c) => `<label><input type="checkbox" name="cp" value="${esc(c.id)}">${esc(c.title)}</label>`).join('')}</div>` : '<p class="note">Все компоненты Студии уже в проекте. Добавлять нечего: 0.</p>'}${errP}
      <div class="row-end"><button type="button" class="pill" data-act="close">Отмена</button><button class="pill acc"${rest.length ? '' : ' disabled'}>Добавить</button></div></form>`);
  }

  // ---------- настройки ----------
  const PERMS = `<div class="stperm"><div>${I.check}Читать твои репозитории, включая закрытые</div><div>${I.check}Создавать репозитории и менять в них файлы</div><div>${I.check}Переименовывать и делать закрытыми или открытыми</div><div>${I.check}Удалять репозиторий, только после ввода названия</div><div class="m">${I.dash}Другие твои данные на GitHub Студия не видит</div></div>`;
  function ghSection() {
    if (!G) return '<p class="lead">Загрузка…</p>';
    if (G.login && !G.login.error) return `<div class="stc"><h2>GitHub</h2><div class="stctr"><p class="note">Мы открыли страницу GitHub в браузере. Введи там этот код:</p><div class="stcode">${esc(G.login.code)}</div>
      <button class="pill" data-st-copy="${esc(G.login.code)}">Скопировать код</button><button class="pill sm" data-st-open="${esc(G.login.uri)}">Открыть страницу ещё раз</button>
      <div class="pjsteps"><div class="now"><i></i>Жду подтверждения на GitHub…</div></div><button class="pill" data-st-cancel="1">Отмена</button></div></div>`;
    if (G.connected) {
      const n = items().length;
      return `<div class="stc"><h2>GitHub</h2><div class="stacc"><span class="av" style="background:linear-gradient(140deg,#d7b0ff,#8b5cff)">${esc((G.user.login || '?')[0].toUpperCase())}</span>
        <div class="stw"><b>${esc(G.user.login)}</b><span class="stok"><i></i>Подключён${P.data ? ' · синхронизировано ' + esc(ago(P.data.at)) : ''}</span></div>
        <div class="stbtn"><button class="pill bad" data-st-logout="1">${I.out} Выйти</button></div></div>
        ${P.data ? `<div class="stkv"><small>Найдено</small><b>Репозиториев: ${n} · подключено к Студии: ${mine().length}</b></div>` : P.err ? `<p class="err">${esc(P.err)}</p>` : '<p class="note">Читаю репозитории…</p>'}
        ${G.memoryOnly ? '<p class="note">В этой системе нельзя надёжно хранить ключ, поэтому вход действует только до закрытия программы.</p>' : ''}
        <p class="note">Список проектов обновляется сам. «Выйти» убирает доступ из Студии, твои репозитории остаются на GitHub.</p></div>
        <div class="stc"><h2>Что разрешено Студии</h2>${PERMS}<p class="note">Отозвать доступ совсем можно в настройках GitHub.</p></div>`;
    }
    if (!G.client || P.editClient) return `<div class="stc"><h2>${G.client ? 'Client ID приложения GitHub' : 'Подключи приложение GitHub'}</h2>
      <p class="note">Один раз: зарегистрируй Студию у себя на GitHub. Это 2 минуты, ключей и паролей копировать не нужно.</p>
      <ol class="stol"><li>Открой <button class="link" data-st-open="https://github.com/settings/applications/new">github.com/settings/applications/new</button>.</li>
        <li>Название: Studio. Homepage URL и Callback URL: <b>https://github.com/${esc((C.S.cat.source && C.S.cat.source.owner) || 'somon101')}/starter-app</b>.</li>
        <li>Поставь галочку <b>Enable Device Flow</b> и нажми Register application.</li>
        <li>Скопируй <b>Client ID</b> (20 букв и цифр) и вставь сюда.</li></ol>
      <form class="addr" data-st-client="1"><input class="pjin" type="text" placeholder="Client ID" value="${esc(G.clientId || '')}" aria-label="Client ID" autocomplete="off" spellcheck="false">${P.editClient ? '<button type="button" class="pill" data-st-chgx="1">Отмена</button>' : ''}<button class="pill acc">Сохранить</button></form>${errP}</div>`;
    return `<div class="stc"><h2>GitHub</h2><div class="stctr"><p class="note">Студия сама увидит твои репозитории и сможет создавать новые. Ключи создавать и копировать не нужно.</p>
      ${G.login && G.login.error ? `<p class="err">${esc(G.login.error)}</p>` : ''}
      <button class="pill acc big" data-st-login="1">${I.gh} Войти через GitHub</button><p class="note">Client ID: ${esc(G.clientId)} · <button class="link" data-st-chg="1">изменить</button></p></div></div>
      <div class="stc"><h2>Что разрешишь Студии</h2>${PERMS}<p class="note">Отозвать доступ можно в любой момент в настройках GitHub.</p></div>`;
  }
  function folderSection() {
    const s = C.S.cat.source;
    const on = s.kind === 'repo';
    const cur = on
      ? `<div class="stkv"><small>Сейчас</small><b>${esc(s.root)}</b></div>${s.git ? `<div class="stkv"><small>Ветка</small><b>${esc(s.branch)}</b></div><div class="stok"><i></i>Подключена · обновления видны</div>` : '<p class="note">В папке нет git: обновления и изменения агентов не видны.</p>'}
        <div class="stbtn"><button class="pill" data-act="choose">${I.folder} Выбрать другую</button><button class="pill" data-open="">${I.ext} Открыть папку</button><button class="pill" data-act="reset">Отключить папку</button></div>`
      : `<div class="stkv"><small>Сейчас</small><b>${s.kind === 'web' ? 'Только просмотр' : 'Копия внутри программы'}</b></div><div class="pjwarn">${I.warn}<span>Без папки репозитория нет обновлений и изменений агентов. Выбери уже скачанную папку или скачай заново.</span></div>
        <div class="stbtn"><button class="pill" data-act="choose">${I.folder} Выбрать папку</button></div>`;
    return `<div class="stc"><h2>Папка Студии</h2>${cur}<p class="err" id="serr"></p></div>
      <div class="stc"><h2>Скачать репозиторий</h2><div class="addr"><input class="pjin" type="text" id="curl" value="https://github.com/somon101/starter-app.git" aria-label="Адрес репозитория"><button class="pill" data-act="clone">Скачать</button></div>
        <p class="note">Для закрытого репозитория git спросит вход в GitHub. Нужен установленный git.</p></div>`;
  }
  function renderSettings(B) {
    if (!C.desk) { B.innerHTML = empty('<b class="zero">0</b>Настройки работают в программе Студии для компьютера.'); return; }
    ensureCss();
    if (G && G.connected && !P.data && !P.loading && !P.err) load(false);
    B.innerHTML = `<div class="stlay"><nav class="stm" aria-label="Разделы настроек">
      <button class="${P.sec === 'gh' ? 'on' : ''}" data-st-sec="gh">${I.gh} GitHub${G && G.connected ? '<i class="dt"></i>' : ''}</button>
      <button class="${P.sec === 'fo' ? 'on' : ''}" data-st-sec="fo">${I.folder} Папка Студии</button></nav>
      <div class="stbody">${P.sec === 'gh' ? ghSection() : folderSection()}</div></div>`;
  }

  // ---------- события ----------
  async function onClick(e) {
    const t = e.target, q = (s) => t.closest(s);
    let el;
    if (!q('.pjmenu') && !q('[data-pj-menu]')) unmenu();
    if ((el = q('[data-pj-menu]'))) { e.stopPropagation(); menu(el.dataset.pjMenu, el); return; }
    if (q('[data-pj-new]')) { P.mode = 'new'; if (!P.data) await load(false); newDlg(); return; }
    if ((el = q('[data-pj-mode]'))) { P.mode = el.dataset.pjMode; newDlg(); return; }
    if (q('[data-pj-settings]')) { C.go('settings'); return; }
    if (q('[data-pj-sync]')) {
      if (G && G.connected) { P.syncing = true; C.rerender(); await reload(); P.syncing = false; C.rerender(); if (!P.err) C.toast('Список проектов обновлён'); }
      return;
    }
    if ((el = q('[data-pj-gh]'))) { unmenu(); const r = find(el.dataset.pjGh); if (r) C.desk.openUrl(r.url); return; }
    if ((el = q('[data-pj-ren]'))) { unmenu(); renDlg(el.dataset.pjRen); return; }
    if ((el = q('[data-pj-vis2]'))) { unmenu(); const r = find(el.dataset.pjVis2); visDlg(r.id, r.priv); return; }
    if ((el = q('[data-pj-del]'))) { unmenu(); delDlg(el.dataset.pjDel); return; }
    if ((el = q('[data-pj-vis]'))) { const r = find(P.open); if (r && (el.dataset.pjVis === 'pub') === r.priv) visDlg(r.id, el.dataset.pjVis === 'pub'); return; }
    if ((el = q('[data-pj-setvis]'))) {
      el.disabled = true;
      const r = await C.desk.gh.visibility(el.dataset.pjSetvis, el.dataset.v === 'priv');
      if (!r.ok) { setErr(r.error); el.disabled = false; return; }
      C.closeLayer(); await reload(); C.toast(el.dataset.v === 'priv' ? 'Репозиторий закрыт' : 'Репозиторий открыт'); return;
    }
    if (q('[data-pj-addc]')) { addcDlg(); return; }
    if ((el = q('[data-pj-upd]')) || (el = q('[data-pj-updall]'))) {
      const r = find(P.open); if (!r) return;
      el.disabled = true;
      const g = el.dataset.pjUpd ? [el.dataset.pjUpd] : null;
      const x = await C.desk.gh.update(r.id, r.branch, g);
      if (!x.ok) { C.toast('Не получилось: ' + x.error); el.disabled = false; return; }
      await reload(); P.det = null; openSheet(r.id); C.toast(x.files ? `Обновлено файлов: ${x.files}` : 'Всё уже свежее'); return;
    }
    if ((el = q('[data-pj-conn]'))) {
      const r = find(el.dataset.pjConn); el.disabled = true;
      const x = await C.desk.gh.connect({ id: r.id, branch: r.branch, plat: 'Flutter', uses: [] });
      if (!x.ok) { C.toast('Не получилось: ' + x.error); el.disabled = false; return; }
      await reload(); openSheet(r.id); C.toast(`«${r.id}» подключён к Студии`); return;
    }
    if (q('[data-pj-close]')) { closeSheet(); return; }
    if ((el = q('[data-pj-open]')) && !q('.pp-more')) { openSheet(el.dataset.pjOpen); return; }
    // настройки
    if ((el = q('[data-st-sec]'))) { P.sec = el.dataset.stSec; C.rerender(); return; }
    if (q('[data-st-login]')) {
      const r = await C.desk.gh.login();
      if (!r.ok) C.toast(r.error);
      return;
    }
    if (q('[data-st-cancel]')) { await C.desk.gh.cancel(); return; }
    if (q('[data-st-logout]')) { await C.desk.gh.logout(); P.data = null; P.err = ''; closeSheet(); C.toast('Вы вышли из GitHub'); return; }
    if (q('[data-st-chg]')) { P.editClient = true; C.rerender(); return; }
    if (q('[data-st-chgx]')) { P.editClient = false; C.rerender(); return; }
    if ((el = q('[data-st-copy]'))) { try { await navigator.clipboard.writeText(el.dataset.stCopy); } catch {} C.toast('Код скопирован'); return; }
    if ((el = q('[data-st-open]'))) { C.desk.openUrl(el.dataset.stOpen); return; }
  }
  async function onSubmit(e) {
    const f = e.target;
    if (f.id === 'pjnf') {
      e.preventDefault();
      if (P.mode === 'old') await connectFlow(f);
      else { const id = slug(f.querySelector('#pjnn').value); if (id && !items().some((r) => r.id === id)) await createFlow(f); }
      return;
    }
    if (f.dataset.pjRenf !== undefined) {
      e.preventDefault();
      const v = f.querySelector('#pjrn').value.trim(); if (!v) return;
      const r = await C.desk.gh.rename(f.dataset.pjRenf, v);
      if (!r.ok) { setErr(r.error); return; }
      C.closeLayer(); const o = P.open; await reload(); if (o) { P.open = r.id; openSheet(r.id); } C.toast('Переименовано'); return;
    }
    if (f.dataset.pjDelf !== undefined) {
      e.preventDefault();
      const id = f.dataset.pjDelf;
      const r = await C.desk.gh.remove(id, f.querySelector('#pjdn').value);
      if (!r.ok) { setErr(r.error); return; }
      C.closeLayer(); closeSheet(); await reload(); C.toast('Репозиторий удалён'); return;
    }
    if (f.dataset.pjAddcf !== undefined) {
      e.preventDefault();
      const r = find(f.dataset.pjAddcf);
      const add = [...f.querySelectorAll('[name=cp]:checked')].map((x) => x.value); if (!add.length) return;
      const x = await C.desk.gh.setUses(r.id, r.branch, [...r.uses, ...add]);
      if (!x.ok) { setErr(x.error); return; }
      C.closeLayer(); await reload(); openSheet(r.id); C.toast('Компоненты добавлены'); return;
    }
    if (f.dataset.pjRule !== undefined) {
      e.preventDefault();
      const inp = f.querySelector('input'), v = inp.value.trim(); if (!v) return;
      const x = await C.desk.gh.addRule(P.open, v);
      if (!x.ok) { C.toast(x.error); return; }
      openSheet(P.open); C.toast('Правило добавлено'); return;
    }
    if (f.dataset.stClient !== undefined) {
      e.preventDefault();
      const r = await C.desk.gh.setClient(f.querySelector('input').value);
      if (!r.ok) setErr(r.error); else P.editClient = false;
      return;
    }
  }

  function init(ctx) {
    C = ctx;
    if (!C.desk) return;
    const upd = (s) => { const was = G && G.connected; G = s; if (!s.connected) { P.data = null; P.err = ''; } if (s.connected && !was) { P.data = null; P.err = ''; } if (page() === 'projects' || page() === 'settings') C.rerender(); };
    C.desk.gh.state().then(upd);
    C.desk.gh.onState(upd);
    // список репозиториев обновляется сам раз в минуту, пока открыты «Проекты» или «Настройки»
    setInterval(() => { if (G && G.connected && P.data && (page() === 'projects' || page() === 'settings')) load(true); }, 60000);
    C.desk.gh.onStep((i) => { if (P.stepFn) P.stepFn(i); });
    document.addEventListener('click', onClick);
    document.addEventListener('submit', onSubmit);
    document.addEventListener('input', (e) => {
      const i = e.target.closest && e.target.closest('[data-pj-q]'); if (!i) return;
      P.q = i.value; const g = document.getElementById('pjgrid'); if (g) g.innerHTML = gridHtml(); toggleNone();
    });
    document.addEventListener('keydown', (e) => {
      if (e.key === 'Escape') { if (document.getElementById('pjmenu')) { unmenu(); e.stopImmediatePropagation(); } else if (document.getElementById('pjsheet') && !document.getElementById('layer').innerHTML) { closeSheet(); e.stopImmediatePropagation(); } }
      if ((e.key === 'Enter' || e.key === ' ') && e.target.matches && e.target.matches('.pp')) { e.preventDefault(); openSheet(e.target.dataset.pjOpen); }
    }, true);
    // вернулись в окно: подтягиваем свежий список
    window.addEventListener('focus', () => { if (G && G.connected && page() === 'projects' && P.data && Date.now() - P.data.at > 60000) load(true); });
  }
  return { init, acts, user, renderProjects, renderSettings };
})();
