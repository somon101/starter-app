// Студия для ПК: «Новый компонент» / «Изменить», как studio/ui/editor.js.
// Код сайта виден сразу, Dart проверяется в DartPad, «Сохранить» пишет library/<id>/ и по желанию отправляет в GitHub.
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../gen/tokens.dart';
import '../ui.dart';
import 'kit.dart';
import 'lib_card.dart';
import 'lib_data.dart';
import 'library_page.dart';
import 'mockups_page.dart' show DSeg;
import 'repo.dart';

const _tr = {
  'а': 'a', 'б': 'b', 'в': 'v', 'г': 'g', 'д': 'd', 'е': 'e', 'ё': 'e', 'ж': 'zh', 'з': 'z', 'и': 'i', 'й': 'y', 'к': 'k', 'л': 'l', 'м': 'm', 'н': 'n', 'о': 'o', 'п': 'p', //
  'р': 'r', 'с': 's', 'т': 't', 'у': 'u', 'ф': 'f', 'х': 'h', 'ц': 'c', 'ч': 'ch', 'ш': 'sh', 'щ': 'sch', 'ъ': '', 'ы': 'y', 'ь': '', 'э': 'e', 'ю': 'yu', 'я': 'ya',
};
String slugOf(String s) {
  final t = s.toLowerCase().split('').map((ch) => _tr[ch] ?? ch).join().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '');
  return t.length > 40 ? t.substring(0, 40) : t;
}

class Draft {
  Draft();
  String title = '', id = '', section = 'Компоненты', about = '', rules = '', css = '', js = '', dart = '';
  List<String> uses = [];
  num order = 100;
  double height = 0;
  bool wide = false;
  List<DVariant> variants = [];

  static Draft blank() => Draft()
    ..css = '/* Стили. Только токены: var(--accent), var(--card), var(--radius-pill)… */\n.my-comp {\n  padding: 12px 16px;\n  border-radius: var(--radius-card);\n  background: var(--card);\n  color: var(--ink);\n  border: 1px solid var(--line);\n}\n'
    ..dart = "// Нужен tokens.dart.\nimport 'package:flutter/material.dart';\nimport 'tokens.dart';\n\nclass MyWidget extends StatelessWidget {\n  const MyWidget(this.text, {super.key});\n  final String text;\n\n  @override\n  Widget build(BuildContext context) {\n    final p = context.pal;\n    return Container(\n      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),\n      decoration: BoxDecoration(\n        color: p.card,\n        borderRadius: BorderRadius.circular(Radii.card),\n        border: Border.all(color: p.line),\n      ),\n      child: Text(text, style: TextStyle(color: p.ink)),\n    );\n  }\n}\n"
    ..variants = [DVariant.of('Обычный', '<div class="my-comp">Пример</div>', "const MyWidget('Пример')")];

  DComp comp() => DComp(
        id: id.isEmpty ? 'new-component' : id,
        title: title.isEmpty ? 'Новый компонент' : title,
        section: section,
        about: about,
        uses: uses,
        variants: variants,
        css: DFile('web/x.css', css),
        js: js.trim().isEmpty ? null : DFile('web/x.js', js),
        flutter: DFile('flutter/x.dart', dart),
      );
}

class DeskEditor extends StatefulWidget {
  const DeskEditor({super.key});
  static Draft? _d;
  static String? _editing;
  static bool _idTouched = false;
  static int _sel = 0;
  static String _mode = 'html';
  static int _gen = 0; // меняется — поля формы пересоздаются

  static void reset() {
    _d = null;
    _editing = null;
  }

  /// «В Студию» из экрана проекта: новый компонент с Dart-кодом, сделанным в проекте; HTML дописывается здесь.
  static void fromProject(String title, String dart, String about) {
    _editing = null;
    _idTouched = false;
    _sel = 0;
    _mode = 'html';
    _gen++;
    _d = Draft.blank()
      ..title = title
      ..id = slugOf(title)
      ..about = about
      ..dart = dart;
  }

  static void edit(DComp c) {
    _editing = c.id;
    _idTouched = true;
    _sel = 0;
    _mode = 'html';
    _gen++;
    _d = Draft()
      ..title = c.title
      ..id = c.id
      ..section = c.section
      ..about = c.about
      ..rules = c.rules.join('\n')
      ..uses = [...c.uses]
      ..order = c.order
      ..css = c.css?.code ?? ''
      ..js = c.js?.code ?? ''
      ..dart = c.flutter?.code ?? ''
      ..variants = [for (final v in c.variants) DVariant.of(v.name, v.html, v.dart)]
      ..height = c.height
      ..wide = c.wide;
  }

