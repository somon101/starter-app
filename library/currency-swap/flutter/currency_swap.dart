// Обмен: вкладки «Обмен / Перевод / Купить», сумма и монета сверху, результат снизу, кнопка-стрелка меняет их местами. Нужен tokens.dart.
// Монета выбирается из списка, длинная сумма уменьшает шрифт, пока не влезет. Не хватает средств — сумма красная, кнопка недоступна.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'tokens.dart';

enum SwapState { ok, low, calc, empty }

enum _Mode { swap, send, buy }

class _Tk {
  const _Tk(this.tone, this.price, this.bal, this.letter);
  final Color Function(Pal) tone;
  final double price, bal;
  final String letter;
}

final _tk = <String, _Tk>{
  'ETH': _Tk((p) => p.indigo, 3840.92, 52.32, 'E'),
  'AAVE': _Tk((p) => p.plan, 259, 3.1, 'A'),
  'USDT': _Tk((p) => p.ok, 1, 1200, 'T'),
  'BTC': _Tk((p) => p.orange, 97040, 0.42, 'B'),
};

String _nf(double n, [int d = 2]) {
  final s = n.abs().toStringAsFixed(d);
  final parts = s.split('.');
  final ip = parts[0];
  final b = StringBuffer();
  for (var i = 0; i < ip.length; i++) {
    if (i > 0 && (ip.length - i) % 3 == 0) b.write(' ');
    b.write(ip[i]);
  }
  return '${n < 0 ? '-' : ''}$b${d > 0 ? ',${parts[1]}' : ''}';
}

class CurrencySwap extends StatefulWidget {
  const CurrencySwap({super.key, this.state = SwapState.ok});
  final SwapState state;
  @override
  State<CurrencySwap> createState() => _CurrencySwapState();
}

