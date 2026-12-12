// Студия для ПК: живая карточка компонента, как .card в старой версии (studio/ui/app.js, cardHtml).
// Шапка: имя, полоска вариантов или список «Главная 1 из 6», иконка кода. Внизу живой элемент:
// HTML (WebView2) или Dart (виджет, собранный в программу). Код открывается в той же карточке, размер не меняется.
import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_windows/webview_windows.dart';
import '../gen/tokens.dart';
import '../gen/registry.dart' as reg;
import '../ui.dart';
import 'kit.dart';
import 'lib_data.dart';
import 'repo.dart';

/// Общие для раздела настройки: HTML или Dart, тема превью, выбранные варианты.
class LibView extends ChangeNotifier {
  LibView._();
  static final i = LibView._();
  String plat = 'html', pv = 'dark';
  final vsel = <String, int>{};
  void setPlat(String v) {
    plat = v;
    _save();
    notifyListeners();
  }

  void setPv(String v) {
    pv = v;
    _save();
    notifyListeners();
  }

  void select(String id, int k) {
    vsel[id] = k;
    notifyListeners();
  }

  void load() {
    final s = Desk.i.settings();
    plat = s['libPlat'] == 'dart' ? 'dart' : 'html';
    pv = s['libPv'] == 'light' ? 'light' : 'dark';
  }

  void _save() {
    final s = Desk.i.settings();
    s['libPlat'] = plat;
    s['libPv'] = pv;
    try {
      Desk.i.saveSettings(s);
    } catch (_) {}
  }
}

/// Есть ли Dart-превью в программе: ok — то же, что в папке; stale — в папке новее; none — нет.
String dartState(DComp c) {
  final d = Desk.i;
  final b = d.bundledLib.byId(c.id);
  if (b == null || reg.variants[c.id] == null) return 'none';
  final sameTok = d.lib.tokens.colorsDart.replaceAll('\r', '') == d.bundledLib.tokens.colorsDart.replaceAll('\r', '') &&
      d.lib.tokens.sizesDart.replaceAll('\r', '') == d.bundledLib.tokens.sizesDart.replaceAll('\r', '');
  return b.dartSig == c.dartSig && sameTok ? 'ok' : 'stale';
}

// ---------- подсветка кода, как studio/ui/highlight.js ----------
const _kc = {
  'tag': Color(0xFF7AB7FF), 'attr': Color(0xFFC9A7FF), 'str': Color(0xFF8BD99E), 'kw': Color(0xFFFF8FB1), 'type': Color(0xFFFFD27A), //
  'num': Color(0xFFFFB077), 'com': Color(0xFF6B7079), 'prop': Color(0xFF7FD8E6), 'var': Color(0xFFC9A7FF), 'p': Color(0xFF8D929C), 'sel': Color(0xFFFFD27A),
};
// строки в кавычках: простые и с экранированием
const _qs = r'"[^"]*"' "|" r"'[^']*'";
const _qe = r"'(?:\\.|[^'\\])*'" "|" r'"(?:\\.|[^"\\])*"';
final _rules = <String, List<(String, String)>>{
  'html': [('com', r'<!--[\s\S]*?-->'), ('tag', r'<\/?[a-zA-Z][\w-]*|\/?>'), ('attr', r'[\w:-]+(?==)'), ('str', _qs)],
  'css': [
    ('com', r'\/\*[\s\S]*?\*\/'), ('kw', r'@[\w-]+'), ('var', r'var\(--[\w-]+\)|--[\w-]+'), ('prop', r'[\w-]+(?=\s*:)'),
    ('sel', r'[.#][\w-]+(?=[^{};]*\{)'), ('num', r'#[0-9a-fA-F]{3,8}\b|-?\d*\.?\d+(?:px|ms|s|%|em|rem|deg)?'), ('str', _qs), ('p', r'[{}();,]'),
  ],
  'js': [
    ('com', r'\/\/.*|\/\*[\s\S]*?\*\/'), ('str', '`(?:\\\\.|[^`\\\\])*`|$_qe'),
    ('kw', r'\b(?:const|let|var|function|return|if|else|for|of|in|new|class|extends|import|export|from|async|await|true|false|null|undefined|this|typeof|try|catch|throw|switch|case|break)\b'),
    ('type', r'\b[A-Z]\w*'), ('num', r'\b\d+(?:\.\d+)?\b'), ('p', r'=>|[{}()[\],;]'),
  ],
  'dart': [
    ('com', r'\/\/.*|\/\*[\s\S]*?\*\/'), ('str', _qe),
    ('kw', r'\b(?:import|class|extends|with|implements|final|const|return|if|else|for|in|switch|case|default|void|late|required|this|super|static|enum|async|await|true|false|null|new|override|typedef|get|set)\b'),
    ('type', r'\b[A-Z]\w*'), ('attr', r'\b[a-z_]\w*(?=\s*:(?!:))'), ('num', r'\b\d+(?:\.\d+)?\b'), ('p', r'=>|[{}()[\],;]'),
  ],
};
final _reCache = <String, RegExp>{};

