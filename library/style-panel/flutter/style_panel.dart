// Оформление: панель свойств — фон и цвет рамки (образец и поле HEX), толщина рамки с единицами, стиль рамки списком,
// скругление и прозрачность. Нужен tokens.dart. Замок в центре связывает углы, нажатие на угол задаёт его отдельно.
// Числа меняются стрелками ↑↓ (с Shift — по 10) или протяжкой по подписи. Неверный цвет — красная рамка и подсказка.
// До 340 px подписи встают над полями. Выбор цвета из образца — через pickColor (во Flutter нет своего окна выбора цвета).
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'tokens.dart';

enum StylePanelState { link, corner, err, shut }

Color _mix(Color a, Color b, double pa) => Color.lerp(b, a, pa)!;

const _dn = '<path d="M6 9l6 6 6-6"/>';
const _okI = '<path d="M5 12.5l4.5 4.5L19 7.5"/>';
const _lk = '<path d="M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1"/><path d="M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1"/>';
const _ul = '$_lk<path d="M4 4l16 16"/>';

const _styles = [('solid', 'Сплошная'), ('dash', 'Пунктир'), ('dot', 'Точки'), ('none', 'Нет')];
const _lim = {'bw': (0, 20), 'r': (0, 200), 'op': (0, 100)};

final _hexRe = RegExp(r'^#?[0-9a-f]{6}$', caseSensitive: false);
bool _okHex(String v) => _hexRe.hasMatch(v.trim());
String _norm(String v) => '#${v.trim().replaceAll('#', '').toUpperCase()}';
Color _hexColor(String v) {
  final n = int.parse(_norm(v).substring(1), radix: 16);
  return Color.fromARGB(255, (n >> 16) & 255, (n >> 8) & 255, n & 255);
}

