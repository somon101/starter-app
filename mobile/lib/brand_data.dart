// Иконки и логотипы Студии: данные из library/_icons и library/_logos.
// На ПК читаются из папки репозитория (или копии в программе), на телефоне — из assets/catalog.json.
// Генерация library/_tokens/icons.*, logos.* — та же, что tools/icons/gen.js: меняешь здесь — поменяй и там.
import 'dart:convert';
import 'dart:io';
import 'package:flutter/painting.dart';
import 'package:path/path.dart' as pth;

class BIcon {
  BIcon({required this.name, required this.ru, required this.group, required this.svg, this.color = 'ink', String? soft, this.uses = const []}) : soft = soft ?? iconSoft(svg, color);
  final String name, ru, group;

  /// Внутренность SVG поля 24×24, как в SIcons (линейная).
  final String svg;

  /// Цвет цветной иконки (токен) и сама цветная, как в SIconsColor (вид «Мягкие»).
  final String color, soft;
  List<String> uses;
  String get camel => brandCamel(name);
  Map toJson() => {'name': name, 'ru': ru, 'group': group, 'color': color, 'svg': svg, 'soft': soft, 'uses': uses};
  static BIcon from(Map j) => BIcon(
      name: '${j['name']}',
      ru: '${j['ru'] ?? j['name']}',
      group: '${j['group'] ?? 'Другое'}',
      svg: '${j['svg'] ?? ''}',
      color: '${j['color'] ?? 'ink'}',
      soft: j['soft'] == null ? null : '${j['soft']}',
      uses: [for (final u in (j['uses'] as List? ?? const [])) '$u']);
}

class BLogo {
  BLogo({required this.id, required this.title, this.about = '', this.order = 100, this.colors = const [], this.full = '', this.mark = '', this.app = ''});
  final String id, title, about;
  final num order;
  final List<String> colors;
  final String full, mark, app;
  String get camel => brandCamel(id);

  /// Вид логотипа: full, mark, app. Нет своего — знак, потом полный.
  String of(String k) {
    final s = k == 'full' ? full : k == 'mark' ? mark : app;
    return s.isNotEmpty ? s : (mark.isNotEmpty ? mark : full.isNotEmpty ? full : app);
  }

  bool has(String k) => (k == 'full' ? full : k == 'mark' ? mark : app).isNotEmpty;
  static BLogo from(Map j) => BLogo(
        id: '${j['id']}',
        title: '${j['title'] ?? j['id']}',
        about: '${j['about'] ?? ''}',
        order: (j['order'] as num?) ?? 100,
        colors: [for (final c in (j['colors'] as List? ?? const [])) '$c'],
        full: '${j['full'] ?? ''}',
        mark: '${j['mark'] ?? ''}',
        app: '${j['app'] ?? ''}',
      );
}

/// Всё для разделов «Иконки» и «Логотипы»: списки и цвета токенов для превью.
class Brand {
  Brand(this.icons, this.logos, this.color);
  final List<BIcon> icons;
  final List<BLogo> logos;

  /// tokens.json → color: имя → {dark, light}
  final Map<String, dynamic> color;
  static final empty = Brand([], [], {});

  List<String> get groups => icons.map((i) => i.group).toSet().toList();
  BIcon? icon(String n) => icons.where((i) => i.name == n).firstOrNull;
  BLogo? logo(String id) => logos.where((l) => l.id == id).firstOrNull;

  /// Цвет токена для темы превью.
  Color? tok(String name, bool light) {
    final c = color[name];
    if (c is! Map) return null;
    return brandHex(c[light ? 'light' : 'dark']);
  }

  String hex(String name, bool light) => '${(color[name] as Map?)?[light ? 'light' : 'dark'] ?? ''}';
}

Color? brandHex(Object? v) {
  var h = '$v'.replaceAll('#', '');
  if (h.length == 3) h = h.split('').map((c) => '$c$c').join();
  if (h.length == 6) return Color(int.parse('FF$h', radix: 16));
  if (h.length == 8) return Color(int.parse(h.substring(6) + h.substring(0, 6), radix: 16));
  return null;
}