TextSpan highlight(String src, String? lang, TextStyle base) {
  final rules = _rules[lang];
  if (rules == null) return TextSpan(text: src, style: base);
  final re = _reCache[lang!] ??= RegExp(rules.map((r) => '(${r.$2})').join('|'));
  final out = <TextSpan>[];
  var last = 0;
  for (final m in re.allMatches(src)) {
    if (m.end == m.start) continue;
    if (m.start < last) continue;
    if (m.start > last) out.add(TextSpan(text: src.substring(last, m.start)));
    var g = 0;
    for (var i = 1; i <= m.groupCount; i++) {
      if (m.group(i) != null) {
        g = i - 1;
        break;
      }
    }
    final k = rules[g].$1;
    out.add(TextSpan(text: m.group(0), style: TextStyle(color: _kc[k], fontStyle: k == 'com' ? FontStyle.italic : null)));
    last = m.end;
  }
  if (last < src.length) out.add(TextSpan(text: src.substring(last)));
  return TextSpan(style: base, children: out);
}

/// Код с подсветкой и прокруткой в обе стороны: .pane pre
class CodePane extends StatelessWidget {
  const CodePane(this.code, this.lang, {super.key, this.pad = const EdgeInsets.fromLTRB(14, 12, 14, 12), this.size = 12.5});
  final String code;
  final String? lang;
  final EdgeInsets pad;
  final double size;
  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    return Scrollbar(
      child: SingleChildScrollView(
        padding: pad,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SelectableText.rich(highlight(code, lang, monoFont.copyWith(fontSize: size, height: 1.55, color: p.ink))),
        ),
      ),
    );
  }
}

// ---------- живой элемент ----------
/// HTML-превью в WebView2 (Windows). Документ меняется — страница перерисовывается в том же окне.
class HtmlStage extends StatefulWidget {
  const HtmlStage(this.doc, {super.key});
  final String doc;
  @override
  State<HtmlStage> createState() => _HtmlStageState();
}

class _HtmlStageState extends State<HtmlStage> {
  WebviewController? _c;
  bool _ready = false;
  String _err = '';
  bool get _supported => !kIsWeb && Platform.isWindows;

  @override
  void initState() {
    super.initState();
    if (_supported) _init();
  }

  Future<void> _init() async {
    try {
      final c = WebviewController();
      await c.initialize();
      if (!mounted) {
        unawaited(c.dispose());
        return;
      }
      await c.setBackgroundColor(Colors.transparent);
      await c.setPopupWindowPolicy(WebviewPopupWindowPolicy.deny);
      await c.loadStringContent(widget.doc);
      _c = c;
      if (mounted) setState(() => _ready = true);
    } catch (e) {
      if (mounted) setState(() => _err = 'Нужен Microsoft Edge WebView2: $e');
    }
  }

  @override
  void didUpdateWidget(HtmlStage old) {
    super.didUpdateWidget(old);
    if (old.doc != widget.doc && _c != null) _c!.loadStringContent(widget.doc);
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    if (!_supported) return _msg(p, null, 'HTML-превью видно в программе для Windows', 'Переключите вверху на Dart, чтобы увидеть Flutter-вид.');
    if (_err.isNotEmpty) return _msg(p, null, 'HTML-превью недоступно', _err);
    if (!_ready || _c == null) return const SizedBox.expand();
    return Webview(_c!);
  }
}