String _colorHex(Color c) {
  String h(double v) => (v * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
  return '#${h(c.r)}${h(c.g)}${h(c.b)}'.toUpperCase();
}

class StylePanel extends StatefulWidget {
  const StylePanel({super.key, this.state = StylePanelState.link, this.pickColor});
  final StylePanelState state;

  /// Окно выбора цвета по нажатию на образец (например, из пакета приложения). Без него нажатие ставит курсор в поле HEX.
  final Future<Color?> Function(Color current)? pickColor;
  @override
  State<StylePanel> createState() => _StylePanelState();
}

class _StylePanelState extends State<StylePanel> {
  late bool _shut, _lkd;
  late int _sel, _bw, _op;
  late List<int> _r;
  late String _st;
  final _unit = {'bw': 'PX', 'r': 'PX', 'op': '%'};
  late Color _bgSw, _bcSw;
  final _c = {for (final k in ['bg', 'bc', 'bw', 'r', 'op']) k: TextEditingController()};
  final _f = {for (final k in ['bg', 'bc', 'bw', 'r', 'op']) k: FocusNode()};
  final _links = {for (final k in ['st', 'bw', 'r']) k: LayerLink()};
  final _keys = {for (final k in ['st', 'bw', 'r']) k: GlobalKey()};
  final _oc = OverlayPortalController();
  String? _menu;
  double _menuW = 140;

  @override
  void initState() {
    super.initState();
    for (final e in _f.entries) {
      e.value.addListener(() {
        if (!e.value.hasFocus) _blur(e.key);
        setState(() {});
      });
    }
    _load();
  }

  @override
  void didUpdateWidget(StylePanel old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) setState(_load);
  }

  void _load() {
    final s = widget.state;
    _shut = s == StylePanelState.shut;
    _lkd = s != StylePanelState.corner;
    _sel = 0;
    _bw = 1;
    _op = 100;
    _st = s == StylePanelState.corner ? 'dash' : 'solid';
    _r = s == StylePanelState.corner ? [24, 24, 4, 4] : [8, 8, 8, 8];
    _unit.addAll({'bw': 'PX', 'r': 'PX', 'op': '%'});
    final bg = s == StylePanelState.err ? '#FFFFF' : '#FFFFFF';
    _c['bg']!.text = bg;
    _c['bc']!.text = '#D9D9D9';
    _bgSw = _okHex(bg) ? _hexColor(bg) : _hexColor('#FFFFFF');
    _bcSw = _hexColor('#D9D9D9');
    _c['bw']!.text = '$_bw';
    _c['op']!.text = '$_op';
    _c['r']!.text = '${_curR()}';
    _close();
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    for (final f in _f.values) {
      f.dispose();
    }
    super.dispose();
  }

  int _curR() => _lkd ? _r[0] : _r[_sel];
  int _cur(String id) => id == 'r' ? _curR() : (id == 'bw' ? _bw : _op);

  void _setR(int v) {
    if (_lkd) {
      _r = List.filled(4, v);
    } else {
      _r[_sel] = v;
    }
  }

  // ограничить, округлить и показать в поле
  void _setN(String id, num v) {
    final (a, b) = _lim[id]!;
    final n = v.round().clamp(a, b);
    setState(() {
      if (id == 'r') {
        _setR(n);
      } else if (id == 'bw') {
        _bw = n;
      } else {
        _op = n;
      }
      _c[id]!.text = '$n';
    });
  }

  void _typed(String id, String t) {
    final v = int.tryParse(t);
    if (v == null) return;
    final b = _lim[id]!.$2;
    setState(() {
      if (id == 'r') {
        _setR(math.min(v, b));
      } else if (id == 'bw') {
        _bw = math.min(v, b);
      } else {
        _op = math.min(v, b);
      }
    });
  }

  void _blur(String id) {
    if (id == 'bg' || id == 'bc') {
      final c = _c[id]!;
      if (_okHex(c.text)) c.text = _norm(c.text);
    } else {
      _setN(id, _cur(id));
    }
  }

  void _hex(String id) {
    final t = _c[id]!.text;
    if (_okHex(t)) {
      setState(() => id == 'bg' ? _bgSw = _hexColor(t) : _bcSw = _hexColor(t));
    } else {
      setState(() {});
    }
  }

  Future<void> _pick(String id) async {
    final pick = widget.pickColor;
    if (pick == null) {
      _f[id]!.requestFocus();
      return;
    }
    final c = await pick(id == 'bg' ? _bgSw : _bcSw);
    if (c == null || !mounted) return;
    _c[id]!.text = _colorHex(c);
    _hex(id);
  }

  void _open(String id) {
    if (_menu == id) return _close();
    final box = _keys[id]!.currentContext?.findRenderObject() as RenderBox?;
    setState(() {
      _menu = id;
      _menuW = math.max(box?.size.width ?? 0, 140);
    });
    _oc.show();
  }

  void _close() {
    if (_menu == null) return;
    _oc.hide();
    if (mounted) setState(() => _menu = null);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final hi = p.blue;
    final fl = _mix(p.ink, p.card, .05);
    final base = DefaultTextStyle.of(context).style.merge(TextStyle(fontSize: 15, height: 1.5, color: p.ink));
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: LayoutBuilder(builder: (context, c) {
          final narrow = c.maxWidth <= 340;
          final bgBad = !_okHex(_c['bg']!.text), bcBad = !_okHex(_c['bc']!.text);

          Widget label(String t, {String? drag, bool top = false}) {
            Widget w = Padding(
              padding: EdgeInsets.only(top: narrow ? 6 : (top ? 10 : 0)),
              child: Text(t, style: TextStyle(fontSize: narrow ? 13 : 14, height: 1.25, color: p.mut)),
            );
            if (drag != null) {
              var v0 = 0, dx = 0.0;
              w = MouseRegion(
                cursor: SystemMouseCursors.resizeLeftRight,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragStart: (_) {
                    v0 = _cur(drag);
                    dx = 0;
                  },
                  onHorizontalDragUpdate: (d) {
                    dx += d.delta.dx;
                    _setN(drag, v0 + dx / 4);
                  },
                  child: w,
                ),
              );
            }
            return w;
          }

          Widget field({required Widget child, bool bad = false, bool focus = false, EdgeInsets pad = const EdgeInsets.fromLTRB(12, 0, 6, 0)}) => AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                height: 40,
                padding: pad,
                decoration: BoxDecoration(
                  color: fl,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: bad ? p.bad : (focus ? hi : p.line)),
                ),
                child: child,
              );

          Widget input(String id, {bool bad = false, List<TextInputFormatter> fmt = const [], int? max}) => TextField(
                controller: _c[id],
                focusNode: _f[id],
                maxLines: 1,
                inputFormatters: fmt,
                keyboardType: id == 'bg' || id == 'bc' ? TextInputType.text : TextInputType.number,
                autocorrect: false,
                enableSuggestions: false,
                cursorColor: p.ink,
                cursorHeight: 18,
                style: base.merge(TextStyle(fontSize: 15, fontWeight: FontWeight.w500, height: 1.2, color: bad ? p.bad : p.ink, fontFeatures: const [FontFeature.tabularFigures()])),
                decoration: const InputDecoration.collapsed(hintText: ''),
                onChanged: (t) => id == 'bg' || id == 'bc' ? _hex(id) : _typed(id, t),
              );

          Widget unit(String t, {String? menu}) {
            final txt = TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, height: 1.2, letterSpacing: .5, color: p.mut);
            if (menu == null) {
              return Container(height: 28, padding: const EdgeInsets.symmetric(horizontal: 6), alignment: Alignment.center, child: Text(t, style: txt));
            }
            return TapRegion(
              groupId: this,
              child: CompositedTransformTarget(
                link: _links[menu]!,
                child: _Hover(
                  key: _keys[menu],
                  onTap: () => _open(menu),
                  builder: (h) => Container(
                    height: 28,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(7), color: h ? p.ink.withValues(alpha: .08) : null),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(t, style: txt.copyWith(color: h ? p.ink : p.mut)),
                      const SizedBox(width: 3),
                      _Ico(_dn, size: 14, color: h ? p.ink : p.mut),
                    ]),
                  ),
                ),
              ),
            );
          }

          Widget numF(String id, {bool menu = false}) => Focus(
                canRequestFocus: false,
                skipTraversal: true,
                onKeyEvent: (_, e) {
                  if (e is KeyUpEvent) return KeyEventResult.ignored;
                  final up = e.logicalKey == LogicalKeyboardKey.arrowUp, dn = e.logicalKey == LogicalKeyboardKey.arrowDown;
                  if (!up && !dn) return KeyEventResult.ignored;
                  final step = HardwareKeyboard.instance.isShiftPressed ? 10 : 1;
                  _setN(id, _cur(id) + (up ? step : -step));
                  return KeyEventResult.handled;
                },
                child: field(
                  focus: _f[id]!.hasFocus,
                  child: Row(children: [
                    Expanded(child: input(id, fmt: [FilteringTextInputFormatter.digitsOnly])),
                    unit(_unit[id]!, menu: menu ? id : null),
                  ]),
                ),
              );

          Widget color(String id, bool bad) => Row(children: [
                _Hover(
                  onTap: () => _pick(id),
                  builder: (_) => Container(
                    width: 40,
                    height: 40,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: fl, borderRadius: BorderRadius.circular(10), border: Border.all(color: p.line)),
                    child: Container(
                      decoration: BoxDecoration(
                        color: id == 'bg' ? _bgSw : _bcSw,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: p.ink.withValues(alpha: .14)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: field(
                    bad: bad,
                    focus: _f[id]!.hasFocus,
                    child: Row(children: [
                      Expanded(
                        child: input(id, bad: bad, fmt: [
                          FilteringTextInputFormatter.allow(RegExp('[#0-9a-fA-F]')),
                          LengthLimitingTextInputFormatter(7),
                          TextInputFormatter.withFunction((o, n) => n.copyWith(text: n.text.toUpperCase())),
                        ]),
                      ),
                      unit('HEX'),
                    ]),
                  ),
                ),
              ]);

          final stName = _styles.firstWhere((s) => s.$1 == _st).$2;
          final select = TapRegion(
            groupId: this,
            child: CompositedTransformTarget(
              link: _links['st']!,
              child: _Hover(
                key: _keys['st'],
                onTap: () => _open('st'),
                builder: (_) => field(
                  pad: const EdgeInsets.fromLTRB(12, 0, 10, 0),
                  child: Row(children: [
                    _Line(_st, p.ink),
                    const SizedBox(width: 10),
                    Expanded(child: Text(stName, softWrap: false, overflow: TextOverflow.fade, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, height: 1.2))),
                    _Ico(_dn, size: 16, color: p.mut),
                  ]),
                ),
              ),
            ),
          );

          final corners = _Corners(
            r: _r,
            lk: _lkd,
            sel: _sel,
            fl: fl,
            hi: hi,
            onHandle: (i) {
              setState(() {
                _lkd = false;
                _sel = i;
                _c['r']!.text = '${_curR()}';
              });
              _f['r']!.requestFocus();
            },
            onLock: () => setState(() {
              _lkd = !_lkd;
              if (_lkd) _r = List.filled(4, _r[_sel]);
              _c['r']!.text = '${_curR()}';
            }),
          );

          final err = Padding(
            padding: const EdgeInsets.only(top: 0),
            child: Text('Нужно 6 знаков: 0–9 и A–F', style: TextStyle(fontSize: 12, height: 1.3, color: p.bad)),
          );

          // строки сетки: подпись, поле (подпись null — только поле во второй колонке)
          final rows = <(Widget?, Widget, double)>[
            (label('Фон'), color('bg', bgBad), 10),
            if (bgBad) (null, err, 10 - 4),
            (label('Толщина рамки', drag: 'bw'), numF('bw', menu: true), 10),
            (label('Стиль рамки'), select, 10),
            (label('Цвет рамки'), color('bc', bcBad), 10),
            (label('Скругление', top: true), corners, 10),
            (null, numF('r', menu: true), 10),
            (label('Прозрачность', drag: 'op'), numF('op'), 10),
          ];
          final body = <Widget>[];
          for (var i = 0; i < rows.length; i++) {
            final (l, f, gap) = rows[i];
            if (narrow) {
              if (l != null) {
                if (body.isNotEmpty) body.add(const SizedBox(height: 6));
                body.add(l);
              }
              if (body.isNotEmpty) body.add(SizedBox(height: identical(f, err) ? 2 : 6));
              body.add(f);
            } else {
              if (i > 0) body.add(SizedBox(height: gap));
              body.add(Row(crossAxisAlignment: identical(f, corners) ? CrossAxisAlignment.start : CrossAxisAlignment.center, children: [
                SizedBox(width: 112, child: l),
                const SizedBox(width: 12),
                Expanded(child: f),
              ]));
            }
          }

          final head = GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() {
              _shut = !_shut;
              if (_shut) _close();
            }),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Semantics(
                button: true,
                expanded: !_shut,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(18, 16, 18, _shut ? 16 : 12),
                  child: Row(children: [
                    AnimatedRotation(turns: _shut ? -.25 : 0, duration: const Duration(milliseconds: 200), child: _Ico(_dn, size: 16, color: p.mut)),
                    const SizedBox(width: 8),
                    const Expanded(child: Text('Оформление', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, height: 1.21))),
                  ]),
                ),
              ),
            ),
          );

          return OverlayPortal(
            controller: _oc,
            overlayChildBuilder: (_) => _menuView(p, hi),
            child: DefaultTextStyle(
              style: base,
              child: Container(
                decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: p.line)),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  head,
                  if (!_shut)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 2, 18, 18),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: body),
                    ),
                ]),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _menuView(Pal p, Color hi) {
    final id = _menu;
    if (id == null) return const SizedBox.shrink();
    final items = id == 'st'
        ? _styles
        : id == 'bw'
            ? const [('PX', 'PX'), ('EM', 'EM')]
            : const [('PX', 'PX'), ('%', '%')];
    final cur = id == 'st' ? _st : _unit[id]!;
    return Align(
      alignment: Alignment.topLeft,
      child: CompositedTransformFollower(
        link: _links[id]!,
        showWhenUnlinked: false,
        targetAnchor: Alignment.bottomRight,
        followerAnchor: Alignment.topRight,
        offset: const Offset(0, 4),
        child: TapRegion(
          groupId: this,
          onTapOutside: (_) => _close(),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            builder: (_, v, ch) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, -4 * (1 - v)), child: ch)),
            child: DefaultTextStyle(
              style: DefaultTextStyle.of(context).style.merge(TextStyle(fontSize: 14, fontWeight: FontWeight.w500, height: 1.2, color: p.ink)),
              child: Container(
                constraints: BoxConstraints(minWidth: _menuW),
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: p.card2,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.line),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .4), blurRadius: 32, offset: const Offset(0, 12))],
                ),
                child: IntrinsicWidth(
                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    for (var i = 0; i < items.length; i++) ...[
                      if (i > 0) const SizedBox(height: 2),
                      _Hover(
                        onTap: () {
                          setState(() => id == 'st' ? _st = items[i].$1 : _unit[id] = items[i].$1);
                          _close();
                        },
                        builder: (h) {
                          final on = items[i].$1 == cur;
                          return Container(
                            height: 34,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: h ? p.ink.withValues(alpha: .07) : null),
                            child: Row(children: [
                              if (id == 'st') ...[_Line(items[i].$1, p.ink), const SizedBox(width: 10)],
                              Text(items[i].$2, softWrap: false, style: TextStyle(color: on ? hi : p.ink)),
                              const Spacer(),
                              if (on) ...[const SizedBox(width: 16), _Ico(_okI, size: 15, color: hi)],
                            ]),
                          );
                        },
                      ),
                    ],
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Образец линии 26 px, толщина 2: сплошная, пунктир, точки; «Нет» — бледная сплошная.
class _Line extends StatelessWidget {
  const _Line(this.style, this.color);
  final String style;
  final Color color;
  @override
  Widget build(BuildContext context) => Opacity(
        opacity: style == 'none' ? .25 : 1,
        child: CustomPaint(size: const Size(26, 2), painter: _LinePaint(style, color)),
      );
}

