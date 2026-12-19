// Окно с выпадающим списком: строка выбора, пояснение, блок «Аккаунт:» со ссылкой, «Готово».
// Нажатие на кнопку выбора открывает список поверх: выбранный пункт встаёт ровно на кнопку, у него галочка.
// Наведение и стрелки двигают подсветку, нажатие или Enter выбирает, Esc или нажатие мимо закрывает.
// Нужны tokens.dart, icons.dart, sounds.dart.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'tokens.dart';
import 'icons.dart';
import 'sounds.dart';

const _items = ['Выключено', 'Бета 26 для разработчиков', 'Бета 27 для разработчиков', 'Бета 27 для тестировщиков', 'Бета 26 для тестировщиков', 'Бета 26 для всех'];

class SelectDialog extends StatefulWidget {
  const SelectDialog({super.key, this.items = _items, this.sel = 2, this.label = 'Бета-обновления',
      this.hint = 'Получать бета-версии, чтобы пробовать новое до выхода. Бета-версии могут работать нестабильно.',
      this.account = 'Аккаунт:', this.link = 'Использовать другой аккаунт для бета-обновлений…', this.done = 'Готово',
      this.open = false, this.onChange, this.onDone, this.onLink});
  final List<String> items;
  final int sel;
  final String label, hint, account, link, done;
  final bool open;
  final void Function(int i, String v)? onChange;
  final void Function(int i)? onDone;
  final VoidCallback? onLink;
  @override
  State<SelectDialog> createState() => _SelectDialogState();
}

class _SelectDialogState extends State<SelectDialog> with SingleTickerProviderStateMixin {
  late int sel = widget.sel, hl = widget.sel;
  final btn = GlobalKey();
  final portal = OverlayPortalController();
  final focus = FocusNode();
  late final AnimationController fade = AnimationController(vsync: this, duration: const Duration(milliseconds: 120), reverseDuration: const Duration(milliseconds: 180));
  bool open = false;

  @override
  void initState() {
    super.initState();
    if (widget.open) WidgetsBinding.instance.addPostFrameCallback((_) => setOpen(true));
  }

  @override
  void dispose() {
    fade.dispose();
    focus.dispose();
    super.dispose();
  }

  void setOpen(bool v) {
    if (v == open || !mounted) return;
    setState(() => open = v);
    if (v) {
      hl = sel;
      portal.show();
      fade.forward(from: 0);
      focus.requestFocus();
    } else {
      fade.reverse().whenComplete(() { if (!open) portal.hide(); });
    }
  }

  void pick(int i) {
    setState(() { sel = i; hl = i; });
    SSound.play('tick');
    setOpen(false);
    widget.onChange?.call(i, widget.items[i]);
  }

  KeyEventResult key(FocusNode _, KeyEvent e) {
    if (!open || e is KeyUpEvent) return KeyEventResult.ignored;
    final n = widget.items.length;
    if (e.logicalKey == LogicalKeyboardKey.escape) { setOpen(false); return KeyEventResult.handled; }
    if (e.logicalKey == LogicalKeyboardKey.arrowDown) { setState(() => hl = (hl + 1) % n); return KeyEventResult.handled; }
    if (e.logicalKey == LogicalKeyboardKey.arrowUp) { setState(() => hl = (hl - 1 + n) % n); return KeyEventResult.handled; }
    if (e.logicalKey == LogicalKeyboardKey.enter || e.logicalKey == LogicalKeyboardKey.space) { pick(hl); return KeyEventResult.handled; }
    return KeyEventResult.ignored;
  }