Widget _msg(Pal p, IconData? icon, String title, String text) => Container(
      color: p.bg,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 20, color: p.mut), const SizedBox(height: 8)],
        Text(title, textAlign: TextAlign.center, style: TextStyle(color: p.ink, fontSize: 14, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text(text, textAlign: TextAlign.center, style: TextStyle(color: p.mut, fontSize: 13, height: 1.4)),
      ]),
    );

/// Dart-превью: виджет варианта из программы, в своей теме.
class DartStage extends StatelessWidget {
  const DartStage(this.c, this.k, this.theme, {super.key});
  final DComp c;
  final int k;
  final String theme;
  @override
  Widget build(BuildContext context) {
    final t = studioTheme(theme == 'light' ? Brightness.light : Brightness.dark);
    final p = t.extension<Pal>()!;
    final list = reg.variants[c.id];
    final st = dartState(c);
    if (st == 'none' || list == null) {
      return _msg(dp(context), Icons.sync_rounded, 'Dart-превью ещё нет в программе', 'Компонент новее программы. Его Dart-вид появится в следующей версии программы: она собирается в GitHub после отправки.');
    }
    // в старой программе вариант мог быть удалён или добавлен
    final bk = Desk.i.bundledLib.byId(c.id)!;
    final name = k < c.variants.length ? c.variants[k].name : '';
    var bi = bk.variants.indexWhere((v) => v.name == name);
    if (bi < 0) bi = k;
    if (bi >= list.length) return _msg(dp(context), Icons.sync_rounded, 'Этого варианта ещё нет в программе', 'Появится в следующей версии программы.');
    Widget body = Builder(builder: list[bi]);
    if (!c.phone) body = Center(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: body));
    return Theme(
      data: t,
      child: DefaultTextStyle(
        style: TextStyle(fontFamily: 'Inter', color: p.ink, fontSize: 15),
        child: ColoredBox(color: p.bg, child: Material(type: MaterialType.transparency, child: body)),
      ),
    );
  }
}

/// Живая часть карточки: экран или телефон.
Widget stageFor(DComp c, int k, {required String plat, required String theme}) {
  Widget screen() {
    if (plat == 'html') {
      final v = c.variants[k];
      return HtmlStage(Desk.i.lib.previewDoc(c, v.html, theme), key: ValueKey('h${c.id}'));
    }
    return DartStage(c, k, theme, key: ValueKey('d${c.id}:$k:$theme'));
  }

  if (!c.phone) return SizedBox(height: c.stageH, child: screen());
  final tj = Desk.i.lib.tokens.color;
  Color col(String n, Color d) {
    final v = (tj[n] as Map?)?[theme];
    if (v is! String) return d;
    var h = v.replaceAll('#', '');
    if (h.length == 6) h = 'FF$h';
    return Color(int.tryParse(h, radix: 16) ?? d.toARGB32());
  }

  final bg = col('bg', Colors.black), ink = col('ink', Colors.white);
  return Container(
    width: 346,
    height: 680,
    decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(44), border: Border.all(color: Colors.black, width: 7), boxShadow: const [BoxShadow(color: Color(0x1AFFFFFF), spreadRadius: 1)]),
    clipBehavior: Clip.antiAlias,
    child: Stack(children: [
      Column(children: [
        Container(
          height: 40,
          color: bg,
          padding: const EdgeInsets.fromLTRB(26, 0, 26, 4),
          alignment: Alignment.bottomCenter,
          child: Row(children: [
            Text('9:41', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ink)),
            const Spacer(),
            Text('5G', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ink)),
          ]),
        ),
        SizedBox(width: 332, height: 626, child: MediaQuery(data: const MediaQueryData(size: Size(332, 626)), child: screen())),
      ]),
      Positioned(top: 1, left: 0, right: 0, child: Center(child: Container(width: 96, height: 26, decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(999))))),
    ]),
  );
}

// ---------- карточка ----------
class DCompCard extends StatefulWidget {
  const DCompCard(this.c, {super.key});
  final DComp c;
  @override
  State<DCompCard> createState() => _DCompCardState();
}

