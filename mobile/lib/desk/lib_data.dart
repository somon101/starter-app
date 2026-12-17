// Студия для ПК: компоненты и токены прямо из папки репозитория (library/, tokens/), как studio/lib/catalog.js.
// Без папки репозитория — копия внутри программы (assets/library, assets/tokens).
import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as pth;
import '../brand_data.dart';

class DFile {
  const DFile(this.file, this.code);
  final String file, code;
}

class DVariant {
  DVariant(Map j)
      : name = '${j['name'] ?? ''}',
        html = '${j['html'] ?? ''}',
        dart = '${j['dart'] ?? ''}';
  DVariant.of(this.name, this.html, this.dart);
  String name, html, dart;
}

class DComp {
  DComp({
    required this.id,
    required this.title,
    required this.section,
    this.order = 100,
    this.about = '',
    this.rules = const [],
    this.uses = const [],
    this.wide = false,
    this.phone = false,
    this.height = 0,
    this.variants = const [],
    this.css,
    this.js,
    this.flutter,
  });
  final String id, title, section, about;
  final num order;
  final List<String> rules, uses;
  final bool wide, phone;
  final double height;
  final List<DVariant> variants;
  final DFile? css, js, flutter;

  /// Высота живой области, как stageH в старой версии.
  double get stageH => phone ? 692 : wide ? 720 : (height > 0 ? height : 252);

  /// Отпечаток Dart-части: свой код и примеры. По нему видно, что Dart-превью в программе старое.
  String get dartSig => '${flutter?.code.replaceAll('\r', '') ?? ''}\n${variants.map((v) => v.dart.replaceAll('\r', '').trim()).join('\n#')}';
}

class DTokens {
  DTokens(this.json, {this.css = '', this.colorsCss = '', this.sizesCss = '', this.colorsDart = '', this.sizesDart = '', this.iconsJs = ''});
  final Map<String, dynamic> json;
  final String css, colorsCss, sizesCss, colorsDart, sizesDart;

  /// library/_tokens/icons.js: иконки набора в HTML-превью (<i class="sicon" data-icon="…">, sIcon()).
  final String iconsJs;
  Map<String, dynamic> get color => Map<String, dynamic>.from(json['color'] as Map? ?? {});
  Map<String, dynamic> get free => Map<String, dynamic>.from(json['free'] as Map? ?? {});
  Map<String, dynamic> sect(String k) => Map<String, dynamic>.from(json[k] as Map? ?? {});
}

const sectionOrder = ['Основа', 'Компоненты', 'Анимации', 'Стилизация', 'Шаблоны', 'Ошибки'];

class DLib {
  DLib(this.tokens, this.comps, [Brand? brand]) : brand = brand ?? Brand.empty;
  final DTokens tokens;
  final List<DComp> comps;

  /// Иконки и логотипы: library/_icons, library/_logos.
  final Brand brand;

  static final empty = DLib(DTokens({}), []);

  DComp? byId(String id) => comps.where((c) => c.id == id).firstOrNull;

  List<String> get sections {
    final s = comps.map((c) => c.section).toSet().toList();
    int o(String x) => (sectionOrder.indexOf(x) + 99) % 99;
    s.sort((a, b) => o(a) != o(b) ? o(a).compareTo(o(b)) : a.compareTo(b));
    return s;
  }

  List<DComp> inSection(String s) => comps.where((c) => c.section == s).toList()
    ..sort((a, b) => a.order != b.order ? a.order.compareTo(b.order) : a.title.compareTo(b.title));

