// Читает репозиторий Студии и собирает каталог: токены, компоненты, правила, проекты.
// Используется и приложением (Electron), и скриптом tools/build.js.
const fs = require('fs');
const { parseRules } = require('./rules');
const path = require('path');
const crypto = require('crypto');
const { dartProgram } = require('./dart-program');

const read = (f) => (fs.existsSync(f) ? fs.readFileSync(f, 'utf8') : null);
const hex = (h) => h.replace('#', '');

// ---------- токены → CSS и Dart ----------
// Цвета и размеры собираются в отдельные файлы: colors.* и sizes.*; tokens.* — оба вместе.
const HEAD_CSS = '/* Сгенерировано из tokens/tokens.json. Руками не менять: node tools/build.js */\n';
const HEAD_DART = '// Сгенерировано из tokens/tokens.json. Руками не менять: node tools/build.js\n';

function colorsCss(t) {
  const vars = (mode) => Object.entries(t.color).map(([k, v]) => `  --${k}: ${v[mode]};`).join('\n');
  return `:root, [data-theme="dark"] {
${vars('dark')}
}
[data-theme="light"] {
${vars('light')}
}
`;
}

function sizesCss(t) {
  return `:root {
${[
    ...Object.entries(t.radius).map(([k, v]) => `  --radius-${k}: ${v}px;`),
    ...Object.entries(t.space).map(([k, v]) => `  --space-${k}: ${v}px;`),
    `  --font-family: ${t.font.family}, system-ui, sans-serif;`,
    ...Object.entries(t.font).filter(([k]) => k !== 'family').map(([k, v]) => `  --font-${k}: ${v}px;`),
    `  --motion-fast: ${t.motion.fast}ms;`,
    `  --motion-normal: ${t.motion.normal}ms;`,
    `  --motion-curve: cubic-bezier(${t.motion.curve.join(', ')});`,
  ].join('\n')}
}
`;
}

function tokensCss(t) { return HEAD_CSS + colorsCss(t) + sizesCss(t); }

function dartColor(h) {
  const x = hex(h);
  const argb = x.length === 8 ? x.slice(6) + x.slice(0, 6) : 'FF' + x;
  return `Color(0x${argb.toUpperCase()})`;
}

function colorsDart(t) {
  const names = Object.keys(t.color);
  const inst = (mode) => names.map((k) => `    ${k}: ${dartColor(t.color[k][mode])},`).join('\n');
  return `${HEAD_DART}import 'package:flutter/material.dart';

class Pal extends ThemeExtension<Pal> {
  const Pal({${names.map((k) => `required this.${k}`).join(', ')}});
${names.map((k) => `  final Color ${k}; // ${t.color[k].use}`).join('\n')}

  static const dark = Pal(
${inst('dark')}
  );
  static const light = Pal(
${inst('light')}
  );

  @override
  Pal copyWith() => this;

  @override
  Pal lerp(ThemeExtension<Pal>? other, double t) => t < .5 || other is! Pal ? this : other;
}

extension PalX on BuildContext {
  Pal get pal => Theme.of(this).extension<Pal>() ?? Pal.dark;
}

/// Тема приложения: Theme(data: studioTheme(Brightness.dark))
ThemeData studioTheme(Brightness b) {
  final p = b == Brightness.dark ? Pal.dark : Pal.light;
  return ThemeData(
    brightness: b,
    scaffoldBackgroundColor: p.bg,
    fontFamily: '${t.font.family}',
    colorScheme: ColorScheme.fromSeed(seedColor: p.accent, brightness: b),
    extensions: [p],
  );
}
`;
}

function sizesDart(t) {
  const c = t.motion.curve;
  return `${HEAD_DART}import 'package:flutter/animation.dart';

class Radii {
${Object.entries(t.radius).map(([k, v]) => `  static const double ${k} = ${v};`).join('\n')}
}

class Space {
${Object.entries(t.space).map(([k, v]) => `  static const double ${k} = ${v};`).join('\n')}
}

class FontSize {
${Object.entries(t.font).filter(([k]) => k !== 'family').map(([k, v]) => `  static const double ${k} = ${v};`).join('\n')}
}

class Motion {
  static const fast = Duration(milliseconds: ${t.motion.fast});
  static const normal = Duration(milliseconds: ${t.motion.normal});
  static const curve = Cubic(${c.join(', ')});
}
`;
}

// tokens.dart подключает оба файла: компоненты импортируют только его.
function tokensDart() {
  return `${HEAD_DART}export 'colors.dart';