class _LinePaint extends CustomPainter {
  _LinePaint(this.style, this.color);
  final String style;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final pt = Paint()..color = color;
    final (dash, gap) = switch (style) { 'dash' => (6.0, 4.0), 'dot' => (2.0, 2.0), _ => (size.width, 0.0) };
    for (var x = 0.0; x < size.width - .01; x += dash + gap) {
      canvas.drawRect(Rect.fromLTWH(x, 0, math.min(dash, size.width - x), 2), pt);
    }
  }

  @override
  bool shouldRepaint(_LinePaint o) => o.style != style || o.color != color;
}

// Редактор скругления: рамка-образец, метки углов, четыре ручки с числами и замок в центре.
class _Corners extends StatelessWidget {
  const _Corners({required this.r, required this.lk, required this.sel, required this.fl, required this.hi, required this.onHandle, required this.onLock});
  final List<int> r;
  final bool lk;
  final int sel;
  final Color fl, hi;
  final ValueChanged<int> onHandle;
  final VoidCallback onLock;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    double cl(int v) => math.min(v, 36).toDouble();
    const dur = Duration(milliseconds: 200);
    return Container(
      height: 132,
      decoration: BoxDecoration(color: fl, borderRadius: BorderRadius.circular(12), border: Border.all(color: p.line)),
      child: LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth, h = c.maxHeight;
        return Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            left: 12,
            top: 12,
            right: 12,
            bottom: 12,
            child: AnimatedContainer(
              duration: dur,
              decoration: BoxDecoration(
                border: Border.all(color: p.ink.withValues(alpha: .16)),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(cl(r[0])),
                  topRight: Radius.circular(cl(r[1])),
                  bottomLeft: Radius.circular(cl(r[2])),
                  bottomRight: Radius.circular(cl(r[3])),
                ),
              ),
            ),
          ),
          for (var i = 0; i < 4; i++)
            Positioned(
              left: i.isEven ? 12 : null,
              right: i.isOdd ? 12 : null,
              top: i < 2 ? 12 : null,
              bottom: i >= 2 ? 12 : null,
              width: 62,
              height: 40,
              child: IgnorePointer(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: cl(r[i])),
                  duration: dur,
                  builder: (_, rad, __) => AnimatedOpacity(
                    duration: const Duration(milliseconds: 150),
                    opacity: lk || i == sel ? 1 : .45,
                    child: CustomPaint(painter: _MarkPaint(i, rad, lk || i == sel ? hi : p.mut)),
                  ),
                ),
              ),
            ),
          for (var i = 0; i < 4; i++)
            Positioned(
              left: (i.isEven ? 36 : w - 36) - 14,
              top: (i < 2 ? 36 : h - 36) - 14,
              width: 28,
              height: 28,
              child: _Handle(
                on: lk,
                sel: !lk && i == sel,
                left: i.isEven,
                label: lk ? '' : '${r[i]}',
                fl: fl,
                hi: hi,
                onTap: () => onHandle(i),
              ),
            ),
          Positioned(
            left: w / 2 - 18,
            top: h / 2 - 18,
            width: 36,
            height: 36,
            child: Tooltip(
              message: lk ? 'Углы вместе: нажмите, чтобы задать каждый отдельно' : 'Углы по отдельности: нажмите, чтобы связать',
              child: _Hover(
                onTap: onLock,
                builder: (hv) => Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: hv ? p.ink.withValues(alpha: .07) : null),
                  child: _Ico(lk ? _lk : _ul, size: 20, color: lk ? hi : p.mut),
                ),
              ),
            ),
          ),
        ]);
      }),
    );
  }
}