String brandCamel(String s) => s.replaceAllMapped(RegExp(r'-+([a-z0-9])'), (m) => m.group(1)!.toUpperCase());

String svgInner(String? svg) {
  final m = RegExp(r'<svg\b[^>]*>([\s\S]*)</svg>', caseSensitive: false).firstMatch(svg ?? '');
  return m == null ? '' : m.group(1)!.trim().replaceAll(RegExp(r'>\s+<'), '><');
}

// Два вида из одного файла, как iconLine / iconSoft в tools/icons/gen.js. Пометки у частей (class):
// b — форма, a — второй план, o — только в линейной, c — только в цветной; второе слово — свой цвет части.
const _roles = ['b', 'a', 'o', 'c'];
final _el = RegExp(r'<(path|circle|rect|ellipse|line|polyline|polygon)\b([^>]*?)/>');
List<String> _cls(String a) => (RegExp(r'\sclass="([^"]*)"').firstMatch(a)?.group(1) ?? '').split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();

String iconLine(String svg) => svg.replaceAllMapped(_el, (m) => _cls(m.group(2)!).contains('c') ? '' : m.group(0)!);

String iconSoft(String svg, String color) => svg.replaceAllMapped(_el, (m) {
      final tag = m.group(1)!, a = m.group(2)!, k = _cls(a);
      final role = k.where(_roles.contains).firstOrNull;
      final c = 'var(--${k.where((x) => !_roles.contains(x)).firstOrNull ?? (color.isEmpty ? 'ink' : color)})';
      if (role == 'o') return '';
      final rest = a.replaceFirst(RegExp(r'\sclass="[^"]*"'), '');
      final dot = rest.contains('fill="currentColor"');
      final r = rest.replaceFirst(' fill="currentColor"', '');
      final st = role == 'b' || role == 'c'
          ? ' style="fill:$c;stroke:$c" fill-opacity=".2"'
          : role == 'a'
              ? ' style="fill:$c;stroke:$c" fill-opacity=".1" stroke-opacity=".5"'
              : dot
                  ? ' style="fill:$c"'
                  : ' style="stroke:$c"';
      return '<$tag$r$st/>';
    });

String svgFlat(String? svg) => (svg ?? '')
    .trim()
    .replaceAll(RegExp(r'<\?xml[\s\S]*?\?>'), '')
    .replaceAll(RegExp(r'<!--[\s\S]*?-->'), '')
    .replaceAll(RegExp(r'\s*\n\s*'), ' ')
    .replaceAll(RegExp(r'>\s+<'), '><')
    .trim();

/// Файл иконки в library/_icons: как у всех, поле 24, линия 1.8.
String iconFile(String inner) =>
    '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">\n  ${inner.replaceAll('><', '>\n  <')}\n</svg>\n';

/// Читает иконки и логотипы из папки (репозиторий или копия в программе).
Brand readBrand(String root, Map<String, dynamic> color) {
  String? rd(String rel) {
    try {
      final f = File(pth.join(root, rel));
      return f.existsSync() ? f.readAsStringSync() : null;
    } catch (_) {
      return null;
    }
  }

  final icons = <BIcon>[];
  try {
    for (final i in jsonDecode(rd('library/_icons/icons.json') ?? '[]') as List) {
      if (i is! Map || !RegExp(r'^[a-z][a-z0-9-]*$').hasMatch('${i['name']}')) continue;
      final raw = svgInner(rd('library/_icons/${i['name']}.svg'));
      final col = RegExp(r'^[a-zA-Z]+$').hasMatch('${i['color'] ?? ''}') ? '${i['color']}' : 'ink';
      if (raw.isNotEmpty) icons.add(BIcon(name: '${i['name']}', ru: '${i['ru'] ?? i['name']}', group: '${i['group'] ?? 'Другое'}', svg: iconLine(raw), color: col, soft: iconSoft(raw, col)));
    }
  } catch (_) {}
  final logos = <BLogo>[];
  final dir = Directory(pth.join(root, 'library', '_logos'));
  if (dir.existsSync()) {
    for (final d in dir.listSync().whereType<Directory>()) {
      final id = pth.basename(d.path);
      if (!RegExp(r'^[a-z][a-z0-9-]*$').hasMatch(id)) continue;
      final raw = rd('library/_logos/$id/info.json');
      if (raw == null) continue;
      Map info = {};
      try {
        info = jsonDecode(raw) as Map;
      } catch (_) {}
      String f(String k) => svgFlat(rd('library/_logos/$id/$k.svg'));
      final l = BLogo(
          id: id,
          title: '${info['title'] ?? id}',
          about: '${info['about'] ?? ''}',
          order: (info['order'] as num?) ?? 100,
          colors: [for (final c in (info['colors'] as List? ?? const [])) '$c'],
          full: f('full'),
          mark: f('mark'),
          app: f('app'));
      if (l.full.isNotEmpty || l.mark.isNotEmpty || l.app.isNotEmpty) logos.add(l);
    }
  }
  logos.sort((a, b) => a.order != b.order ? a.order.compareTo(b.order) : a.id.compareTo(b.id));
  return Brand(icons, logos, color);
}

