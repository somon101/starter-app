#!/usr/bin/env node
// Готовит Flutter-приложение Студии для телефона (mobile/) из репозитория:
//   mobile/lib/gen/      — токены, все Dart-компоненты из library/ и их варианты (живые превью)
//   mobile/assets/       — catalog.json (компоненты, макеты, правила, проекты) и HTML-макеты
//   mobile/pubspec.yaml  — с перечнем папок ассетов
// Запуск: node tools/build-mobile.js, потом в mobile/: flutter build apk
const fs = require('fs');
const path = require('path');
const { loadCatalog, writeTokens } = require('../studio/lib/catalog');
const { writeBrand, iconUses } = require('./icons/gen');

const root = path.resolve(__dirname, '..');
const app = path.join(root, 'mobile');
const gen = path.join(app, 'lib', 'gen');
const assets = path.join(app, 'assets');
const cat = loadCatalog(root);
writeTokens(root, cat);
const brand = writeBrand(root);

const safe = (id) => id.replace(/[^a-z0-9]+/gi, '_').toLowerCase();
// свои import убираются (их заменяет uses), кроме иконок и логотипов Студии: icons.dart и logos.dart лежат рядом с токенами
const localImport = /^import\s+'(?!package:|dart:|icons\.dart'|logos\.dart')[^']*';\s*$/;

fs.rmSync(gen, { recursive: true, force: true });
fs.mkdirSync(gen, { recursive: true });
const lib = (f, s) => fs.writeFileSync(path.join(gen, f), '// Сгенерировано: node tools/build-mobile.js. Руками не менять.\n' + s);
lib('tokens.dart', cat.tokens.dart);
lib('colors.dart', cat.tokens.colorsDart);
lib('sizes.dart', cat.tokens.sizesDart);
for (const f of ['icons.dart', 'logos.dart']) lib(f, fs.readFileSync(path.join(root, 'library/_tokens', f), 'utf8'));
lib('live.dart', `import 'package:flutter/widgets.dart';

/// Для живых примеров: хранит одно значение.
class Live<T> extends StatefulWidget {
  const Live(this.initial, this.builder, {super.key});
  final T initial;
  final Widget Function(T value, void Function(T) set) builder;
  @override
  State<Live<T>> createState() => _LiveState<T>();
}

class _LiveState<T> extends State<Live<T>> {
  late T v = widget.initial;
  @override
  Widget build(BuildContext context) => widget.builder(v, (x) => setState(() => v = x));
}
`);

const byId = Object.fromEntries(cat.components.map((c) => [c.id, c]));
const deps = (id, acc = new Set()) => { for (const u of (byId[id] || {}).uses || []) if (byId[u] && !acc.has(u)) { acc.add(u); deps(u, acc); } return acc; };
const imports = [], registry = [];
cat.components.forEach((c, i) => {
  if (!c.flutter || !c.flutter.code) return;
  const own = c.flutter.code.split('\n').filter((l) => !(localImport.test(l.trim()) && l.trim().startsWith('import')));
  const header = ["import 'package:flutter/material.dart';", "import 'tokens.dart';", ...(c.uses || []).filter((u) => byId[u]).map((u) => `import 'c_${safe(u)}.dart';`)];
  lib(`c_${safe(c.id)}.dart`, header.join('\n') + '\n' + own.filter((l) => !/^import\s+'package:flutter\/material\.dart';/.test(l.trim())).join('\n'));
  lib(`v_${safe(c.id)}.dart`, [
    '// ignore_for_file: unused_import, prefer_const_constructors',
    "import 'package:flutter/material.dart';",
    "import 'tokens.dart';",
    "import 'live.dart';",
    "import 'icons.dart';",
    ...[c.id, ...deps(c.id)].map((id) => `import 'c_${safe(id)}.dart';`),
    '',
    'final List<Widget Function(BuildContext context)> variants = [',
    ...c.variants.map((v) => `  (context) =>\n      ${v.dart.trim()}\n      ,`),
    '];',
    '',
  ].join('\n'));
  imports.push(`import 'v_${safe(c.id)}.dart' as v${i};`);
  registry.push(`  '${c.id}': v${i}.variants,`);
});
lib('registry.dart', `import 'package:flutter/widgets.dart';
${imports.join('\n')}

/// Живые превью: id компонента → варианты.
final Map<String, List<Widget Function(BuildContext context)>> variants = {
${registry.join('\n')}
};
`);