// Метка угла: две стороны рамки толщиной 2 со скруглением угла, как border в CSS.
class _MarkPaint extends CustomPainter {
  _MarkPaint(this.i, this.r, this.color);
  final int i;
  final double r;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    // рисуем как верхний левый, остальные — отражением
    if (i.isOdd) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    if (i >= 2) {
      canvas.translate(0, size.height);
      canvas.scale(1, -1);
    }
    final rr = math.max(0.0, r - 1);
    final path = Path()..moveTo(1, size.height);
    if (rr > 0) {
      path
        ..lineTo(1, 1 + rr)
        ..arcToPoint(Offset(1 + rr, 1), radius: Radius.circular(rr));
    } else {
      path.lineTo(1, 1);
    }
    path.lineTo(size.width, 1);
    canvas.drawPath(path, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 2..strokeCap = StrokeCap.butt);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MarkPaint o) => o.r != r || o.color != color || o.i != i;
}

class _Handle extends StatelessWidget {
  const _Handle({required this.on, required this.sel, required this.left, required this.label, required this.fl, required this.hi, required this.onTap});
  final bool on, sel, left;
  final String label;
  final Color fl, hi;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return _Hover(
      onTap: onTap,
      builder: (h) => Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 18,
          height: 18,
          decoration: BoxDecoration(shape: BoxShape.circle, color: fl, border: Border.all(color: on || sel || h ? hi : p.mut, width: 3)),
          alignment: Alignment.center,
          child: sel ? Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: hi)) : null,
        ),
        if (label.isNotEmpty)
          Positioned(
            left: left ? 30 : null,
            right: left ? null : 30,
            child: Text(label,
                softWrap: false,
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, height: 1.2, color: sel ? hi : p.mut, fontFeatures: const [FontFeature.tabularFigures()])),
          ),
      ]),
    );
  }
}