class _CurrencySwapState extends State<CurrencySwap> {
  static const _dn = '<path d="M6 9l6 6 6-6"/>';
  static const _m = {
    _Mode.swap: ['Обмен', 'Отдаёте', 'Получаете', 'Обменять'],
    _Mode.send: ['Перевод', 'Сумма', 'Получатель', 'Отправить'],
    _Mode.buy: ['Купить', 'Платите', 'Получаете', 'Купить'],
  };
  String _a = 'ETH', _b = 'AAVE';
  _Mode _mode = _Mode.swap;
  late bool _calc;
  bool _turn = false;
  int _tick = 0;
  late final TextEditingController _am = TextEditingController();
  final _to = TextEditingController();
  final _oc = OverlayPortalController();
  final _la = LayerLink(), _lb = LayerLink(), _lm = LayerLink();
  String? _menu;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _calc = widget.state == SwapState.calc;
    _am.text = switch (widget.state) { SwapState.low => '60', SwapState.empty => '', _ => '10' };
  }

  @override
  void didUpdateWidget(CurrencySwap o) {
    super.didUpdateWidget(o);
    if (o.state != widget.state) setState(_reset);
  }

  @override
  void dispose() {
    _am.dispose();
    _to.dispose();
    super.dispose();
  }

  void _recalc() {
    final t = ++_tick;
    setState(() => _calc = true);
    Future.delayed(const Duration(milliseconds: 650), () {
      if (mounted && t == _tick) setState(() => _calc = false);
    });
  }

  double get _v => double.tryParse(_am.text.replaceAll(',', '.')) ?? 0;

  void _open(String side) {
    if (_menu != null) {
      _close();
      return;
    }
    setState(() => _menu = side);
    _oc.show();
  }

  void _close() {
    _oc.hide();
    if (mounted) setState(() => _menu = null);
  }

  void _pick(String t) {
    final side = _menu!;
    if (side == 'a') {
      if (_b == t) _b = _a;
      _a = t;
    } else {
      if (_a == t) _a = _b;
      _b = t;
    }
    _close();
    _recalc();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final m = _m[_mode]!;
    final buy = _mode == _Mode.buy, send = _mode == _Mode.send;
    final aPrice = buy ? 1.0 : _tk[_a]!.price, aBal = buy ? double.infinity : _tk[_a]!.bal;
    final bk = _tk[_b]!;
    final v = _v;
    final ov = buy ? v / bk.price * .99 : v * aPrice / bk.price * .996;
    final low = v > aBal, noTo = send && _to.text.trim().isEmpty;
    final calcNow = _calc && !send;
    final dis = v == 0 || low || calcNow || noTo;
    final btn = calcNow ? 'Считаем курс…' : v == 0 ? 'Введите сумму' : low ? 'Недостаточно $_a' : noTo ? 'Укажите получателя' : m[3];
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: LayoutBuilder(builder: (context, box) {
          final w = box.maxWidth, small = w <= 330, tiny = w <= 260;
          final big = small ? 28.0 : 34.0;
          return OverlayPortal(
            controller: _oc,
            overlayChildBuilder: (_) => _menuView(p),
            child: Stack(clipBehavior: Clip.none, children: [Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (final e in _m.entries) ...[
                  if (e.key != _Mode.swap) const SizedBox(width: 4),
                  _Tab(label: e.value[0], on: e.key == _mode, pad: small ? 11 : 14, onTap: () {
                    _close();
                    setState(() => _mode = e.key);
                  }),
                ],
              ]),
              const SizedBox(height: 12),
              _box(p, small, m[1], [
                _amount(p, big, low, tiny),
                _chip(p, 'a', _la, disabled: buy),
              ], tiny, _Foot(left: '${_nf(v * aPrice)} \$', right: buy ? Text('Карта •• 4821', style: TextStyle(fontSize: 13, color: p.mut)) : _bal(p, aBal))),
              CompositedTransformTarget(link: _lm, child: const SizedBox(height: 6)),
              _box(p, small, m[2], [
                if (send) _recipient(p) else _out(p, big, calcNow, v == 0 ? '0' : _nf(ov, 3), tiny),
                if (!send) _chip(p, 'b', _lb),
              ], tiny, _Foot(left: send ? 'Кошелёк или имя пользователя' : _calc ? 'Считаем курс…' : '${_nf(ov * bk.price)} \$')),
              const SizedBox(height: 12),
              _GoBtn(label: btn, enabled: !dis),
              const SizedBox(height: 12),
              _rate(p, buy, send, aPrice, bk, v),
            ]),
              if (!send)
                Positioned(
                  left: 0,
                  top: 0,
                  child: CompositedTransformFollower(
                    link: _lm,
                    targetAnchor: Alignment.center,
                    followerAnchor: Alignment.center,
                    child: _Flip(turn: _turn, onTap: () {
                      setState(() {
                        final t = _a;
                        _a = _b;
                        _b = t;
                        _turn = !_turn;
                      });
                      _recalc();
                    }),
                  ),
                ),
            ]),
          );
        }),
      ),
    );
  }

  Widget _box(Pal p, bool small, String title, List<Widget> row, bool tiny, Widget foot) => Container(
        padding: small ? const EdgeInsets.fromLTRB(14, 14, 14, 12) : const EdgeInsets.fromLTRB(18, 16, 18, 14),
        decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: p.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(title, style: TextStyle(fontSize: 14, color: p.mut, height: 1.5)),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 46),
            child: tiny
                ? Wrap(runSpacing: 6, children: [for (final r in row) Padding(padding: const EdgeInsets.only(right: 10), child: r)])
                : Row(children: [Expanded(child: row[0]), if (row.length > 1) ...[const SizedBox(width: 10), row[1]]]),
          ),
          const SizedBox(height: 8),
          foot,
        ]),
      );

  Widget _amount(Pal p, double big, bool low, bool tiny) => LayoutBuilder(builder: (context, b) {
        final st = TextStyle(fontSize: big, fontWeight: FontWeight.w500, height: 1.15, letterSpacing: -.01 * big, color: low ? p.bad : p.ink, fontFeatures: const [FontFeature.tabularFigures()]);
        final fs = _fit(_am.text, st, b.maxWidth);
        final field = TextField(
          controller: _am,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [_AmountFormat()],
          onChanged: (_) => _recalc(),
          style: st.copyWith(fontSize: fs, letterSpacing: -.01 * fs),
          cursorColor: p.ink,
          decoration: InputDecoration.collapsed(hintText: '0', hintStyle: st.copyWith(color: p.mut, fontSize: fs)),
        );
        return tiny ? SizedBox(width: double.infinity, child: field) : field;
      });

  Widget _out(Pal p, double big, bool sk, String text, bool tiny) {
    if (sk) return Align(alignment: Alignment.centerLeft, child: _Sk(width: 150));
    return LayoutBuilder(builder: (context, b) {
      final st = TextStyle(fontSize: big, fontWeight: FontWeight.w500, height: 1.15, color: p.ink, fontFeatures: const [FontFeature.tabularFigures()]);
      final fs = _fit(text, st, b.maxWidth);
      return SizedBox(width: tiny ? double.infinity : null, child: Text(text, maxLines: 1, softWrap: false, style: st.copyWith(fontSize: fs, letterSpacing: -.01 * fs)));
    });
  }

  double _fit(String text, TextStyle st, double max) {
    var f = st.fontSize!;
    if (!max.isFinite) return f;
    while (f > 18) {
      final tp = TextPainter(text: TextSpan(text: text, style: st.copyWith(fontSize: f, letterSpacing: -.01 * f)), textDirection: TextDirection.ltr, maxLines: 1)..layout();
      if (tp.width <= max - 2) break;
      f -= 2;
    }
    return f;
  }

  Widget _recipient(Pal p) => _Recipient(controller: _to, onChanged: () => setState(() {}));

  Widget _bal(Pal p, double bal) => Row(mainAxisSize: MainAxisSize.min, children: [
        Text('${_nf(bal)} $_a', style: TextStyle(fontSize: 13, color: p.mut)),
        const SizedBox(width: 8),
        _Max(onTap: () {
          _am.text = _nf(bal).replaceAll(' ', '');
          _recalc();
        }),
      ]);

  Widget _chip(Pal p, String side, LayerLink link, {bool disabled = false}) {
    final t = side == 'a' && _mode == _Mode.buy ? 'USD' : side == 'a' ? _a : _b;
    final c = t == 'USD' ? p.ok : _tk[t]!.tone(p);
    final l = t == 'USD' ? '\$' : _tk[t]!.letter;
    return CompositedTransformTarget(
      link: link,
      child: TapRegion(
        groupId: this,
        child: MouseRegion(
          cursor: disabled ? SystemMouseCursors.basic : SystemMouseCursors.click,
          child: GestureDetector(
            onTap: disabled ? null : () => _open(side),
            child: Container(
              height: 42,
              padding: EdgeInsets.fromLTRB(5, 0, disabled ? 14 : 10, 0),
              decoration: BoxDecoration(color: p.bg, borderRadius: BorderRadius.circular(99), border: Border.all(color: p.line)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                _Coin(letter: l, color: c, size: 32, font: 14, gradient: true),
                const SizedBox(width: 8),
                Text(t, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: p.ink)),
                if (t != 'USD') ...[const SizedBox(width: 8), _Ico(_dn, size: 16, color: p.mut)],
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _menuView(Pal p) {
    if (_menu == null) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.topLeft,
      child: CompositedTransformFollower(
        link: _menu == 'a' ? _la : _lb,
        targetAnchor: Alignment.bottomRight,
        followerAnchor: Alignment.topRight,
        offset: const Offset(0, 6),
        child: TapRegion(
          groupId: this,
          onTapOutside: (_) => _close(),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            builder: (_, v, ch) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, -4 * (1 - v)), child: ch)),
            child: Container(
              constraints: const BoxConstraints(minWidth: 170),
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: p.card2,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.line),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .4), blurRadius: 32, offset: const Offset(0, 12))],
              ),
              child: IntrinsicWidth(
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (final e in _tk.entries) _MenuItem(name: e.key, tk: e.value, onTap: () => _pick(e.key), bal: _nf(e.value.bal)),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _rate(Pal p, bool buy, bool send, double aPrice, _Tk bk, double v) {
    final st = TextStyle(fontSize: 12, color: p.mut);
    final b = TextStyle(fontSize: 12, color: p.ink, fontWeight: FontWeight.w600);
    final items = <Widget>[];
    if (send) {
      items.add(Text.rich(TextSpan(text: 'Комиссия сети ', style: st, children: [TextSpan(text: '1,20 \$', style: b)])));
    } else {
      items.add(Text('1 $_b = ${buy ? '${_nf(bk.price)} \$' : '${_nf(bk.price / aPrice, 4)} $_a'}', style: st));
      if (!buy) items.add(Opacity(opacity: .7, child: Text('(${_nf(bk.price)} \$)', style: st)));
      items.add(Container(width: 1, height: 12, color: p.mut.withValues(alpha: p.mut.a * .5)));
      items.add(Tooltip(
          message: 'Комиссия сети и обмена',
          child: Text.rich(TextSpan(text: 'Комиссия ', style: st, children: [TextSpan(text: '${_nf(v > 0 ? (v * aPrice * .0002).clamp(.5, double.infinity) : 0)} \$', style: b)]))));
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 18),
      child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 10, runSpacing: 4, children: items),
    );
  }
}