class _DCompCardState extends State<DCompCard> {
  String? tab; // открытая вкладка кода; null — живой элемент
  bool hover = false;

  DComp get c => widget.c;
  LibView get lv => LibView.i;
  int get k => (lv.vsel[c.id] ?? 0).clamp(0, (c.variants.length - 1).clamp(0, 999));

  List<(String, String?, String?)> tabsOf(DVariant v) => [
        ('Описание', null, null),
        ('HTML', v.html, 'html'),
        if (c.css != null) ('CSS', c.css!.code, 'css'),
        if (c.js != null) ('JS', c.js!.code, 'js'),
        ('Dart', v.dart, 'dart'),
        if (c.flutter != null) (c.flutter!.file.split('/').last, c.flutter!.code, 'dart'),
      ];

  void pick(int i) => lv.select(c.id, i);

  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    return ListenableBuilder(
      listenable: lv,
      builder: (context, _) {
        if (c.variants.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: p.line)),
            child: Center(child: Text('В info.json нет вариантов', style: TextStyle(color: p.mut))),
          );
        }
        final v = c.variants[k];
        final tabs = tabsOf(v);
        final cur = tabs.firstWhere((x) => x.$1 == tab, orElse: () => tabs.first);
        final stale = lv.plat == 'dart' && dartState(c) == 'stale' && tab == null;
        final multi = c.variants.length > 1, many = c.variants.length >= 5;
        final head = SizedBox(
          height: 48,
          child: Padding(
            padding: EdgeInsets.fromLTRB(multi ? 8 : 16, 0, 8, 0),
            child: Row(children: [
              // главному элементу — вся оставшаяся ширина
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: !multi
                      ? Text(v.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: p.ink))
                      : many
                          ? _VDrop(c: c, k: k, onPick: pick)
                          : _VStrip(c: c, k: k, onPick: pick),
                ),
              ),
              const SizedBox(width: 8),
              if (tab != null) ...[
                if (cur.$2 != null) ...[
                  DIcb(Icons.copy_rounded, tip: 'Копировать', onTap: () {
                    Clipboard.setData(ClipboardData(text: cur.$2!));
                    toast(context, 'Скопировано');
                  }),
                  const SizedBox(width: 8),
                ],
                DIcb(Icons.close_rounded, tip: 'Закрыть', onTap: () => setState(() => tab = null)),
              ] else
                DIcb(Icons.code_rounded, tip: 'Код', onTap: () => setState(() => tab = tabs.first.$1)),
            ]),
          ),
        );
        final stage = stageFor(c, k, plat: lv.plat, theme: lv.pv);
        final back = tab == null
            ? null
            : SizedBox(
                height: c.stageH + (c.phone ? 12 : 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
                    child: Wrap(spacing: 2, runSpacing: 2, children: [
                      for (final x in tabs)
                        Material(
                          color: x.$1 == cur.$1 ? p.card2 : Colors.transparent,
                          shape: const StadiumBorder(),
                          child: InkWell(
                            customBorder: const StadiumBorder(),
                            onTap: () => setState(() => tab = x.$1),
                            child: Container(
                              height: 30,
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Center(widthFactor: 1, child: Text(x.$1, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: x.$1 == cur.$1 ? p.ink : p.mut))),
                            ),
                          ),
                        ),
                    ]),
                  ),
                  Expanded(child: ColoredBox(color: p.card2, child: cur.$2 == null ? _info(p) : CodePane(cur.$2!, cur.$3))),
                ]),
              );
        return MouseRegion(
          onEnter: (_) => setState(() => hover = true),
          onExit: (_) => setState(() => hover = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: c.phone ? 372 : null,
            decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: hover ? const Color(0x30FFFFFF) : p.line)),
            clipBehavior: Clip.antiAlias,
            child: Stack(children: [
              Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                head,
                if (back != null) back,
                // живой элемент не пересоздаётся, пока открыт код
                Offstage(
                  offstage: back != null,
                  child: TickerMode(enabled: back == null, child: c.phone ? Padding(padding: const EdgeInsets.fromLTRB(12, 0, 12, 12), child: stage) : stage),
                ),
              ]),
              if (stale)
                Positioned(
                  top: 58,
                  right: 10,
                  child: Tooltip(
                    message: 'Dart-превью в программе старое: новое будет в следующей версии программы',
                    child: SizedBox(width: 22, height: 22, child: Center(child: Container(width: 9, height: 9, decoration: BoxDecoration(color: p.run, shape: BoxShape.circle, boxShadow: [BoxShadow(color: p.run.withValues(alpha: .15), spreadRadius: 4)])))),
                  ),
                ),
            ]),
          ),
        );
      },
    );
  }

  Widget _info(Pal p) {
    final d = Desk.i.lib;
    final files = compFiles(c).map((f) => f.replaceFirst('library/${c.id}/', '')).join(', ');
    final st = TextStyle(fontSize: 14, color: p.mut, height: 1.45);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(c.about, style: st),
        if (c.rules.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text('Правила', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
          const SizedBox(height: 4),
          for (final r in c.rules)
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 4),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('•  ', style: TextStyle(color: p.ink, fontSize: 14)),
                Expanded(child: Text(r, style: TextStyle(fontSize: 14, color: p.ink, height: 1.4))),
              ]),
            ),
        ],
        if (c.uses.isNotEmpty) ...[const SizedBox(height: 10), Text('Использует: ${c.uses.map((u) => d.byId(u)?.title ?? u).join(', ')}', style: st)],
        const SizedBox(height: 10),
        Text('Файлы: library/${c.id}/info.json${files.isEmpty ? '' : ', $files'}', style: TextStyle(fontSize: 12.5, color: p.mut)),
      ]),
    );
  }
}