/// «Где стоит»: компонент берёт иконку из набора (SIcons.имя, sIcon('имя'), data-icon="имя")
/// или рисует ту же линию у себя (L('…') в JS, и эта переменная используется).
void brandUses(Brand b, List<(String title, String code)> comps) {
  for (final i in b.icons) {
    final esc = RegExp.escape(i.svg.replaceAll(RegExp(r'\sclass="[^"]*"'), ''));
    final def = RegExp('([A-Za-z_]+) *[:=] *L\\(\'$esc\'\\)');
    final out = <String>[];
    for (final (title, code) in comps) {
      var hit = code.contains('SIcons.${i.camel}') || code.contains('SIconsColor.${i.camel}') || code.contains("sIcon('${i.name}'") || code.contains('data-icon="${i.name}"');
      if (!hit) {
        for (final m in def.allMatches(code)) {
          if (RegExp('\\b${m.group(1)}\\b').allMatches(code).length >= 2) {
            hit = true;
            break;
          }
        }
      }
      if (hit && !out.contains(title)) out.add(title);
    }
    i.uses = out;
  }
}

// ---------- файлы library/_tokens: icons.dart, icons.js, logos.dart, logos.js ----------
String _dq(String s) => "'${s.replaceAll('\\', '\\\\').replaceAll("'", "\\'").replaceAll(r'$', r'\$')}'";

/// Как JSON.stringify: < и > не экранируются. jsonEncode в Dart их тоже не трогает.
String _jsq(String s) => jsonEncode(s);

/// Шаблоны лежат в tools/icons/*.tpl папки репозитория.
Map<String, String> brandFiles(Brand b, Map<String, String> tpl) {
  final ic = b.icons, lg = b.logos;
  final dIcons = '${ic.map((i) => '  static const ${i.camel} = ${_dq(i.svg)};').join('\n')}'
      '\n\n  static const all = <String, String>{\n${ic.map((i) => "    '${i.name}': ${i.camel},").join('\n')}\n  };';
  final dSoft = '${ic.map((i) => '  static const ${i.camel} = ${_dq(i.soft)};').join('\n')}'
      '\n\n  static const all = <String, String>{\n${ic.map((i) => "    '${i.name}': ${i.camel},").join('\n')}\n  };';
  final dLogos = '${lg.map((l) => '  static const ${l.camel} = SLogoData(${_dq(l.title)}, full: ${_dq(l.full)}, mark: ${_dq(l.mark)}, app: ${_dq(l.app)});').join('\n')}'
      '\n\n  static const all = <String, SLogoData>{\n${lg.map((l) => "    '${l.id}': ${l.camel},").join('\n')}\n  };';
  final pal = b.color.keys.map((k) => "      '$k' => p.$k,").join('\n');
  final jIcons = '{\n${ic.map((i) => '    ${_jsq(i.name)}: ${_jsq(i.svg)}').join(',\n')}\n  }';
  final jSoft = '{\n${ic.map((i) => '    ${_jsq(i.name)}: ${_jsq(i.soft)}').join(',\n')}\n  }';
  final jLogos = '{\n${lg.map((l) => '    ${_jsq(l.id)}: {"name":${_jsq(l.title)},"full":${_jsq(l.full)},"mark":${_jsq(l.mark)},"app":${_jsq(l.app)}}').join(',\n')}\n  }';
  String t(String n) => tpl[n] ?? '';
  return {
    'icons.dart': t('icons.dart.tpl').replaceFirst('/*PAL*/', pal).replaceFirst('/*DATA*/', dIcons).replaceFirst('/*SOFT*/', dSoft),
    'logos.dart': t('logos.dart.tpl').replaceFirst('/*DATA*/', dLogos),
    'icons.js': t('icons.js.tpl').replaceFirst('/*DATA*/', jIcons).replaceFirst('/*SOFT*/', jSoft),
    'logos.js': t('logos.js.tpl').replaceFirst('/*DATA*/', jLogos),
  };
}