  /// Читает library/ и tokens/ из папки. null — в папке нет tokens/tokens.json.
  static DLib? read(String root) {
    String? rd(String rel) {
      final f = File(pth.join(root, rel));
      try {
        return f.existsSync() ? f.readAsStringSync() : null;
      } catch (_) {
        return null;
      }
    }

    final tj = rd('tokens/tokens.json');
    if (tj == null) return null;
    Map<String, dynamic> t;
    try {
      t = Map<String, dynamic>.from(jsonDecode(tj) as Map);
    } catch (_) {
      return null;
    }
    final tokens = DTokens(t,
        css: rd('library/_tokens/tokens.css') ?? '',
        colorsCss: rd('library/_tokens/colors.css') ?? '',
        sizesCss: rd('library/_tokens/sizes.css') ?? '',
        colorsDart: rd('library/_tokens/colors.dart') ?? '',
        sizesDart: rd('library/_tokens/sizes.dart') ?? '',
        iconsJs: rd('library/_tokens/icons.js') ?? '');
    final comps = <DComp>[];
    final lib = Directory(pth.join(root, 'library'));
    final ids = lib.existsSync() ? (lib.listSync().whereType<Directory>().map((d) => pth.basename(d.path)).toList()..sort()) : <String>[];
    for (final id in ids) {
      if (id.startsWith('_')) continue;
      final raw = rd('library/$id/info.json');
      if (raw == null) continue;
      try {
        final info = jsonDecode(raw) as Map;
        DFile? rel(Object? f) => f is String && f.isNotEmpty ? DFile('library/$id/$f', rd('library/$id/$f') ?? '') : null;
        final web = info['web'] is Map ? info['web'] as Map : const {};
        comps.add(DComp(
          id: id,
          title: '${info['title'] ?? id}',
          section: '${info['section'] ?? 'Компоненты'}',
          order: (info['order'] as num?) ?? 100,
          about: '${info['about'] ?? ''}',
          rules: [for (final r in (info['rules'] as List? ?? const [])) '$r'],
          uses: [for (final r in (info['uses'] as List? ?? const [])) '$r'],
          wide: info['wide'] == true,
          phone: info['phone'] == true,
          height: ((info['height'] ?? 0) as num).toDouble(),
          variants: [for (final v in (info['variants'] as List? ?? const [])) if (v is Map) DVariant(v)],
          css: rel(web['css']),
          js: rel(web['js']),
          flutter: rel(info['flutter']),
        ));
      } catch (e) {
        comps.add(DComp(id: id, title: id, section: 'Ошибки', about: 'info.json не читается: $e'));
      }
    }
    final brand = readBrand(root, tokens.color);
    brandUses(brand, [
      for (final c in comps) (c.title, [c.css?.code, c.js?.code, c.flutter?.code, ...c.variants.map((v) => '${v.html}\n${v.dart}')].whereType<String>().join('\n')),
    ]);
    return DLib(tokens, comps, brand);
  }

  /// CSS и JS компонента вместе с теми, что он использует (uses).
  (String, String) webParts(DComp c, [Set<String>? seen]) {
    seen ??= {};
    if (!seen.add(c.id)) return ('', '');
    var css = '', js = '';
    for (final u in c.uses) {
      final d = byId(u);
      if (d != null) {
        final (a, b) = webParts(d, seen);
        css += a;
        js += b;
      }
    }
    if (c.css != null) css += '\n${c.css!.code}';
    if (c.js != null) js += '\n;${c.js!.code}';
    return (css, js);
  }

  /// Иконки набора подключаются, только если превью их берёт.
  String _icons(String code) => tokens.iconsJs.isEmpty || !(code.contains('sicon') || code.contains('sIcon('))
      ? ''
      : '<script>${tokens.iconsJs.replaceAll(RegExp(r'</script', caseSensitive: false), r'<\/script')}</script>';

  /// HTML-превью карточки, как previewDoc в старой версии. Шрифт грузится в фоне.
  String previewDoc(DComp c, String html, String theme, {String? css, String? js}) {
    final parts = css == null ? webParts(c) : (css, js ?? '');
    return '<!DOCTYPE html><html data-theme="$theme"><head><meta charset="utf-8">'
        '<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" media="print" onload="this.media=\'all\'">'
        '<style>${tokens.css}\n*{box-sizing:border-box}html,body{margin:0;min-height:100%}\n'
        'body{min-height:100vh;display:flex;flex-wrap:wrap;gap:12px;align-items:center;justify-content:center;padding:20px;background:var(--bg);color:var(--ink);font-family:var(--font-family)}\n'
        '${c.phone ? 'body{display:block;padding:0;scrollbar-width:none}body::-webkit-scrollbar{display:none}' : ''}\n'
        '${parts.$1}</style></head><body>$html${_icons(html + parts.$2)}<script>${parts.$2.replaceAll(RegExp(r'</script', caseSensitive: false), r'<\/script')}</script></body></html>';
  }
}

/// Файлы компонента для подписи «Файлы: …».
List<String> compFiles(DComp c) => [c.css?.file, c.js?.file, c.flutter?.file].whereType<String>().toList();

String vword(int n) {
  final m10 = n % 10, m100 = n % 100;
  final w = m10 == 1 && m100 != 11 ? 'вариант' : (m10 >= 2 && m10 <= 4 && (m100 < 10 || m100 >= 20)) ? 'варианта' : 'вариантов';
  return '$n $w';
}