/// Полоска вариантов: затемнение края и стрелки, выбранный — по центру.
class _VStrip extends StatefulWidget {
  const _VStrip({required this.c, required this.k, required this.onPick});
  final DComp c;
  final int k;
  final ValueChanged<int> onPick;
  @override
  State<_VStrip> createState() => _VStripState();
}

class _VStripState extends State<_VStrip> {
  final sc = ScrollController();
  final keys = <int, GlobalKey>{};
  bool l = false, r = false;

  @override
  void initState() {
    super.initState();
    sc.addListener(_fade);
    WidgetsBinding.instance.addPostFrameCallback((_) => _center(jump: true));
  }

  @override
  void didUpdateWidget(_VStrip old) {
    super.didUpdateWidget(old);
    if (old.k != widget.k) WidgetsBinding.instance.addPostFrameCallback((_) => _center());
  }

  void _fade() {
    if (!sc.hasClients) return;
    final nl = sc.offset > 2, nr = sc.offset < sc.position.maxScrollExtent - 2;
    if (nl != l || nr != r) {
      setState(() {
        l = nl;
        r = nr;
      });
    }
  }

  void _center({bool jump = false}) {
    if (!mounted || !sc.hasClients) return;
    final ctx = keys[widget.k]?.currentContext;
    if (ctx != null) {
      final box = ctx.findRenderObject() as RenderBox;
      final view = context.findRenderObject() as RenderBox;
      final x = box.localToGlobal(Offset.zero, ancestor: view).dx + sc.offset;
      final to = (x - view.size.width / 2 + box.size.width / 2).clamp(0.0, sc.position.maxScrollExtent);
      jump ? sc.jumpTo(to) : sc.animateTo(to, duration: const Duration(milliseconds: 180), curve: Curves.easeOut);
    }
    _fade();
  }

  void _by(int dir) => sc.animateTo((sc.offset + dir * 160).clamp(0.0, sc.position.maxScrollExtent), duration: const Duration(milliseconds: 220), curve: Curves.easeOut);