  Widget menu(BuildContext context) {
    final p = context.pal;
    final box = btn.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached) return const SizedBox.shrink();
    final r = box.localToGlobal(Offset.zero) & box.size;
    return Positioned.fill(child: Stack(children: [
      Positioned.fill(child: GestureDetector(behavior: HitTestBehavior.translucent, onTapDown: (_) => setOpen(false))),
      CustomSingleChildLayout(
        delegate: _MenuPos(r, sel),
        child: FadeTransition(
          opacity: fade,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: r.width + 10, maxWidth: MediaQuery.sizeOf(context).width - 16),
            child: IntrinsicWidth(
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: p.updMenu, border: Border.all(color: p.updMenuLine), borderRadius: BorderRadius.circular(8),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .4), blurRadius: 30, offset: const Offset(0, 10))]),
                child: Material(
                  type: MaterialType.transparency,
                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    for (var i = 0; i < widget.items.length; i++)
                      MouseRegion(
                        onEnter: (_) { if (hl != i) setState(() => hl = i); },
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => pick(i),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 22),
                            padding: const EdgeInsets.fromLTRB(18, 3, 16, 3),
                            decoration: BoxDecoration(color: i == hl ? p.updHl : null, borderRadius: BorderRadius.circular(5)),
                            child: Stack(clipBehavior: Clip.none, children: [
                              if (i == sel) Positioned(left: -14, top: 2, child: SIcon(SIcons.check, size: 12, color: i == hl ? p.updOnHl : p.updInk)),
                              Text(widget.items[i], style: TextStyle(color: i == hl ? p.updOnHl : p.updInk, fontSize: 13, height: 16 / 13)),
                            ]),
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    ]));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final t13 = TextStyle(color: p.updInk, fontSize: 13, height: 16 / 13);
    Widget group(List<Widget> rows) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 9),
          decoration: BoxDecoration(color: p.updGroup, borderRadius: BorderRadius.circular(6)),
          child: Column(children: [
            for (var i = 0; i < rows.length; i++)
              Container(
                constraints: const BoxConstraints(minHeight: 34),
                padding: const EdgeInsets.symmetric(vertical: 6),
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(border: i > 0 ? Border(top: BorderSide(color: p.updSep)) : null),
                child: rows[i],
              ),
          ]),
        );
    final pb = Focus(
      focusNode: focus,
      onKeyEvent: key,
      child: GestureDetector(
        onTap: () => setOpen(!open),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: AnimatedContainer(
            key: btn,
            duration: const Duration(milliseconds: 150),
            constraints: const BoxConstraints(minHeight: 22),
            padding: const EdgeInsets.fromLTRB(8, 2, 2, 2),
            decoration: BoxDecoration(color: p.updBtn, borderRadius: BorderRadius.circular(5),
                boxShadow: open ? [BoxShadow(color: p.updHl.withValues(alpha: .55), spreadRadius: 3)] : null),
            child: Row(mainAxisSize: MainAxisSize.max, children: [
              Expanded(child: Text(widget.items[sel], style: t13)),
              const SizedBox(width: 8),
              Container(width: 16, height: 18, decoration: BoxDecoration(color: p.updHl, borderRadius: BorderRadius.circular(4)),
                  alignment: Alignment.center, child: SIcon(SIcons.chevronsUpdown, size: 12, color: p.updOnHl)),
            ]),
          ),
        ),
      ),
    );
    return Align(alignment: Alignment.topCenter, child: Padding(padding: const EdgeInsets.fromLTRB(8, 70, 8, 30), child: OverlayPortal(
      controller: portal,
      overlayChildBuilder: menu,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 440),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
        decoration: BoxDecoration(color: p.updBg, border: Border.all(color: p.updLine), borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .45), blurRadius: 50, offset: const Offset(0, 18))]),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LayoutBuilder(builder: (c, bx) {
            // узкое окно: кнопка встаёт под подпись во всю ширину
            final narrow = bx.maxWidth < 360;
            return group([
              narrow
                  ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Text(widget.label, style: t13), const SizedBox(height: 8), pb])
                  : Row(children: [Text(widget.label, style: t13), const SizedBox(width: 10), const Spacer(),
                      Flexible(flex: 0, child: ConstrainedBox(constraints: BoxConstraints(maxWidth: (bx.maxWidth - 18 - 120).clamp(120, 266)), child: Padding(padding: const EdgeInsets.only(right: 0), child: pb)))]),
            ]);
          }),
          Padding(padding: const EdgeInsets.fromLTRB(18, 10, 18, 0), child: Text(widget.hint, style: TextStyle(color: p.updMut, fontSize: 11, height: 13 / 11))),
          const SizedBox(height: 29),
          group([
            Text(widget.account, style: t13),
            MouseRegion(cursor: SystemMouseCursors.click, child: GestureDetector(onTap: widget.onLink,
                child: Text(widget.link, style: TextStyle(color: p.updLink, fontSize: 11, height: 16 / 11)))),
          ]),
          Container(
            margin: const EdgeInsets.fromLTRB(-20, 19, -20, 0),
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: p.updSep))),
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () { SSound.play('tick'); widget.onDone?.call(sel); },
              child: MouseRegion(cursor: SystemMouseCursors.click, child: Container(
                height: 24, constraints: const BoxConstraints(minWidth: 60), padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(color: p.updPrimary, borderRadius: BorderRadius.circular(6)),
                child: Center(widthFactor: 1, child: Text(widget.done, style: TextStyle(color: p.updOnHl, fontSize: 13, fontWeight: FontWeight.w500))),
              )),
            ),
          ),
        ]),
      ),
    )));
  }
}

// список: выбранный пункт поверх кнопки, текст пункта на месте текста кнопки; не выходит за край экрана
class _MenuPos extends SingleChildLayoutDelegate {
  _MenuPos(this.b, this.sel);
  final Rect b;
  final int sel;
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints c) => c.loosen();
  @override
  Offset getPositionForChild(Size s, Size m) {
    final rowMid = 1 + 4 + sel * 22.0 + 11;
    var x = b.left - 12, y = b.center.dy - rowMid;
    x = x.clamp(8.0, (s.width - 8 - m.width).clamp(8.0, double.infinity));
    y = y.clamp(8.0, (s.height - 8 - m.height).clamp(8.0, double.infinity));
    return Offset(x, y);
  }
  @override
  bool shouldRelayout(_MenuPos o) => o.b != b || o.sel != sel;
}
