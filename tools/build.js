#!/usr/bin/env node
// Сборка Студии из репозитория:
//  1) library/_tokens/tokens.css и tokens.dart из tokens/tokens.json (копируются в приложения);
//  2) studio/ui/catalog.js — каталог для веб-режима (открыть studio/ui/index.html без приложения).
// Запуск: node tools/build.js   (проверка без записи: node tools/build.js --check)
const fs = require('fs');
const path = require('path');
const { loadCatalog, writeTokens } = require('../studio/lib/catalog');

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
if (errors.length) { console.error('Ошибки:\n- ' + errors.join('\n- ')); process.exit(1); }
if (process.argv.includes('--check')) { console.log(`OK: ${cat.components.length} компонентов`); process.exit(0); }

writeTokens(root, cat);
const { root: _r, ...pub } = cat;
fs.writeFileSync(path.join(root, 'studio/ui/catalog.js'),
  '// Сгенерировано: node tools/build.js\nwindow.STUDIO_CATALOG = ' + JSON.stringify(pub) + ';\n');
console.log(`Готово: ${cat.components.length} компонентов, токены в library/_tokens/`);