export 'sizes.dart';
`;
}

function tokenFiles(t) {
  return {
    css: tokensCss(t), dart: tokensDart(t),
    colorsCss: HEAD_CSS + colorsCss(t), sizesCss: HEAD_CSS + sizesCss(t),
    colorsDart: colorsDart(t), sizesDart: sizesDart(t),
  };
}

// ---------- чтение репозитория ----------
function loadCatalog(root) {
  const tokensJson = JSON.parse(read(path.join(root, 'tokens/tokens.json')));
  const cat = {
    root,
    tokens: { json: tokensJson, ...tokenFiles(tokensJson) },
    components: [],
    rules: read(path.join(root, 'AGENTS.md')) || '',
    projects: [],
  };
  const lib = path.join(root, 'library');
  for (const id of fs.existsSync(lib) ? fs.readdirSync(lib).sort() : []) {
    const dir = path.join(lib, id);
    const infoFile = path.join(dir, 'info.json');
    if (id.startsWith('_') || !fs.existsSync(infoFile)) continue;
    try {
      const info = JSON.parse(read(infoFile));
      const rel = (f) => (f ? { file: `library/${id}/${f}`, code: read(path.join(dir, f)) || '' } : null);
      cat.components.push({
        id, title: info.title || id, section: info.section || 'Компоненты', order: info.order ?? 100,
        about: info.about || '', rules: info.rules || [], uses: info.uses || [], wide: !!info.wide, phone: !!info.phone, height: info.height || 0,
        variants: info.variants || [],
        web: { css: rel(info.web && info.web.css), js: rel(info.web && info.web.js) },
        flutter: rel(info.flutter),
      });
    } catch (e) {
      cat.components.push({ id, title: id, section: 'Ошибки', about: 'info.json не читается: ' + e.message, rules: [], variants: [], web: {}, flutter: null });
    }
  }
  const pr = path.join(root, 'projects');
  for (const id of fs.existsSync(pr) ? fs.readdirSync(pr).sort() : []) {
    if (id.startsWith('_')) continue;
    const dir = path.join(pr, id);
    if (!fs.statSync(dir).isDirectory()) continue;
    let meta = {};
    try { meta = JSON.parse(read(path.join(dir, 'project.json')) || '{}'); } catch {}
    cat.projects.push({ id, name: meta.name || id, platform: meta.platform || '', uses: meta.uses || [], rules: read(path.join(dir, 'RULES.md')) || '' });
  }
  cat.rulesDoc = parseRules(cat.rules);
  cat.mockups = [];
  const mk = path.join(root, 'mockups');
  for (const id of fs.existsSync(mk) ? fs.readdirSync(mk) : []) {
    const dir = path.join(mk, id);
    if (id.startsWith('_') || !fs.statSync(dir).isDirectory() || !fs.existsSync(path.join(dir, 'index.html'))) continue;
    let m = {};
    try { m = JSON.parse(read(path.join(dir, 'info.json')) || '{}'); } catch {}
    const mtime = fs.statSync(path.join(dir, 'index.html')).mtimeMs;
    cat.mockups.push({
      id, title: m.title || id, about: m.about || '', status: ['ok', 'run', 'bad'].includes(m.status) ? m.status : 'run',
      devices: Array.isArray(m.devices) && m.devices.length ? m.devices : ['pc'], date: m.date || new Date(mtime).toISOString().slice(0, 10),
      chat: /^https:\/\//.test(m.chat || '') ? m.chat : '', note: m.note || '', versions: (m.versions || []).map((v, i) => (typeof v === 'string' ? { name: v, file: i === 0 ? 'index.html' : '' } : { name: String(v.name || ''), file: /^[\w./-]+\.html$/.test(v.file || '') && !String(v.file).includes('..') ? v.file : '' })),
    });
  }
  cat.mockups.sort((a, b) => b.date.localeCompare(a.date) || a.title.localeCompare(b.title));
  for (const c of cat.components) c.dartHash = dartHash(cat, c);
  let pv = null;
  try { pv = JSON.parse(read(path.join(root, 'previews/flutter/manifest.json')) || 'null'); } catch {}
  cat.flutterPreview = pv ? { built: pv.built, components: pv.components || {} } : null;
  return cat;
}

// Отпечаток Dart-части компонента: меняется, если поменялись токены, его Dart-код, код его uses или примеры.
// По нему Студия понимает, что Flutter-превью устарело и его надо пересобрать.
function dartHash(cat, comp) {
  // \r\n -> \n: на Windows git может выдать файлы с CRLF, отпечаток должен совпасть со сборкой в GitHub
  const lf = (t) => String(t || '').replace(/\r\n?/g, '\n');
  const h = crypto.createHash('sha1');
  h.update(lf(cat.tokens.colorsDart + cat.tokens.sizesDart));
  const seen = new Set();
  const add = (id) => {
    if (seen.has(id)) return;
    seen.add(id);
    const c = cat.components.find((x) => x.id === id);
    if (!c) return;
    (c.uses || []).forEach(add);
    h.update(id + '\n' + lf(c.flutter ? c.flutter.code : ''));
  };
  add(comp.id);
  for (const v of comp.variants) h.update('\n#' + lf(v.dart));
  return h.digest('hex').slice(0, 16);
}

// Пишет сгенерированные токены в library/_tokens (их копируют в приложения)
function writeTokens(root, cat) {
  const out = path.join(root, 'library/_tokens');
  fs.mkdirSync(out, { recursive: true });
  fs.writeFileSync(path.join(out, 'tokens.css'), cat.tokens.css);
  fs.writeFileSync(path.join(out, 'tokens.dart'), cat.tokens.dart);
  fs.writeFileSync(path.join(out, 'colors.css'), cat.tokens.colorsCss);
  fs.writeFileSync(path.join(out, 'sizes.css'), cat.tokens.sizesCss);
  fs.writeFileSync(path.join(out, 'colors.dart'), cat.tokens.colorsDart);
  fs.writeFileSync(path.join(out, 'sizes.dart'), cat.tokens.sizesDart);
}

module.exports = { loadCatalog, writeTokens, dartProgram, tokensCss, tokensDart, tokenFiles, dartHash };
