// Выделение текста: выделили — над ним маленькое окошко: 6 цветов, «Убрать цвет» и «Копировать». Нужен tokens.dart.
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'tokens.dart';

enum HighlightPreset { none, selected, painted }

const demoHighlightText = [
  'Одну вещь я узнал благодаря проверке орфографии: я регулярно выдумываю слова. Я набираю слово, а компьютер говорит, что его не существует.',
  'Но раз оно звучит как то, что я хочу сказать, иногда я всё равно оставляю его.',
];

/// Цвета маркера по порядку на окошке.
List<(Color, String)> highlightColors(Pal p) => [(p.run, 'Жёлтый'), (p.ok, 'Зелёный'), (p.blue, 'Синий'), (p.pink, 'Розовый'), (p.plan, 'Фиолетовый'), (p.orange, 'Оранжевый')];

class TextHighlight extends StatefulWidget {
  const TextHighlight({super.key, this.paragraphs = demoHighlightText, this.preset = HighlightPreset.none, this.hint = 'Выделите текст мышкой или пальцем', this.onChanged});
  final List<String> paragraphs;
  final HighlightPreset preset;
  final String hint;
  /// Метки после правки: начало, конец (в тексте, где абзацы склеены через пустую строку) и номер цвета.
  final ValueChanged<List<(int, int, int)>>? onChanged;

  @override
  State<TextHighlight> createState() => _TextHighlightState();
}

class _Ctl extends TextEditingController {
  _Ctl(String text, this.paraStarts) : super(text: text);
  final List<int> paraStarts;
  List<(int, int, int)> marks = [];
  Pal? pal;

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    final p = pal ?? context.pal;
    final cols = highlightColors(p);
    final cuts = <int>{0, text.length, ...paraStarts, for (final s in paraStarts) if (s >= 2) s - 1};
    for (final m in marks) {
      cuts..add(m.$1)..add(m.$2);
    }
    final pts = cuts.where((c) => c >= 0 && c <= text.length).toList()..sort();
    final last = paraStarts.last;
    final out = <TextSpan>[];
    for (var i = 0; i + 1 < pts.length; i++) {
      final a = pts[i], b = pts[i + 1];
      if (a == b) continue;
      final chunk = text.substring(a, b);
      // пустая строка между абзацами — маленькая, как отступ 16 px
      if (chunk == '\n' && paraStarts.contains(b)) {
        out.add(const TextSpan(text: '\n', style: TextStyle(fontSize: 16, height: 1)));
        continue;
      }
      (int, int, int)? mk;
      for (final m in marks) {
        if (m.$1 <= a && m.$2 >= b) mk = m;
      }
      out.add(TextSpan(
        text: chunk,
        style: TextStyle(
          color: a >= last && paraStarts.length > 1 ? Color.lerp(p.bg, p.ink, .62) : null,
          backgroundColor: mk == null ? null : cols[mk.$3].$1.withValues(alpha: .4),
        ),
      ));
    }
    return TextSpan(style: style, children: out);
  }
}

class _Delegate implements TextSelectionGestureDetectorBuilderDelegate {
  _Delegate(this.editableTextKey);
  @override
  final GlobalKey<EditableTextState> editableTextKey;
  @override
  bool get forcePressEnabled => false;
  @override
  bool get selectionEnabled => true;
}

class _TextHighlightState extends State<TextHighlight> {
  final _key = GlobalKey<EditableTextState>();
  final _focus = FocusNode();
  late final _Ctl _c;
  late final _gestures = TextSelectionGestureDetectorBuilder(delegate: _Delegate(_key));
  Rect? _sel; // первая и последняя строки выделения в координатах текста
  double _selAx = 0;
  bool _copied = false;
  Timer? _t;

  static const _top = 70.0, _side = 4.0;