class _Hover extends StatefulWidget {
  const _Hover({super.key, required this.builder, required this.onTap});
  final Widget Function(bool hover) builder;
  final VoidCallback onTap;
  @override
  State<_Hover> createState() => _HoverState();
}

class _HoverState extends State<_Hover> {
  bool _h = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _h = true),
        onExit: (_) => setState(() => _h = false),
        child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: widget.onTap, child: widget.builder(_h)),
      );
}

// ---- Линейные значки: тот же SVG, что и в веб-версии (viewBox 24) ----
class _Ico extends StatelessWidget {
  const _Ico(this.svg, {this.size = 18, this.color, this.stroke = 1.8, this.box = 24, this.fill = .22, this.solid = false});
  final String svg;
  final double size, stroke, box, fill;
  final Color? color;
  final bool solid;
  @override
  Widget build(BuildContext context) => CustomPaint(
      size: Size.square(size),
      painter: _IcoPaint(svg, color ?? DefaultTextStyle.of(context).style.color ?? context.pal.ink, stroke, box, fill, solid));
}

class _IcoPaint extends CustomPainter {
  _IcoPaint(this.svg, this.color, this.stroke, this.box, this.fill, this.solid);
  final String svg;
  final Color color;
  final double stroke, box, fill;
  final bool solid;
  static final _cache = <String, List<(Path, String, double?)>>{};
  @override
  void paint(Canvas canvas, Size size) {
    final els = _cache.putIfAbsent(svg, () => _parseSvg(svg));
    canvas.save();
    canvas.scale(size.width / box, size.height / box);
    for (final (p, kind0, w) in els) {
      final kind = solid && kind0 == 'stroke' ? 'both' : kind0;
      final paint = Paint()..color = color..isAntiAlias = true;
      if (kind == 'fill' || kind == 'both') {
        canvas.drawPath(p, Paint()..color = color..style = PaintingStyle.fill);
      }
      if (kind == 'fill') {
      } else if (kind == 'soft') {
        canvas.drawPath(p, paint..style = PaintingStyle.fill..color = color.withValues(alpha: fill));
      } else if ((w ?? stroke) > 0) {
        canvas.drawPath(p, paint..style = PaintingStyle.stroke..strokeWidth = w ?? stroke..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
      }
    }
    canvas.restore();
  }
  @override
  bool shouldRepaint(_IcoPaint o) => o.svg != svg || o.color != color || o.stroke != stroke || o.solid != solid;
}

List<(Path, String, double?)> _parseSvg(String s) {
  final out = <(Path, String, double?)>[];
  for (final m in RegExp(r'<(path|circle|rect|line|polyline|polygon|ellipse)\b([^>]*?)/?>').allMatches(s)) {
    final a = <String, String>{for (final x in RegExp(r'([\w-]+)="([^"]*)"').allMatches(m.group(2)!)) x.group(1)!: x.group(2)!};
    double n(String k, [double d = 0]) => double.tryParse(a[k] ?? '') ?? d;
    Path p;
    switch (m.group(1)) {
      case 'path':
        p = _svgPath(a['d'] ?? '');
      case 'circle':
        p = Path()..addOval(Rect.fromCircle(center: Offset(n('cx'), n('cy')), radius: n('r')));
      case 'ellipse':
        p = Path()..addOval(Rect.fromCenter(center: Offset(n('cx'), n('cy')), width: n('rx') * 2, height: n('ry') * 2));
      case 'rect':
        final r = n('rx', n('ry'));
        p = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(n('x'), n('y'), n('width'), n('height')), Radius.circular(r)));
      case 'line':
        p = Path()..moveTo(n('x1'), n('y1'))..lineTo(n('x2'), n('y2'));
      default:
        final pts = RegExp(r'-?\d*\.?\d+').allMatches(a['points'] ?? '').map((x) => double.parse(x.group(0)!)).toList();
        p = Path();
        for (var i = 0; i + 1 < pts.length; i += 2) {
          i == 0 ? p.moveTo(pts[i], pts[i + 1]) : p.lineTo(pts[i], pts[i + 1]);
        }
        if (m.group(1) == 'polygon') p.close();
    }
    final cls = a['class'] ?? '', fillA = a['fill'] ?? '';
    final cl = cls.split(' ');
    final sw = double.tryParse(a['stroke-width'] ?? '');
    if (fillA == 'currentColor' || cl.contains('fi')) {
      out.add((p, 'both', sw));
    } else if (cl.contains('f')) {
      out.add((p, 'soft', null));
      out.add((p, 'stroke', sw));
    } else {
      out.add((p, 'stroke', sw));
    }
  }
  return out;
}

