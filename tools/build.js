#!/usr/bin/env node
// Сборка Студии из репозитория:
//  1) library/_tokens/tokens.css и tokens.dart из tokens/tokens.json (копируются в приложения);
//  2) studio/ui/catalog.js — каталог для веб-режима (открыть studio/ui/index.html без приложения).
// Запуск: node tools/build.js   (проверка без записи: node tools/build.js --check)
const fs = require('fs');
const path = require('path');
const { loadCatalog, writeTokens } = require('../studio/lib/catalog');
const { readIcons, readLogos, brandFiles, writeBrand } = require('./icons/gen');

const root = path.resolve(__dirname, '..');
const cat = loadCatalog(root);
const errors = [];
for (const c of cat.components) {
  if (c.section === 'Ошибки') errors.push(`${c.id}: ${c.about}`);
  if (!c.variants.length) errors.push(`${c.id}: нет ни одного варианта`);
  if (!c.flutter || !c.flutter.code) errors.push(`${c.id}: нет Dart-файла`);
  if (!c.web.css || !c.web.css.code) errors.push(`${c.id}: нет CSS-файла`);
  for (const v of c.variants) if (!v.html || !v.dart) errors.push(`${c.id} / ${v.name}: нужен и html, и dart`);
  for (const u of c.uses) if (!cat.components.some((x) => x.id === u)) errors.push(`${c.id}: uses «${u}» не найден`);
}
// иконки и логотипы: у каждой записи icons.json есть свой .svg, у логотипа — хотя бы один вид
let iconList = [];
try { iconList = JSON.parse(fs.readFileSync(path.join(root, 'library/_icons/icons.json'), 'utf8')); } catch (e) { errors.push('library/_icons/icons.json не читается: ' + e.message); }
const seenIc = new Set();
for (const i of iconList) {
  if (!/^[a-z][a-z0-9-]*$/.test(i.name || '')) errors.push(`иконка «${i.name}»: имя латиницей через дефис`);
  else if (!fs.existsSync(path.join(root, 'library/_icons', i.name + '.svg'))) errors.push(`иконка ${i.name}: нет файла ${i.name}.svg`);
  if (seenIc.has(i.name)) errors.push(`иконка ${i.name}: имя повторяется`);
  seenIc.add(i.name);
}
const logoDir = path.join(root, 'library/_logos');
for (const id of fs.existsSync(logoDir) ? fs.readdirSync(logoDir) : []) {
  if (!['full', 'mark', 'app'].some((k) => fs.existsSync(path.join(logoDir, id, k + '.svg')))) errors.push(`логотип ${id}: нет ни одного вида (full.svg, mark.svg, app.svg)`);
}
// сгенерированные файлы совпадают с источником
if (process.argv.includes('--check')) {
  const tok = JSON.parse(fs.readFileSync(path.join(root, 'tokens/tokens.json'), 'utf8'));
  for (const [n, code] of Object.entries(brandFiles(root, tok))) {
    let cur = null;
    try { cur = fs.readFileSync(path.join(root, 'library/_tokens', n), 'utf8'); } catch {}
    if (cur !== code) errors.push(`library/_tokens/${n} устарел: запусти node tools/build.js`);
  }
  // правила AGENTS.md на файлах ветки (tools/rules-check.js)
  errors.push(...require('./rules-check').rulesCheck().errors);
}
if (errors.length) { console.error('Ошибки:\n- ' + errors.join('\n- ')); process.exit(1); }
if (process.argv.includes('--check')) { console.log(`OK: ${cat.components.length} компонентов, ${readIcons(root).length} иконок, ${readLogos(root).length} логотипов`); process.exit(0); }

writeTokens(root, cat);
const brand = writeBrand(root);
const { root: _r, ...pub } = cat;
fs.writeFileSync(path.join(root, 'studio/ui/catalog.js'),
  '// Сгенерировано: node tools/build.js\nwindow.STUDIO_CATALOG = ' + JSON.stringify(pub) + ';\n');
console.log(`Готово: ${cat.components.length} компонентов, ${brand.icons.length} иконок, ${brand.logos.length} логотипов, токены в library/_tokens/`);