// ---------- новая иконка: проверка и приведение к общему виду ----------
class IconCheck {
  IconCheck(this.inner, this.notes);

  /// null — это не SVG.
  final String? inner;

  /// (y — хорошо, w — Студия поправила, x — ошибка, текст)
  final List<(String, String)> notes;
}

/// Разбирает вставленную SVG: поле, толщина, свои цвета. Возвращает внутренность без своих цветов и толщин.
IconCheck checkIcon(String code) {
  final m = RegExp(r'<svg\b([^>]*)>([\s\S]*?)</svg>', caseSensitive: false).firstMatch(code);
  if (m == null) return IconCheck(null, [('x', 'Не похоже на SVG: нужен код с <svg>…</svg>')]);
  final head = m.group(1)!;
  var body = m.group(2)!;
  String? attr(String s, String k) => RegExp('(?:^|\\s)$k\\s*=\\s*"([^"]*)"').firstMatch(s)?.group(1);
  final notes = <(String, String)>[];
  final vb = (attr(head, 'viewBox') ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
  if (vb.isNotEmpty && vb != '0 0 24 24') {
    notes.add(('w', 'Поле $vb: Студия приведёт к 24×24'));
    final p = vb.split(' ').map(double.tryParse).toList();
    if (p.length == 4 && !p.contains(null) && p[2]! > 0 && p[3]! > 0) {
      final k = 24 / (p[2]! > p[3]! ? p[2]! : p[3]!);
      String n(double v) => v == v.roundToDouble() ? '${v.toInt()}' : '$v';
      body = '<g transform="scale(${n(k)}) translate(${n(-p[0]!)} ${n(-p[1]!)})">$body</g>';
    }
  } else {
    notes.add(('y', 'Поле 24×24'));
  }
  final sw = attr(head, 'stroke-width') ?? RegExp(r'stroke-width="([^"]*)"').firstMatch(body)?.group(1);
  notes.add(sw != null && sw != '1.8' ? ('w', 'Толщина $sw → 1.8, концы круглые') : ('y', 'Толщина 1.8, концы круглые'));
  final own = <String>{
    for (final x in RegExp(r'''(?:fill|stroke)\s*[=:]\s*"?(#[0-9a-fA-F]{3,8}|black|white|rgb[^";)]*\)?)''').allMatches(code)) x.group(1)!,
  };
  notes.add(own.isNotEmpty ? ('w', 'Свой цвет ${own.join(', ')} убран: цвет берётся из темы') : ('y', 'Без своих цветов: цвет из темы'));
  // убираем свои цвета, толщины и классы: всё берётся из общего вида
  body = body
      .replaceAll(RegExp(r'''\s(?:fill|stroke|stroke-width|stroke-linecap|stroke-linejoin|style|class|xmlns(?::\w+)?)\s*=\s*("[^"]*"|'[^']*')'''), '')
      .replaceAll(RegExp(r'<title>[\s\S]*?</title>'), '')
      .trim()
      .replaceAll(RegExp(r'>\s+<'), '><')
      .replaceAll(RegExp(r'\s*/>'), '/>');
  if (!RegExp(r'<(path|circle|rect|ellipse|line|polyline|polygon)\b').hasMatch(body)) return IconCheck(null, [('x', 'В SVG нет ни одной линии')]);
  return IconCheck(body, notes);
}