// ---------- токены → CSS и Dart, как studio/lib/catalog.js (tokenFiles) ----------
const _headCss = '/* Сгенерировано из tokens/tokens.json. Руками не менять: node tools/build.js */\n';
const _headDart = '// Сгенерировано из tokens/tokens.json. Руками не менять: node tools/build.js\n';

String _n(Object? v) => v is double && v == v.roundToDouble() && !'$v'.contains('e') ? '${v.toInt()}' : '$v';

String _colorsCss(Map t) {
  final c = Map<String, dynamic>.from(t['color'] as Map);
  String vars(String m) => c.entries.map((e) => '  --${e.key}: ${e.value[m]};').join('\n');
  return ':root, [data-theme="dark"] {\n${vars('dark')}\n}\n[data-theme="light"] {\n${vars('light')}\n}\n';
}

String _sizesCss(Map t) {
  final r = Map<String, dynamic>.from(t['radius'] as Map), s = Map<String, dynamic>.from(t['space'] as Map), f = Map<String, dynamic>.from(t['font'] as Map), m = Map<String, dynamic>.from(t['motion'] as Map);
  return ':root {\n${[
    ...r.entries.map((e) => '  --radius-${e.key}: ${_n(e.value)}px;'),
    ...s.entries.map((e) => '  --space-${e.key}: ${_n(e.value)}px;'),
    '  --font-family: ${f['family']}, system-ui, sans-serif;',
    ...f.entries.where((e) => e.key != 'family').map((e) => '  --font-${e.key}: ${_n(e.value)}px;'),
    '  --motion-fast: ${_n(m['fast'])}ms;',
    '  --motion-normal: ${_n(m['normal'])}ms;',
    '  --motion-curve: cubic-bezier(${(m['curve'] as List).map(_n).join(', ')});',
  ].join('\n')}\n}\n';
}

String _dartColor(String h) {
  final x = h.replaceAll('#', '');
  final argb = x.length == 8 ? x.substring(6) + x.substring(0, 6) : 'FF$x';
  return 'Color(0x${argb.toUpperCase()})';
}

String _colorsDart(Map t) {
  final c = Map<String, dynamic>.from(t['color'] as Map);
  final names = c.keys.toList();
  String inst(String m) => names.map((k) => '    $k: ${_dartColor('${c[k][m]}')},').join('\n');
  return '''${_headDart}import 'package:flutter/material.dart';

class Pal extends ThemeExtension<Pal> {
  const Pal({${names.map((k) => 'required this.$k').join(', ')}});
${names.map((k) => '  final Color $k; // ${c[k]['use']}').join('\n')}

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
    fontFamily: '${(t['font'] as Map)['family']}',
    colorScheme: ColorScheme.fromSeed(seedColor: p.accent, brightness: b),
    extensions: [p],
  );
}
''';
}

String _sizesDart(Map t) {
  final r = Map<String, dynamic>.from(t['radius'] as Map), s = Map<String, dynamic>.from(t['space'] as Map), f = Map<String, dynamic>.from(t['font'] as Map), m = Map<String, dynamic>.from(t['motion'] as Map);
  return '''${_headDart}import 'package:flutter/animation.dart';

class Radii {
${r.entries.map((e) => '  static const double ${e.key} = ${_n(e.value)};').join('\n')}
}

class Space {
${s.entries.map((e) => '  static const double ${e.key} = ${_n(e.value)};').join('\n')}
}

class FontSize {
${f.entries.where((e) => e.key != 'family').map((e) => '  static const double ${e.key} = ${_n(e.value)};').join('\n')}
}

class Motion {
  static const fast = Duration(milliseconds: ${_n(m['fast'])});
  static const normal = Duration(milliseconds: ${_n(m['normal'])});
  static const curve = Cubic(${(m['curve'] as List).map(_n).join(', ')});
}
''';
}

/// Файлы library/_tokens из tokens.json: имя → текст.
Map<String, String> tokenFiles(Map t) {
  final cc = _colorsCss(t), sc = _sizesCss(t);
  return {
    'tokens.css': _headCss + cc + sc,
    'tokens.dart': "${_headDart}export 'colors.dart';\nexport 'sizes.dart';\n",
    'colors.css': _headCss + cc,
    'sizes.css': _headCss + sc,
    'colors.dart': _colorsDart(t),
    'sizes.dart': _sizesDart(t),
  };
}