  @override
  State<DeskEditor> createState() => _DeskEditorState();
}

class _DeskEditorState extends State<DeskEditor> {
  final hold = Object();
  final sc = ScrollController();
  String err = '';
  bool busy = false, push = true, newSec = false, compiled = false;
  String pvDoc = '';
  Timer? _t;

  Draft get D => DeskEditor._d!;
  int get sel => DeskEditor._sel.clamp(0, D.variants.length - 1);

  @override
  void initState() {
    super.initState();
    if (DeskEditor._d == null) {
      DeskEditor._d = Draft.blank();
      DeskEditor._editing = null;
      DeskEditor._idTouched = false;
      DeskEditor._sel = 0;
      DeskEditor._mode = 'html';
      DeskEditor._gen++;
    }
    Desk.i.holds.add(hold); // пока правим, обновление само не принимается
    _paint();
  }

  @override
  void dispose() {
    Desk.i.holds.remove(hold);
    _t?.cancel();
    sc.dispose();
    super.dispose();
  }

  void _later() {
    _t?.cancel();
    _t = Timer(const Duration(milliseconds: 250), () {
      if (mounted && DeskEditor._mode == 'html') setState(_paint);
    });
  }

  /// HTML-превью черновика: CSS и JS выбранных «Использует» + свои.
  void _paint() {
    final lib = Desk.i.lib;
    final all = <String>{};
    void uses(String id) {
      final x = lib.byId(id);
      if (x == null) return;
      for (final u in x.uses) {
        if (all.add(u)) uses(u);
      }
    }

    for (final u in D.uses) {
      all.add(u);
      uses(u);
    }
    var css = '', js = '';
    for (final id in all) {
      final x = lib.byId(id);
      if (x == null) continue;
      if (x.css != null) css += '\n${x.css!.code}';
      if (x.js != null) js += '\n;${x.js!.code}';
    }
    css += '\n${D.css}';
    js += '\n;${D.js}';
    final v = D.variants.isEmpty ? null : D.variants[sel];
    pvDoc = lib.previewDoc(D.comp(), v?.html ?? '', LibView.i.pv, css: css, js: js);
  }

  /// Один Dart-файл для DartPad, как studio/lib/dart-program.js.
  String _program() {
    final lib = Desk.i.lib, c = D.comp();
    final parts = [lib.tokens.colorsDart, lib.tokens.sizesDart];
    final seen = <String>{};
    void add(String id) {
      if (!seen.add(id)) return;
      final x = id == c.id ? c : lib.byId(id);
      if (x == null) return;
      x.uses.forEach(add);
      if (x.flutter != null && x.flutter!.code.isNotEmpty) parts.add(x.flutter!.code);
    }

    add(c.id);
    final imports = <String>{};
    final body = parts.map((p) => p.split('\n').where((l) {
          if (RegExp(r'^import\s').hasMatch(l)) {
            if (!RegExp(r"tokens\.dart|^import\s+'(?!package:|dart:)").hasMatch(l)) imports.add(l.trim());
            return false;
          }
          return true;
        }).join('\n')).join('\n\n');
    imports.add("import 'package:flutter/material.dart';");
    final b = LibView.i.pv == 'light' ? 'Brightness.light' : 'Brightness.dark';
    final expr = (D.variants[sel]).dart.trim();
    return '''${(imports.toList()..sort()).join('\n')}

// Превью Студии: ${c.title}
void main() => runApp(const _StudioPreview());

class _StudioPreview extends StatelessWidget {
  const _StudioPreview();
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: studioTheme($b),
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Builder(builder: (context) =>
                $expr
              ),
            ),
          ),
        ),
      );
}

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

$body
''';
  }

  /// Страница с DartPad внутри: код отправляется, когда DartPad готов.
  String _dartpadDoc() {
    final theme = LibView.i.pv;
    return '<!DOCTYPE html><html><head><meta charset="utf-8"><style>html,body{margin:0;height:100%;background:#0B0B0D}iframe{border:0;width:100%;height:100%}</style></head><body>'
        '<iframe id="f" src="https://dartpad.dev/?embed=true&theme=$theme"></iframe><script>'
        'const code=${jsonEncode(_program())};'
        'addEventListener("message",(e)=>{if(e.origin!=="https://dartpad.dev"||!e.data||e.data.type!=="ready")return;'
        'document.getElementById("f").contentWindow.postMessage({type:"sourceCode",sourceCode:code},"https://dartpad.dev");});'
        '</script></body></html>';
  }

