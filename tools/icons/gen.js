// Иконки и логотипы Студии: library/_icons и library/_logos → library/_tokens/icons.dart, icons.js, logos.dart, logos.js.
// Тот же код на Dart: mobile/lib/desk/brand_data.dart (brandFiles). Меняешь здесь — поменяй и там.
const fs = require('fs');
const path = require('path');

const rd = (f) => { try { return fs.readFileSync(f, 'utf8'); } catch { return null; } };
const camel = (s) => s.replace(/-+([a-z0-9])/g, (_, c) => c.toUpperCase());
const inner = (svg) => { const m = /<svg\b[^>]*>([\s\S]*)<\/svg>/i.exec(svg || ''); return m ? m[1].trim().replace(/>\s+</g, '><') : ''; };
const flat = (svg) => (svg || '').trim().replace(/<\?xml[\s\S]*?\?>/g, '').replace(/<!--[\s\S]*?-->/g, '').replace(/\s*\n\s*/g, ' ').replace(/>\s+</g, '><').trim();
const dq = (s) => "'" + s.replace(/\\/g, '\\\\').replace(/'/g, "\\'").replace(/\$/g, '\\$') + "'";

// Два вида из одного файла. Пометки у частей (class): b — форма, a — второй план, o — только в линейной, c — только в цветной;
// второе слово — свой цвет части (токен), иначе цвет иконки из icons.json. Цветная — вид «Мягкие» (решение владельца):
// форма залита цветом на 20 %, второй план на 10 %, все линии того же цвета.
const ROLES = ['b', 'a', 'o', 'c'];
const EL = /<(path|circle|rect|ellipse|line|polyline|polygon)\b([^>]*?)\/>/g;
const cls = (a) => ((/\sclass="([^"]*)"/.exec(a) || [])[1] || '').split(/\s+/).filter(Boolean);
function iconLine(svg) {
  return svg.replace(EL, (m, tag, a) => (cls(a).includes('c') ? '' : m));
}
function iconSoft(svg, color) {
  return svg.replace(EL, (m, tag, a) => {
    const k = cls(a), role = k.find((x) => ROLES.includes(x)), c = 'var(--' + (k.find((x) => !ROLES.includes(x)) || color || 'ink') + ')';
    if (role === 'o') return '';
    const rest = a.replace(/\sclass="[^"]*"/, '');
    const dot = /fill="currentColor"/.test(rest);
    const r = rest.replace(/\sfill="currentColor"/, '');
    const st = role === 'b' || role === 'c' ? ` style="fill:${c};stroke:${c}" fill-opacity=".2"`
      : role === 'a' ? ` style="fill:${c};stroke:${c}" fill-opacity=".1" stroke-opacity=".5"`
      : dot ? ` style="fill:${c}"` : ` style="stroke:${c}"`;
    return `<${tag}${r}${st}/>`;
  });
}

function readIcons(root) {
  const dir = path.join(root, 'library', '_icons');
  let list = [];
  try { list = JSON.parse(rd(path.join(dir, 'icons.json')) || '[]'); } catch { list = []; }
  return list.filter((i) => i && /^[a-z][a-z0-9-]*$/.test(i.name)).map((i) => {
    const raw = inner(rd(path.join(dir, i.name + '.svg')));
    const color = /^[a-zA-Z]+$/.test(i.color || '') ? i.color : 'ink';
    return { name: i.name, ru: i.ru || i.name, group: i.group || 'Другое', color, svg: iconLine(raw), soft: iconSoft(raw, color) };
  }).filter((i) => i.svg);
}

function readLogos(root) {
  const dir = path.join(root, 'library', '_logos');
  const ids = fs.existsSync(dir) ? fs.readdirSync(dir).filter((d) => /^[a-z][a-z0-9-]*$/.test(d) && fs.existsSync(path.join(dir, d, 'info.json'))) : [];
  return ids.map((id) => {
    let info = {};
    try { info = JSON.parse(rd(path.join(dir, id, 'info.json'))); } catch {}
    const f = (k) => flat(rd(path.join(dir, id, k + '.svg')));
    return { id, title: info.title || id, about: info.about || '', order: info.order || 100, colors: info.colors || [], full: f('full'), mark: f('mark'), app: f('app') };
  }).filter((l) => l.full || l.mark || l.app).sort((a, b) => a.order - b.order || a.id.localeCompare(b.id));
}

function brandFiles(root, tokens) {
  const tpl = (n) => fs.readFileSync(path.join(__dirname, n), 'utf8');
  const icons = readIcons(root), logos = readLogos(root);
  const dIcons = icons.map((i) => `  static const ${camel(i.name)} = ${dq(i.svg)};`).join('\n') +
    `\n\n  static const all = <String, String>{\n${icons.map((i) => `    '${i.name}': ${camel(i.name)},`).join('\n')}\n  };`;
  const dSoft = icons.map((i) => `  static const ${camel(i.name)} = ${dq(i.soft)};`).join('\n') +
    `\n\n  static const all = <String, String>{\n${icons.map((i) => `    '${i.name}': ${camel(i.name)},`).join('\n')}\n  };`;
  const dLogos = logos.map((l) => `  static const ${camel(l.id)} = SLogoData(${dq(l.title)}, full: ${dq(l.full)}, mark: ${dq(l.mark)}, app: ${dq(l.app)});`).join('\n') +
    `\n\n  static const all = <String, SLogoData>{\n${logos.map((l) => `    '${l.id}': ${camel(l.id)},`).join('\n')}\n  };`;
  const pal = Object.keys((tokens && tokens.color) || {}).map((k) => `      '${k}' => p.${k},`).join('\n');
  const jIcons = '{\n' + icons.map((i) => `    ${JSON.stringify(i.name)}: ${JSON.stringify(i.svg)}`).join(',\n') + '\n  }';
  const jSoft = '{\n' + icons.map((i) => `    ${JSON.stringify(i.name)}: ${JSON.stringify(i.soft)}`).join(',\n') + '\n  }';
  const jLogos = '{\n' + logos.map((l) => `    ${JSON.stringify(l.id)}: ${JSON.stringify({ name: l.title, full: l.full, mark: l.mark, app: l.app })}`).join(',\n') + '\n  }';
  return {
    'icons.dart': tpl('icons.dart.tpl').replace('/*PAL*/', pal).replace('/*DATA*/', dIcons).replace('/*SOFT*/', dSoft),
    'logos.dart': tpl('logos.dart.tpl').replace('/*DATA*/', dLogos),
    'icons.js': tpl('icons.js.tpl').replace('/*DATA*/', jIcons).replace('/*SOFT*/', jSoft),
    'logos.js': tpl('logos.js.tpl').replace('/*DATA*/', jLogos),
  };
}

function writeBrand(root) {
  const tokens = JSON.parse(fs.readFileSync(path.join(root, 'tokens', 'tokens.json'), 'utf8'));
  const out = path.join(root, 'library', '_tokens');
  fs.mkdirSync(out, { recursive: true });
  const files = brandFiles(root, tokens);
  for (const [n, s] of Object.entries(files)) fs.writeFileSync(path.join(out, n), s);
  return { icons: readIcons(root), logos: readLogos(root) };
}

// «Где стоит»: как brandUses в mobile/lib/brand_data.dart
function iconUses(icons, comps) {
  const esc = (x) => x.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  for (const i of icons) {
    const def = new RegExp("([A-Za-z_]+) *[:=] *L\\('" + esc(i.svg.replace(/\sclass="[^"]*"/g, '')) + "'\\)", 'g');
    const out = [];
    for (const [title, code] of comps) {
      let hit = code.includes('SIcons.' + camel(i.name)) || code.includes('SIconsColor.' + camel(i.name)) || code.includes("sIcon('" + i.name + "'") || code.includes('data-icon="' + i.name + '"');
      if (!hit) for (const m of code.matchAll(def)) { if ((code.match(new RegExp('\\b' + m[1] + '\\b', 'g')) || []).length >= 2) { hit = true; break; } }
      if (hit && !out.includes(title)) out.push(title);
    }
    i.uses = out;
  }
  return icons;
}

module.exports = { iconLine, iconSoft, readIcons, readLogos, brandFiles, writeBrand, iconUses };