  @override
  void initState() {
    super.initState();
    final starts = <int>[];
    var at = 0;
    for (final para in widget.paragraphs) {
      starts.add(at);
      at += para.length + 2;
    }
    _c = _Ctl(widget.paragraphs.join('\n\n'), starts)..addListener(_onSel);
    final p1 = widget.paragraphs.first;
    final i1 = p1.indexOf('благодаря'), i2 = p1.indexOf('слова.') + 6;
    if (i1 >= 0 && i2 > i1 && widget.preset != HighlightPreset.none) {
      if (widget.preset == HighlightPreset.selected) {
        _c.selection = TextSelection(baseOffset: i1, extentOffset: i2);
      } else if (widget.paragraphs.length > 1) {
        final j = widget.paragraphs[1].indexOf('звучит');
        _c.marks = [(i1, i2, 0), if (j >= 0) (starts[1] + j, starts[1] + j + 'звучит как то, что я хочу сказать'.length, 1)];
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _place());
  }

  @override
  void dispose() {
    _t?.cancel();
    _c.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onSel() => WidgetsBinding.instance.addPostFrameCallback((_) => _place());

  void _place() {
    if (!mounted) return;
    final s = _c.selection;
    final re = _key.currentState?.renderEditable;
    if (re == null || !s.isValid || s.isCollapsed) {
      if (_sel != null) setState(() => _sel = null);
      return;
    }
    final boxes = re.getBoxesForSelection(s).where((b) => b.right - b.left > 1).toList();
    if (boxes.isEmpty) return setState(() => _sel = null);
    final f = boxes.first, l = boxes.last;
    final ax = boxes.length > 1 ? (f.left + boxes.map((b) => b.right).reduce(math.max)) / 2 : (f.left + f.right) / 2;
    setState(() {
      _sel = Rect.fromLTRB(f.left, f.top, l.right, l.bottom);
      _selAx = ax;
    });
  }

  void _paint(int? color) {
    final s = _c.selection;
    if (s.isCollapsed) return;
    final a = s.start, b = s.end;
    final next = <(int, int, int)>[];
    for (final m in _c.marks) {
      if (m.$2 <= a || m.$1 >= b) {
        next.add(m);
        continue;
      }
      if (m.$1 < a) next.add((m.$1, a, m.$3));
      if (m.$2 > b) next.add((b, m.$2, m.$3));
    }
    if (color != null) next.add((a, b, color));
    _c.marks = next;
    _c.value = _c.value.copyWith(selection: TextSelection.collapsed(offset: b));
    widget.onChanged?.call(List.unmodifiable(next));
  }

  void _copy() {
    final s = _c.selection;
    if (s.isCollapsed) return;
    Clipboard.setData(ClipboardData(text: s.textInside(_c.text)));
    setState(() => _copied = true);
    _t?.cancel();
    _t = Timer(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() => _copied = false);
      _c.selection = TextSelection.collapsed(offset: s.end);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    _c.pal = p;
    final narrow = MediaQuery.sizeOf(context).width <= 420;
    final style = TextStyle(fontSize: narrow ? 19 : 21, height: 1.55, letterSpacing: -.2, color: p.ink, fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily);
    final desktop = switch (defaultTargetPlatform) { TargetPlatform.android || TargetPlatform.iOS || TargetPlatform.fuchsia => false, _ => true };
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: LayoutBuilder(builder: (context, box) {
        final w = box.maxWidth.isFinite ? box.maxWidth : 440.0;
        return Column(mainAxisSize: MainAxisSize.min, children: [
          Stack(clipBehavior: Clip.none, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(_side, _top, _side, 10),
              child: NotificationListener<SizeChangedLayoutNotification>(
                onNotification: (_) {
                  _onSel();
                  return false;
                },
                child: SizeChangedLayoutNotifier(
                  child: _gestures.buildGestureDetector(
                    behavior: HitTestBehavior.translucent,
                    child: EditableText(
                      key: _key,
                      controller: _c,
                      focusNode: _focus,
                      readOnly: true,
                      showCursor: false,
                      maxLines: null,
                      style: style,
                      cursorColor: p.blue,
                      backgroundCursorColor: p.mut,
                      selectionColor: p.blue.withValues(alpha: .4),
                      selectionControls: desktop ? desktopTextSelectionHandleControls : materialTextSelectionHandleControls,
                      enableInteractiveSelection: true,
                      rendererIgnoresPointer: true,
                      showSelectionHandles: !desktop,
                      onSelectionChanged: (_, __) => _onSel(),
                    ),
                  ),
                ),
              ),
            ),
            if (_sel != null) _pop(p, narrow, w),
          ]),
          const SizedBox(height: 18),
          Text(widget.hint, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: p.mut)),
        ]);
      }),
    );
  }

  Widget _pop(Pal p, bool narrow, double w) {
    final light = Theme.of(context).brightness == Brightness.light;
    final b = narrow ? 30.0 : 34.0, gap = narrow ? 3.0 : 6.0, pad = narrow ? 5.0 : 6.0;
    final W = 2 * pad + 8 * b + 5 + 8 * gap + 2, H = 2 * pad + b + 2;
    final ax0 = _selAx + _side;
    final left = math.max(0.0, math.min(ax0 - W / 2, w - W));
    var top = _sel!.top + _top - H - 10;
    final down = top < 0;
    if (down) top = _sel!.bottom + _top + 10;
    final ax = (ax0 - left).clamp(16.0, W - 16);
    final bg = light ? p.card : p.card2;
    final sh = light ? p.ink.withValues(alpha: .16) : p.bg.withValues(alpha: .75);
    final cols = highlightColors(p);
    Widget btn(String tip, VoidCallback on, Widget child) => Tooltip(
          message: tip,
          child: InkWell(
            onTap: on,
            borderRadius: BorderRadius.circular(10),
            hoverColor: p.ink.withValues(alpha: .08),
            child: SizedBox.square(dimension: b, child: Center(child: child)),
          ),
        );
    return Positioned(
      left: left,
      top: top,
      child: TweenAnimationBuilder<double>(
        key: ValueKey(_sel),
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 160),
        curve: Motion.curve,
        builder: (_, v, c) => Opacity(opacity: v.clamp(0, 1), child: Transform.translate(offset: Offset(0, 4 * (1 - v)), child: Transform.scale(scale: .95 + .05 * v, child: c))),
        child: Stack(clipBehavior: Clip.none, children: [
          Container(
            width: W,
            height: H,
            padding: EdgeInsets.all(pad),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.line),
              boxShadow: [BoxShadow(color: sh, blurRadius: 30, offset: const Offset(0, 12))],
            ),
            child: Material(
              type: MaterialType.transparency,
              child: Row(children: [
                for (var i = 0; i < cols.length; i++) ...[
                  btn(cols[i].$2, () => _paint(i), Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(color: cols[i].$1, shape: BoxShape.circle, border: Border.all(color: p.ink.withValues(alpha: .12))),
                  )),
                  SizedBox(width: gap),
                ],
                btn('Убрать цвет', () => _paint(null), Icon(Icons.block, size: 18, color: p.mut)),
                SizedBox(width: gap),
                Container(width: 1, height: 20, margin: const EdgeInsets.symmetric(horizontal: 2), color: p.line),
                SizedBox(width: gap),
                btn('Копировать', _copy, Icon(_copied ? Icons.check : Icons.copy_outlined, size: 18, color: _copied ? p.ok : p.ink)),
              ]),
            ),
          ),
          // хвостик к выделению
          Positioned(
            left: ax - 5.5,
            top: down ? -6 : null,
            bottom: down ? null : -6,
            child: Transform.rotate(
              angle: down ? math.pi * 1.25 : math.pi / 4,
              child: Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: const BorderRadius.only(bottomRight: Radius.circular(3)),
                  border: Border(right: BorderSide(color: p.line), bottom: BorderSide(color: p.line)),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
