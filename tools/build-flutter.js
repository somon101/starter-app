#!/usr/bin/env node
// Собирает готовые Flutter-превью всех компонентов: previews/flutter/ (один раз на изменение).
// Нужен Flutter SDK в PATH. Запуск: node tools/build-flutter.js
// В GitHub Actions запускается сам (.github/workflows/flutter-preview.yml).
const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');
const { loadCatalog, writeTokens } = require('../studio/lib/catalog');

const root = path.resolve(__dirname, '..');
const work = path.join(root, '.build', 'flutter_preview');
const out = path.join(root, 'previews', 'flutter');
const tpl = path.join(__dirname, 'flutter-preview');
const cat = loadCatalog(root);
writeTokens(root, cat);

const safe = (id) => id.replace(/[^a-z0-9]+/gi, '_').toLowerCase();
// свои import убираются (их заменяет uses), кроме иконок и логотипов Студии: icons.dart и logos.dart лежат рядом с токенами
const localImport = /^import\s+'(?!package:|dart:|icons\.dart'|logos\.dart')[^']*';\s*$/;

fs.rmSync(path.join(work, 'lib'), { recursive: true, force: true });
fs.mkdirSync(path.join(work, 'lib'), { recursive: true });
fs.mkdirSync(path.join(work, 'web'), { recursive: true });
fs.mkdirSync(path.join(work, 'fonts'), { recursive: true });
for (const f of fs.readdirSync(path.join(tpl, 'fonts'))) if (f.endsWith('.ttf')) fs.copyFileSync(path.join(tpl, 'fonts', f), path.join(work, 'fonts', f));

const weights = [400, 500, 600, 700, 800];
// пакеты, которые просят компоненты: "pub" в info.json (например, audioplayers для «Звуков»)
const pubDeps = {};
for (const c of cat.components) {
  try { Object.assign(pubDeps, JSON.parse(fs.readFileSync(path.join(root, 'library', c.id, 'info.json'), 'utf8')).pub || {}); } catch (e) {}
}
fs.writeFileSync(path.join(work, 'pubspec.yaml'), `name: studio_preview
description: Flutter-превью компонентов Студии (сгенерировано)
publish_to: none
version: 1.0.0
environment:
  sdk: ^3.5.0
dependencies:
  flutter:
    sdk: flutter
${Object.entries(pubDeps).map(([k, v]) => `  ${k}: ${v}\n`).join('')}flutter:
  uses-material-design: true
  fonts:
    - family: Inter
      fonts:
${weights.map((w) => `        - asset: fonts/Inter-${w}.ttf\n          weight: ${w}`).join('\n')}
`);
fs.writeFileSync(path.join(work, 'web', 'index.html'), '<!DOCTYPE html><html><head><meta charset="utf-8"><base href="$FLUTTER_BASE_HREF"><title>Studio preview</title></head><body><script src="flutter_bootstrap.js" async></script></body></html>\n');
fs.copyFileSync(path.join(tpl, 'web_bootstrap.js'), path.join(work, 'web', 'flutter_bootstrap.js'));

const lib = (f, s) => fs.writeFileSync(path.join(work, 'lib', f), s);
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
  const own = c.flutter.code.split('\n').filter((l) => !localImport.test(l.trim()) || !l.trim().startsWith('import'));
  const header = ["import 'package:flutter/material.dart';", "import 'tokens.dart';", ...(c.uses || []).filter((u) => byId[u]).map((u) => `import 'c_${safe(u)}.dart';`)];
  lib(`c_${safe(c.id)}.dart`, header.join('\n') + '\n' + own.filter((l) => !/^import\s+'package:flutter\/material\.dart';/.test(l.trim())).join('\n'));
  const all = [c.id, ...deps(c.id)];
  lib(`v_${safe(c.id)}.dart`, [
    "// ignore_for_file: unused_import, prefer_const_constructors",
    "import 'package:flutter/material.dart';",
    "import 'tokens.dart';",
    "import 'live.dart';",
    "import 'icons.dart';",
    ...all.map((id) => `import 'c_${safe(id)}.dart';`),
    '',
    'final List<Widget Function(BuildContext context)> variants = [',
    ...c.variants.map((v) => `  (context) =>\n      ${v.dart.trim()}\n      ,`),
    '];',
    '',
  ].join('\n'));
  imports.push(`import 'v_${safe(c.id)}.dart' as v${i};`);
  registry.push(`  '${c.id}': v${i}.variants,`);
});
lib('main.dart', fs.readFileSync(path.join(tpl, 'main_template.dart'), 'utf8').replace('/*IMPORTS*/', imports.join('\n')).replace('/*REGISTRY*/', registry.join('\n')));

const flutter = process.platform === 'win32' ? 'flutter.bat' : 'flutter';
const run = (args) => execFileSync(flutter, args, { cwd: work, stdio: 'inherit', shell: process.platform === 'win32' });
console.log(`Сборка Flutter-превью: ${registry.length} компонентов…`);
run(['pub', 'get']);
run(['build', 'web', '--release', '--no-web-resources-cdn', '--base-href', '/', '--no-wasm-dry-run']);

fs.rmSync(out, { recursive: true, force: true });
fs.cpSync(path.join(work, 'build', 'web'), out, { recursive: true });
// Студия работает в Chromium (Electron): нужен только вариант canvaskit/chromium
for (const f of fs.readdirSync(path.join(out, 'canvaskit'))) if (f !== 'chromium') fs.rmSync(path.join(out, 'canvaskit', f), { recursive: true, force: true });
const prune = (d) => { for (const f of fs.readdirSync(d)) { const p = path.join(d, f); if (fs.statSync(p).isDirectory()) prune(p); else if (/\.(symbols|map)$/.test(f)) fs.rmSync(p); } };
prune(out);
for (const f of ['index.html', 'manifest.json', 'favicon.png', 'icons', 'version.json', 'flutter_service_worker.js', '.last_build_id']) fs.rmSync(path.join(out, f), { recursive: true, force: true });
let ver = '';
try { ver = execFileSync(flutter, ['--version'], { encoding: 'utf8', shell: process.platform === 'win32' }).split('\n')[0]; } catch {}
fs.writeFileSync(path.join(out, 'manifest.json'), JSON.stringify({
  built: new Date().toISOString(),
  flutter: ver,
  components: Object.fromEntries(cat.components.map((c) => [c.id, c.dartHash])),
}, null, 2) + '\n');
console.log('Готово: previews/flutter/');