Path _svgPath(String d) {
  final path = Path();
  var i = 0;
  String cmd = 'M';
  var cur = Offset.zero, start = Offset.zero, ctrl = Offset.zero;
  bool isCmd() => i < d.length && RegExp(r'[A-Za-z]').hasMatch(d[i]);
  void skip() {
    while (i < d.length && (d[i] == ' ' || d[i] == ',' || d[i] == '\n' || d[i] == '\t')) {
      i++;
    }
  }
  double n() {
    skip();
    final m = RegExp(r'[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?').matchAsPrefix(d, i);
    if (m == null) {
      i = d.length;
      return 0;
    }
    i = m.end;
    return double.parse(m.group(0)!);
  }
  bool flag() {
    skip();
    final c = d[i++];
    return c == '1';
  }
  while (true) {
    skip();
    if (i >= d.length) break;
    if (isCmd()) cmd = d[i++];
    final rel = cmd == cmd.toLowerCase();
    final base = rel ? cur : Offset.zero;
    final u = cmd.toUpperCase();
    var nc = cur;
    switch (u) {
      case 'M':
        cur = base + Offset(n(), n());
        start = cur;
        path.moveTo(cur.dx, cur.dy);
        cmd = rel ? 'l' : 'L';
        ctrl = cur;
        continue;
      case 'L':
        cur = base + Offset(n(), n());
        path.lineTo(cur.dx, cur.dy);
      case 'H':
        cur = Offset((rel ? cur.dx : 0) + n(), cur.dy);
        path.lineTo(cur.dx, cur.dy);
      case 'V':
        cur = Offset(cur.dx, (rel ? cur.dy : 0) + n());
        path.lineTo(cur.dx, cur.dy);
      case 'C':
        final a = base + Offset(n(), n()), b = base + Offset(n(), n()), e = base + Offset(n(), n());
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, e.dx, e.dy);
        ctrl = b;
        cur = e;
        continue;
      case 'S':
        final a = cur * 2 - ctrl, b = base + Offset(n(), n()), e = base + Offset(n(), n());
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, e.dx, e.dy);
        ctrl = b;
        cur = e;
        continue;
      case 'Q':
        final a = base + Offset(n(), n()), e = base + Offset(n(), n());
        path.quadraticBezierTo(a.dx, a.dy, e.dx, e.dy);
        ctrl = a;
        cur = e;
        continue;
      case 'T':
        final a = cur * 2 - ctrl, e = base + Offset(n(), n());
        path.quadraticBezierTo(a.dx, a.dy, e.dx, e.dy);
        ctrl = a;
        cur = e;
        continue;
      case 'A':
        final rx = n(), ry = n(), rot = n(), large = flag(), sweep = flag();
        final e = base + Offset(n(), n());
        path.arcToPoint(e, radius: Radius.elliptical(rx, ry), rotation: rot, largeArc: large, clockwise: sweep);
        cur = e;
      case 'Z':
        path.close();
        cur = start;
      default:
        i++;
    }
    nc = cur;
    ctrl = nc;
  }
  return path;
}