class _AmountFormat extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) {
    var t = n.text.replaceAll(RegExp(r'[^0-9.,]'), '').replaceFirst('.', ',');
    final i = t.indexOf(',');
    if (i >= 0) t = t.substring(0, i + 1) + t.substring(i + 1).replaceAll(RegExp(r'[.,]'), '');
    return TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
  }
}

class _Foot extends StatelessWidget {
  const _Foot({required this.left, this.right});
  final String left;
  final Widget? right;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 24),
      child: Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 10, runSpacing: 4, children: [
        Text(left, style: TextStyle(fontSize: 13, color: p.mut)),
        if (right != null) right!,
      ]),
    );
  }
}

class _Tab extends StatefulWidget {
  const _Tab({required this.label, required this.on, required this.onTap, required this.pad});
  final String label;
  final bool on;
  final VoidCallback onTap;
  final double pad;
  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          height: 32,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: widget.pad),
          decoration: BoxDecoration(color: widget.on ? p.card2 : null, borderRadius: BorderRadius.circular(99)),
          child: Text(widget.label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: widget.on || _h ? p.ink : p.mut)),
        ),
      ),
    );
  }
}

class _Coin extends StatelessWidget {
  const _Coin({required this.letter, required this.color, required this.size, required this.font, this.gradient = false});
  final String letter;
  final Color color;
  final double size, font;
  final bool gradient;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: gradient ? null : color,
          gradient: gradient ? LinearGradient(begin: const Alignment(-.5, -1), end: const Alignment(.5, 1), colors: [Color.lerp(color, Colors.white, .25)!, color]) : null,
        ),
        child: Text(letter, style: TextStyle(fontSize: font, fontWeight: FontWeight.w700, color: Colors.white)),
      );
}