  @override
  void dispose() {
    sc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    Widget fade(bool left) => IgnorePointer(
          ignoring: !(left ? l : r),
          child: AnimatedOpacity(
            opacity: (left ? l : r) ? 1 : 0,
            duration: const Duration(milliseconds: 150),
            child: Container(
              width: 44,
              alignment: left ? Alignment.centerLeft : Alignment.centerRight,
              decoration: BoxDecoration(
                borderRadius: left ? const BorderRadius.horizontal(left: Radius.circular(999)) : const BorderRadius.horizontal(right: Radius.circular(999)),
                gradient: LinearGradient(begin: left ? Alignment.centerRight : Alignment.centerLeft, end: left ? Alignment.centerLeft : Alignment.centerRight, colors: [p.card2.withValues(alpha: 0), p.card2], stops: const [0, .6]),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Material(
                  color: p.card,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => _by(left ? -1 : 1),
                    child: SizedBox(width: 26, height: 26, child: Icon(left ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, size: 18, color: p.ink)),
                  ),
                ),
              ),
            ),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(999), border: Border.all(color: p.line)),
      child: Stack(children: [
        NotificationListener<ScrollMetricsNotification>(
          onNotification: (_) {
            WidgetsBinding.instance.addPostFrameCallback((_) => _fade());
            return false;
          },
          child: SingleChildScrollView(
            controller: sc,
            scrollDirection: Axis.horizontal,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              for (var i = 0; i < widget.c.variants.length; i++)
                AnimatedContainer(
                  key: keys.putIfAbsent(i, GlobalKey.new),
                  duration: const Duration(milliseconds: 180),
                  curve: const Cubic(.2, .9, .3, 1.1),
                  decoration: BoxDecoration(color: i == widget.k ? p.accent : Colors.transparent, borderRadius: BorderRadius.circular(999)),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => widget.onPick(i),
                    child: Container(
                      height: 28,
                      padding: const EdgeInsets.symmetric(horizontal: 11),
                      alignment: Alignment.center,
                      child: Text(widget.c.variants[i].name, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: i == widget.k ? p.onAccent : p.mut)),
                    ),
                  ),
                ),
            ]),
          ),
        ),
        Positioned(left: 0, top: 0, bottom: 0, child: fade(true)),
        Positioned(right: 0, top: 0, bottom: 0, child: fade(false)),
      ]),
    );
  }
}

/// Пять и больше вариантов: «Главная 1 из 6 ▾» и список.
class _VDrop extends StatefulWidget {
  const _VDrop({required this.c, required this.k, required this.onPick});
  final DComp c;
  final int k;
  final ValueChanged<int> onPick;
  @override
  State<_VDrop> createState() => _VDropState();
}

class _VDropState extends State<_VDrop> {
  bool open = false;

  Future<void> _open() async {
    final p = dp(context);
    final box = context.findRenderObject() as RenderBox;
    final o = box.localToGlobal(Offset.zero, ancestor: Overlay.of(context).context.findRenderObject());
    setState(() => open = true);
    final i = await showMenu<int>(
      context: context,
      position: RelativeRect.fromLTRB(o.dx, o.dy + box.size.height + 6, o.dx + box.size.width, 0),
      color: p.card2,
      constraints: const BoxConstraints(minWidth: 200),
      menuPadding: const EdgeInsets.all(5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: p.line)),
      items: [
        for (var i = 0; i < widget.c.variants.length; i++)
          PopupMenuItem<int>(
            value: i,
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(children: [
              Expanded(child: Text(widget.c.variants[i].name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: p.ink))),
              if (i == widget.k) Container(width: 7, height: 7, decoration: BoxDecoration(color: p.ok, shape: BoxShape.circle)),
            ]),
          ),
      ],
    );
    if (mounted) setState(() => open = false);
    if (i != null) widget.onPick(i);
  }

  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    return Material(
      color: p.card2,
      shape: StadiumBorder(side: BorderSide(color: p.line)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: _open,
        child: Container(
          height: 34,
          padding: const EdgeInsets.fromLTRB(14, 0, 10, 0),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Flexible(child: Text(widget.c.variants[widget.k].name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5, color: p.ink))),
            const SizedBox(width: 8),
            Text('${widget.k + 1} из ${widget.c.variants.length}', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: p.mut)),
            const SizedBox(width: 8),
            AnimatedRotation(turns: open ? .5 : 0, duration: const Duration(milliseconds: 180), child: Icon(Icons.expand_more_rounded, size: 17, color: p.mut)),
          ]),
        ),
      ),
    );
  }
}
