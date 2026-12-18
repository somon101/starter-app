#!/usr/bin/env node
// Проверка правил Студии (AGENTS.md) на новых и изменённых файлах ветки.
// Студия учится: каждая ошибка, которую можно найти автоматически, становится проверкой здесь
// (см. «Как работать с владельцем», пункт 8). Старые файлы не трогаются, пока их не изменили.
// Запуск: node tools/rules-check.js  (сам вызывается из node tools/build.js --check)
const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

const root = path.resolve(__dirname, '..');
const sh = (c) => { try { return execSync(c, { cwd: root, stdio: ['ignore', 'pipe', 'ignore'] }).toString(); } catch { return null; } };

// Файлы ветки, которых нет в основной: изменённые коммитами и ещё не сохранённые.
function changedFiles() {
  const base = sh('git merge-base HEAD origin/main');
  if (!base) return null;
  const list = [sh(`git diff --name-only ${base.trim()} HEAD`), sh('git diff --name-only HEAD'), sh('git ls-files --others --exclude-standard')]
    .filter(Boolean).join('\n').split('\n').map((s) => s.trim()).filter(Boolean);
  return [...new Set(list)].filter((f) => fs.existsSync(path.join(root, f)));
}

// классы, которые компонент задаёт сам по себе: «.x {», а не внутри другого (.scr .x)
function rootClasses(t) {
  const out = new Set();
  for (const r of t.replace(/\/\*[\s\S]*?\*\//g, '').matchAll(/(^|\})\s*([^{}@]+)\{/g))
    for (const sel of r[2].split(',')) { const x = sel.trim().match(/^\.([a-zA-Z][\w-]*)$/); if (x) out.add(x[1]); }
  return out;
}

const EMOJI = /[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}\u{1F000}-\u{1F2FF}]/u;
const checks = [
  {
    // «Главные правила», пункт 2: цвета только из токенов
    test: (f) => /^library\/(?!_)[^/]+\/(web\/.*\.css|flutter\/.*\.dart)$/.test(f),
    // тень и затемнение (полупрозрачный чёрный: #0008, Color(0x66000000)) разрешены: токена для них нет
    run: (t) => {
      const s = t.replace(/\/\*[\s\S]*?\*\/|\/\/.*$/gm, '');
      const hex = (s.match(/#[0-9a-fA-F]{3,8}\b(?![-\w])/g) || []).filter((h) => !/^#(000[0-9a-fA-F]|000000[0-9a-fA-F]{2})$/.test(h));
      const dart = (s.match(/Color\(0x[0-9a-fA-F]{8}/g) || []).filter((h) => !/[0-9a-fA-F]{2}000000$/.test(h));
      const all = [...hex, ...dart];
      return all.length > 0 && `#код цвета в компоненте (${all.slice(0, 3).join(', ')}): только токены (var(--x), context.pal.x), новый цвет — в tokens/tokens.json`;
    },
  },
  {
    // «Главные правила», пункт 5: без эмодзи
    test: (f) => /^(library|mockups)\/.*\.(html|css|js|dart|json)$/.test(f),
    run: (t) => EMOJI.test(t) && 'эмодзи: только значки из library/_icons/',
  },
  {
    // «Макеты», пункт 5: никаких градиентов и украшений
    test: (f) => /^mockups\/[^/]+\/index\.html$/.test(f) || /^library\/(?!_)[^/]+\/web\/.*\.css$/.test(f),
    // решение владельца 2026-12-18: градиент разрешён, но только из токенов (var(--x)), без #кодов и rgb()
    run: (t) => {
      const g = t.match(/(?:linear|radial|conic)-gradient\((?:[^()]|\([^()]*\))*\)/g) || [];
      return g.some((x) => /#[0-9a-fA-F]{3,8}\b|rgba?\(|hsla?\(/.test(x)) && 'градиент с #кодом цвета: только токены, var(--hmHdA) и т. п.';
    },
  },
  {
    // «Код программы Студии», пункт 5: ничего не ждёт внешних серверов
    test: (f) => /\.html$/.test(f),
    run: (t) => (t.match(/<link[^>]*fonts\.googleapis[^>]*>/g) || []).some((l) => !/media="print"/.test(l)) && 'шрифт Google без media="print" onload: страница ждёт внешний сервер',
  },
  {
    // «Макеты», пункт 1: info.json макета и его версии
    test: (f) => /^mockups\/[^/]+\/info\.json$/.test(f),
    run: (t, f) => {
      let j; try { j = JSON.parse(t); } catch (e) { return 'info.json не читается: ' + e.message; }
      const miss = ['title', 'about', 'status', 'devices', 'versions'].filter((k) => !(k in j));
      if (miss.length) return 'в info.json нет полей: ' + miss.join(', ');
      const dir = path.dirname(path.join(root, f));
      const lost = (j.versions || []).filter((v) => !fs.existsSync(path.join(dir, v.file)));
      if (lost.length) return 'версии без файла: ' + lost.map((v) => v.file).join(', ');
      return false;
    },
  },
  {
    // «Как сохранить новый компонент», пункт 1: классы компонента не совпадают с классами других компонентов,
    // иначе на одной странице один ломает другой (было: .st в screen-tasks и screen-settings, .opt в screen-tasks и choice-cards)
    test: (f) => /^library\/(?!_)[^/]+\/web\/.*\.css$/.test(f),
    run: (t, f) => {
      const own = f.split('/')[1], mine = rootClasses(t), hit = [];
      for (const id of fs.readdirSync(path.join(root, 'library'))) {
        const d = path.join(root, 'library', id, 'web');
        if (id === own || id.startsWith('_') || !fs.existsSync(d)) continue;
        for (const c of fs.readdirSync(d).filter((x) => x.endsWith('.css'))) {
          const other = rootClasses(fs.readFileSync(path.join(d, c), 'utf8'));
          for (const k of mine) if (other.has(k)) hit.push(`.${k} (${id})`);
        }
      }
      return hit.length > 0 && `класс уже есть в другом компоненте: ${hit.slice(0, 3).join(', ')}. Дай свой префикс или пиши внутри своего корня (.scr .opt)`;
    },
  },
];
function rulesCheck() {
  const files = changedFiles();
  if (!files) return { skipped: true, errors: [] };
  const errors = [];
  for (const f of files) for (const c of checks) if (c.test(f)) {
    const msg = c.run(fs.readFileSync(path.join(root, f), 'utf8'), f);
    if (msg) errors.push(`${f}: ${msg}`);
  }
  return { skipped: false, errors, count: files.length };
}

module.exports = { rulesCheck };
if (require.main === module) {
  const r = rulesCheck();
  if (r.skipped) { console.log('Правила: нет origin/main, проверка пропущена'); process.exit(0); }
  if (r.errors.length) { console.error('Нарушены правила AGENTS.md:\n- ' + r.errors.join('\n- ')); process.exit(1); }
  console.log(`Правила: OK (${r.count} изменённых файлов)`);
}