class _MenuItem extends StatefulWidget {
  const _MenuItem({required this.name, required this.tk, required this.onTap, required this.bal});
  final String name, bal;
  final _Tk tk;
  final VoidCallback onTap;
  @override
  State<_MenuItem> createState() => _MenuItemState();
}

class _MenuItemState extends State<_MenuItem> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          height: 40,
          margin: const EdgeInsets.only(bottom: 2),
          padding: const EdgeInsets.fromLTRB(6, 0, 10, 0),
          decoration: BoxDecoration(color: _h ? p.ink.withValues(alpha: .07) : null, borderRadius: BorderRadius.circular(10)),
          child: Row(children: [
            _Coin(letter: widget.tk.letter, color: widget.tk.tone(p), size: 28, font: 12),
            const SizedBox(width: 10),
            Text(widget.name, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink)),
            const Spacer(),
            const SizedBox(width: 10),
            Text(widget.bal, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: p.mut)),
          ]),
        ),
      ),
    );
  }
}

class _Max extends StatelessWidget {
  const _Max({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 22,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: p.ink.withValues(alpha: .1), borderRadius: BorderRadius.circular(6)),
          child: Text('Макс', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: p.ink)),
        ),
      ),
    );
  }
}

class _Flip extends StatelessWidget {
  const _Flip({required this.turn, required this.onTap});
  final bool turn;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Semantics(
      button: true,
      label: 'Поменять местами',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(shape: BoxShape.circle, color: p.card, border: Border.all(color: p.bg, width: 4)),
            alignment: Alignment.center,
            child: AnimatedRotation(turns: turn ? .5 : 0, duration: const Duration(milliseconds: 300), child: _Ico('<path d="M6 9l6 6 6-6"/>', size: 18, color: p.ink)),
          ),
        ),
      ),
    );
  }
}

class _GoBtn extends StatelessWidget {
  const _GoBtn({required this.label, required this.enabled});
  final String label;
  final bool enabled;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: enabled ? 1 : .4,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
        child: Container(
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: p.accent,
            borderRadius: BorderRadius.circular(99),
            boxShadow: enabled ? [BoxShadow(color: Colors.black.withValues(alpha: .22), blurRadius: 24, offset: const Offset(0, 8))] : null,
          ),
          child: Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: p.onAccent)),
        ),
      ),
    );
  }
}

class _Recipient extends StatefulWidget {
  const _Recipient({required this.controller, required this.onChanged});
  final TextEditingController controller;
  final VoidCallback onChanged;
  @override
  State<_Recipient> createState() => _RecipientState();
}

class _RecipientState extends State<_Recipient> {
  final _f = FocusNode();
  @override
  void initState() {
    super.initState();
    _f.addListener(() => setState(() {}));
  }
  @override
  void dispose() {
    _f.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(12), border: Border.all(color: _f.hasFocus ? p.blue : p.line)),
      child: TextField(
        controller: widget.controller,
        focusNode: _f,
        onChanged: (_) => widget.onChanged(),
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: p.ink),
        cursorColor: p.ink,
        decoration: InputDecoration.collapsed(hintText: 'Адрес или имя', hintStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: p.mut)),
      ),
    );
  }
}

class _Sk extends StatefulWidget {
  const _Sk({required this.width});
  final double width;
  @override
  State<_Sk> createState() => _SkState();
}

class _SkState extends State<_Sk> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))..repeat();
  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final hi = Color.lerp(p.card2, p.ink, .12)!;
    return AnimatedBuilder(
      animation: _a,
      builder: (_, __) {
        final x = -1.5 + _a.value * 4;
        return Container(
          width: widget.width,
          height: 34,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: LinearGradient(begin: Alignment(x - 1, 0), end: Alignment(x + 1, 0), colors: [p.card2, p.card2, hi, p.card2, p.card2], stops: const [0, .4, .5, .6, 1]),
          ),
        );
      },
    );
  }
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