  Future<void> _save() async {
    setState(() => err = '');
    final id = D.id.trim();
    final lib = Desk.i.lib;
    if (D.title.trim().isEmpty) return setState(() => err = 'Нужно название.');
    if (!RegExp(r'^[a-z0-9][a-z0-9-]*$').hasMatch(id)) return setState(() => err = 'Имя папки: латинские буквы, цифры и дефис.');
    if (DeskEditor._editing == null && lib.byId(id) != null) return setState(() => err = 'Компонент с таким именем папки уже есть.');
    if (D.variants.isEmpty || D.variants.any((v) => v.html.trim().isEmpty || v.dart.trim().isEmpty)) return setState(() => err = 'У каждого варианта нужен и HTML, и Dart.');
    if (D.dart.trim().isEmpty) return setState(() => err = 'Нужен Dart-файл компонента.');
    setState(() => busy = true);
    final r = await Desk.i.saveComponent(
      id: id,
      title: D.title.trim(),
      section: D.section,
      order: D.order,
      about: D.about.trim(),
      rules: D.rules.split('\n').map((x) => x.trim()).where((x) => x.isNotEmpty).toList(),
      uses: D.uses,
      css: D.css,
      js: D.js,
      dart: D.dart,
      variants: D.variants,
      height: D.height,
      wide: D.wide,
      push: Desk.i.git && push,
    );
    if (!mounted) return;
    setState(() => busy = false);
    if (r.$1 != null) return setState(() => err = r.$1!);
    toast(context, r.$2);
    DeskEditor.reset();
    LibNav.page.value = id;
  }

  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    final editing = DeskEditor._editing;
    return Column(children: [
      DTop(editing != null ? 'Изменить: ${D.title}' : 'Новый компонент', help: 'new'),
      Expanded(
        child: LayoutBuilder(builder: (context, box) {
          final w = (box.maxWidth - 64).clamp(280.0, 1320.0);
          final two = w >= 1100 - 64;
          final form = _form(p);
          final pv = _preview(p);
          return Scrollbar(
            controller: sc,
            child: SingleChildScrollView(
              controller: sc,
              padding: const EdgeInsets.fromLTRB(32, 20, 32, 60),
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: w,
                  child: two
                      ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Expanded(child: form),
                          const SizedBox(width: 18),
                          SizedBox(width: (w * .34).clamp(320.0, 440.0), child: pv),
                        ])
                      : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [form, const SizedBox(height: 18), pv]),
                ),
              ),
            ),
          );
        }),
      ),
    ]);
  }

  Widget _sec(Pal p, String t, List<Widget> ch) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: p.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(t, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.ink)),
          for (final c in ch) ...[const SizedBox(height: 12), c],
        ]),
      );

  Widget _fl(Pal p, String label, Widget field) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(label, style: TextStyle(fontSize: 13, color: p.mut)),
        const SizedBox(height: 6),
        field,
      ]);

  Widget _in(Pal p, String key, String value, ValueChanged<String> on, {int lines = 1, bool code = false, bool readOnly = false, String hint = '', double radius = 15}) => TextFormField(
        key: ValueKey('${DeskEditor._gen}:$key'),
        initialValue: value,
        readOnly: readOnly,
        minLines: lines,
        maxLines: lines == 1 ? 1 : null,
        onChanged: (v) {
          on(v);
          _later();
        },
        style: code ? monoFont.copyWith(fontSize: 12.5, height: 1.55, color: p.ink) : TextStyle(fontSize: lines == 1 ? 15 : 14, color: readOnly ? p.mut : p.ink),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: p.mut),
          isDense: true,
          filled: true,
          fillColor: p.card2,
          contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: lines == 1 ? 11 : 10),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(radius), borderSide: BorderSide(color: p.line)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(radius), borderSide: BorderSide(color: p.mut)),
        ),
      );

  Widget _form(Pal p) {
    final lib = Desk.i.lib, editing = DeskEditor._editing;
    final others = lib.comps.where((c) => c.id != editing).toList();
    final secs = <String>{'Компоненты', 'Анимации', 'Шаблоны', ...lib.comps.map((c) => c.section)}.toList();
    if (!secs.contains(D.section) && !newSec) secs.add(D.section);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _sec(p, 'Основное', [
        _fl(p, 'Название в Студии', _in(p, 'title', D.title, hint: 'Например, Карточка товара', (v) {
          D.title = v;
          if (editing == null && !DeskEditor._idTouched) {
            D.id = slugOf(v);
            setState(() {}); // имя папки обновится ниже
          }
        })),
        _fl(p, 'Имя папки (латиницей)', _in(p, 'id:${DeskEditor._idTouched ? '' : D.id}', D.id, readOnly: editing != null, hint: 'product-card', (v) {
          D.id = v;
          DeskEditor._idTouched = true;
        })),
        _fl(
          p,
          'Категория',
          Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(15), border: Border.all(color: p.line)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: newSec ? '__new' : D.section,
                isExpanded: true,
                dropdownColor: p.card2,
                borderRadius: BorderRadius.circular(16),
                style: TextStyle(fontSize: 15, color: p.ink),
                items: [
                  for (final s in secs) DropdownMenuItem(value: s, child: Text(s)),
                  const DropdownMenuItem(value: '__new', child: Text('Новая категория…')),
                ],
                onChanged: (v) => setState(() {
                  newSec = v == '__new';
                  if (!newSec && v != null) D.section = v;
                }),
              ),
            ),
          ),
        ),
        if (newSec) _fl(p, 'Новая категория', _in(p, 'sec', '', hint: 'Например, Формы', (v) => D.section = v.trim().isEmpty ? 'Компоненты' : v.trim())),
        _fl(p, 'Что это и когда использовать', _in(p, 'about', D.about, lines: 2, (v) => D.about = v)),
        _fl(p, 'Правила (каждое с новой строки)', _in(p, 'rules', D.rules, lines: 3, (v) => D.rules = v)),
        _fl(
          p,
          'Использует другие компоненты',
          others.isEmpty
              ? Text('нет', style: TextStyle(fontSize: 13, color: p.mut))
              : Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final c in others)
                    _Opt(c.title, D.uses.contains(c.id), (on) {
                      setState(() => on ? D.uses.add(c.id) : D.uses.remove(c.id));
                      _later();
                    }),
                ]),
        ),
      ]),
      const SizedBox(height: 14),
      _sec(p, 'Сайт: HTML, CSS, JS', [
        _fl(p, 'CSS компонента', _in(p, 'css', D.css, lines: 8, code: true, (v) => D.css = v)),
        _fl(p, 'JS (поведение, если нужно)', _in(p, 'js', D.js, lines: 4, code: true, (v) => D.js = v)),
      ]),
      const SizedBox(height: 14),
      _sec(p, 'Flutter: Dart', [
        _fl(p, 'Dart-файл компонента (один файл, без сторонних пакетов)', _in(p, 'dart', D.dart, lines: 14, code: true, (v) => D.dart = v)),
      ]),
      const SizedBox(height: 14),
      _sec(p, 'Варианты', [
        for (var i = 0; i < D.variants.length; i++)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: i == sel ? p.mut : p.line)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(child: _in(p, 'vn$i', D.variants[i].name, radius: 999, (v) => setState(() => D.variants[i].name = v))),
                const SizedBox(width: 8),
                DPill(i == sel ? 'В превью' : 'Показать', sm: true, onTap: () => setState(() {
                      DeskEditor._sel = i;
                      compiled = false;
                      _paint();
                    })),
                if (D.variants.length > 1) ...[
                  const SizedBox(width: 8),
                  DIcb(Icons.close_rounded, tip: 'Удалить вариант', onTap: () => setState(() {
                        D.variants.removeAt(i);
                        DeskEditor._sel = sel.clamp(0, D.variants.length - 1);
                        DeskEditor._gen++;
                        _paint();
                      })),
                ],
              ]),
              const SizedBox(height: 10),
              _fl(p, 'HTML варианта', _in(p, 'vh$i', D.variants[i].html, lines: 3, code: true, (v) => D.variants[i].html = v)),
              const SizedBox(height: 10),
              _fl(p, 'Dart: одно выражение-виджет', _in(p, 'vd$i', D.variants[i].dart, lines: 2, code: true, (v) => D.variants[i].dart = v)),
            ]),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: DPill('Вариант', icon: Icons.add_rounded, onTap: () => setState(() {
                final last = D.variants.isEmpty ? null : D.variants.last;
                D.variants.add(DVariant.of('Вариант ${D.variants.length + 1}', last?.html ?? '', last?.dart ?? ''));
                DeskEditor._sel = D.variants.length - 1;
                _paint();
              })),
        ),
      ]),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: p.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (Desk.i.git)
            InkWell(
              onTap: () => setState(() => push = !push),
              child: Row(children: [
                SizedBox(width: 22, height: 22, child: Checkbox(value: push, onChanged: (v) => setState(() => push = v ?? false), activeColor: p.accent, checkColor: p.onAccent)),
                const SizedBox(width: 8),
                Text('Отправить в GitHub', style: TextStyle(fontSize: 14, color: p.ink)),
              ]),
            ),
          if (err.isNotEmpty) ...[const SizedBox(height: 12), Text(err, style: TextStyle(fontSize: 14, color: p.bad))],
          const SizedBox(height: 12),
          Wrap(alignment: WrapAlignment.end, spacing: 8, runSpacing: 8, children: [
            editing != null
                ? DPill('Отмена', onTap: () {
                    DeskEditor.reset();
                    LibNav.page.value = editing;
                  })
                : DPill('Очистить', onTap: () => setState(() {
                      DeskEditor._d = Draft.blank();
                      DeskEditor._idTouched = false;
                      DeskEditor._sel = 0;
                      DeskEditor._gen++;
                      newSec = false;
                      _paint();
                    })),
            DPill(editing != null ? 'Сохранить изменения' : 'Сохранить компонент', icon: Icons.check_rounded, acc: true, onTap: busy ? null : _save),
          ]),
        ]),
      ),
    ]);
  }

  Widget _preview(Pal p) {
    final mode = DeskEditor._mode;
    final v = D.variants.isEmpty ? null : D.variants[sel];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Align(
        alignment: Alignment.centerLeft,
        child: DSeg<String>(
          value: mode,
          items: const [('html', 'HTML', null, null), ('dart', 'Flutter (DartPad)', null, null)],
          onChanged: (m) => setState(() {
            DeskEditor._mode = m;
            compiled = false;
            if (m == 'html') _paint();
          }),
        ),
      ),
      const SizedBox(height: 10),
      Text.rich(TextSpan(text: 'Вариант: ', style: TextStyle(fontSize: 13, color: p.mut), children: [TextSpan(text: v?.name ?? '', style: TextStyle(fontWeight: FontWeight.w700, color: p.ink))])),
      const SizedBox(height: 10),
      if (mode == 'html')
        Container(
          height: 360,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: p.line)),
          clipBehavior: Clip.antiAlias,
          child: HtmlStage(pvDoc),
        )
      else if (!compiled)
        Container(
          constraints: const BoxConstraints(minHeight: 240),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: p.bg, borderRadius: BorderRadius.circular(16)),
          alignment: Alignment.center,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('DartPad соберёт Dart-код этого варианта вместе с токенами и компонентами из «Использует». Нужен интернет.', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: p.mut)),
            const SizedBox(height: 12),
            DPill('Компилировать', icon: Icons.play_arrow_rounded, acc: true, onTap: () => setState(() => compiled = true)),
          ]),
        )
      else ...[
        Container(height: 600, decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)), clipBehavior: Clip.antiAlias, child: HtmlStage(_dartpadDoc())),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Text.rich(TextSpan(style: TextStyle(fontSize: 13, color: p.mut), children: const [
            TextSpan(text: 'Код вставлен. Нажмите '),
            TextSpan(text: 'Run', style: TextStyle(fontWeight: FontWeight.w700)),
            TextSpan(text: ' справа вверху в DartPad. Ошибки видны там же, внизу (Problems).'),
          ])),
        ),
      ],
    ]);
  }
}

class _Opt extends StatelessWidget {
  const _Opt(this.t, this.on, this.f);
  final String t;
  final bool on;
  final ValueChanged<bool> f;
  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    return Material(
      color: Colors.transparent,
      shape: StadiumBorder(side: BorderSide(color: p.line)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => f(!on),
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(width: 18, height: 18, child: Checkbox(value: on, onChanged: (v) => f(v ?? false), activeColor: p.accent, checkColor: p.onAccent)),
            const SizedBox(width: 6),
            Text(t, style: TextStyle(fontSize: 14, color: p.ink)),
          ]),
        ),
      ),
    );
  }
}