// ---------- ассеты: каталог и макеты ----------
fs.rmSync(assets, { recursive: true, force: true });
fs.mkdirSync(assets, { recursive: true });
const rd = (f) => { try { return fs.readFileSync(path.join(root, f), 'utf8'); } catch { return ''; } };
const dirs = new Set(['assets/']);
const mockups = (cat.mockups || []).map((m) => {
  const src = path.join(root, 'mockups', m.id);
  const dst = path.join(assets, 'mockups', m.id);
  if (fs.existsSync(src)) {
    fs.cpSync(src, dst, { recursive: true, filter: (p) => !/\.(png|jpe?g)$/i.test(p) || fs.statSync(p).size < 400000 });
    const walk = (d) => { dirs.add(path.relative(app, d).split(path.sep).join('/') + '/'); for (const f of fs.readdirSync(d)) { const p = path.join(d, f); if (fs.statSync(p).isDirectory()) walk(p); } };
    walk(dst);
  }
  return { id: m.id, title: m.title, about: m.about || '', status: m.status || 'run', devices: m.devices || [], date: m.date || '', note: m.note || '', chat: m.chat || '', versions: (m.versions || [{ name: 'Первая версия', file: 'index.html' }]).map((v) => ({ name: v.name, file: v.file })) };
});
// библиотека как есть: программа для ПК без папки репозитория показывает её (HTML-превью, код, токены)
for (const d of ['library', 'tokens']) {
  const dst = path.join(assets, d);
  fs.cpSync(path.join(root, d), dst, { recursive: true });
  const walk = (x) => { dirs.add(path.relative(app, x).split(path.sep).join('/') + '/'); for (const f of fs.readdirSync(x)) { const q = path.join(x, f); if (fs.statSync(q).isDirectory()) walk(q); } };
  walk(dst);
}
const components = cat.components.map((c) => ({
  id: c.id, title: c.title, section: c.section, order: c.order, about: c.about || '', rules: c.rules || [],
  wide: !!c.wide, phone: !!c.phone, height: c.height || 0,
  files: [c.flutter && c.flutter.file, c.web && c.web.css && c.web.css.file, c.web && c.web.js && c.web.js.file].filter(Boolean),
  dart: (c.flutter && c.flutter.code) || '',
  css: (c.web && c.web.css && c.web.css.code) || '',
  variants: c.variants.map((v) => ({ name: v.name, html: v.html || '', dart: (v.dart || '').trim() })),
}));
const t = cat.tokens.json || {};
fs.writeFileSync(path.join(assets, 'catalog.json'), JSON.stringify({
  built: new Date().toISOString(),
  components,
  mockups,
  rules: cat.rulesDoc ? cat.rulesDoc.sections : [],
  projects: cat.projects || [],
  tokens: { color: t.color || {}, radius: t.radius || {}, space: t.space || {}, font: t.font || {} },
  icons: iconUses(brand.icons, cat.components.map((c) => [c.title, [c.web && c.web.css && c.web.css.code, c.web && c.web.js && c.web.js.code, c.flutter && c.flutter.code, ...c.variants.map((v) => (v.html || '') + '\n' + (v.dart || ''))].filter(Boolean).join('\n')])),
  logos: brand.logos,
}));

fs.mkdirSync(path.join(app, 'fonts'), { recursive: true });
for (const f of fs.readdirSync(path.join(__dirname, 'flutter-preview', 'fonts'))) fs.copyFileSync(path.join(__dirname, 'flutter-preview', 'fonts', f), path.join(app, 'fonts', f));

// pubspec: Flutter не берёт вложенные папки ассетов сам — перечисляем все
const tpl = fs.readFileSync(path.join(app, 'pubspec.template.yaml'), 'utf8');
fs.writeFileSync(path.join(app, 'pubspec.yaml'), '# Сгенерировано из pubspec.template.yaml: node tools/build-mobile.js\n' +
  tpl.replace('#ASSETS#', [...dirs].sort().map((d) => `    - ${d}`).join('\n')));
console.log(`mobile/: ${registry.length} компонентов, ${mockups.length} макетов`);
