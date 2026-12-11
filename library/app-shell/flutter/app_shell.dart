// Оболочка приложения: шапка окна, рельса иконок, плашка снизу, мягкое свечение фона.
// AppShell(title: 'STUDIO', items: [...], dock: ['starter-app · main'], child: ...)
// Узко (< 560): шапки нет, рельса уходит вниз. Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';

class ShellItem {
  const ShellItem(this.icon, this.label, {this.dot = false, this.bottom = false});
  final IconData icon;
  final String label;
  final bool dot; // жёлтая точка «есть новое»
  final bool bottom; // прижать к низу рельсы
}

class AppShell extends StatefulWidget {
  const AppShell({super.key, this.title, required this.items, this.initial = 0, this.onSelect, this.dock, this.onDock, this.onAdd, this.child});
  final String? title; // шапка окна; null — без шапки
  final List<ShellItem> items;
  final int initial;
  final ValueChanged<int>? onSelect;
  final List<String>? dock; // плашка снизу, варианты на выбор
  final ValueChanged<String>? onDock;
  final VoidCallback? onAdd; // «+» справа сверху
  final Widget? child;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int sel = widget.initial;
  int dockI = 0;
  bool open = false;

  Pal get p => Theme.of(context).extension<Pal>() ?? Pal.dark;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final narrow = c.maxWidth < 560;
      final showBar = widget.title != null && !narrow;
      return ClipRRect(
        borderRadius: BorderRadius.circular(Radii.card),
        child: DecoratedBox(
          decoration: BoxDecoration(color: p.bg, border: Border.all(color: p.line), borderRadius: BorderRadius.circular(Radii.card)),
          child: Stack(children: [
            Positioned.fill(child: _glow(const Alignment(-.52, -.64), .22, 1.1)),
            Positioned.fill(child: _glow(const Alignment(.44, .44), .14, .9)),
            Column(children: [
              if (showBar) _bar(),
              Expanded(child: narrow ? _narrow() : _wide()),
            ]),
          ]),
        ),
      );
    });
  }

  Widget _glow(Alignment a, double k, double r) => IgnorePointer(
      child: DecoratedBox(
          decoration: BoxDecoration(
              gradient: RadialGradient(center: a, radius: r, colors: [p.ink.withValues(alpha: k), p.ink.withValues(alpha: 0)]))));

  Widget _bar() => Container(
        height: 36,
        padding: const EdgeInsets.fromLTRB(14, 0, 10, 0),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
        child: Row(children: [
          for (var i = 0; i < 3; i++) Container(width: 5, height: 5, margin: const EdgeInsets.only(right: 4), decoration: BoxDecoration(color: p.mut, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(widget.title!, style: TextStyle(color: p.mut, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1)),
          const Spacer(),
          _wc(Icons.remove),
          _wc(Icons.close),
        ]),
      );

  Widget _wc(IconData i) => SizedBox(width: 30, height: 26, child: Icon(i, size: 15, color: p.mut));

  Widget _nv(int i) {
    final it = widget.items[i];
    final on = i == sel;
    final b = GestureDetector(
      onTap: () {
        setState(() => sel = i);
        widget.onSelect?.call(i);
      },
      child: AnimatedContainer(
        duration: Motion.normal,
        width: 44,
        height: 44,
        decoration: BoxDecoration(
            color: on ? p.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            boxShadow: on ? const [BoxShadow(color: Color(0x66000000), blurRadius: 18, offset: Offset(0, 6))] : null),
        child: Stack(alignment: Alignment.center, children: [
          Icon(it.icon, size: 20, color: on ? p.onAccent : p.ink.withValues(alpha: .8)),
          if (it.dot) Positioned(top: 7, right: 7, child: Container(width: 7, height: 7, decoration: BoxDecoration(color: p.run, shape: BoxShape.circle))),
        ]),
      ),
    );
    return Tooltip(message: it.label, child: Semantics(button: true, selected: on, label: it.label, child: b));
  }

  BoxDecoration _glass({double a = .06}) => BoxDecoration(
      color: p.ink.withValues(alpha: a), borderRadius: BorderRadius.circular(18), border: Border.all(color: p.line));

  Widget _rail({required bool horizontal}) {
    final top = [for (var i = 0; i < widget.items.length; i++) if (!widget.items[i].bottom) i];
    final bot = [for (var i = 0; i < widget.items.length; i++) if (widget.items[i].bottom) i];
    if (horizontal) {
      return Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
            color: p.card.withValues(alpha: .92),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.line),
            boxShadow: const [BoxShadow(color: Color(0xAA000000), blurRadius: 30, offset: Offset(0, 10))]),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (final i in [...top, ...bot]) Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: _nv(i)),
        ]),
      );
    }
    return Container(
      width: 56,
      margin: const EdgeInsets.fromLTRB(12, 12, 0, 12),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: _glass(),
      child: Column(children: [
        for (final i in top) Padding(padding: const EdgeInsets.only(bottom: 6), child: _nv(i)),
        const Spacer(),
        for (final i in bot) Padding(padding: const EdgeInsets.only(top: 6), child: _nv(i)),
      ]),
    );
  }

  Widget _content(EdgeInsets pad) => ListView(padding: pad, children: [
        Row(children: [
          Expanded(child: Text(widget.items[sel].label, style: TextStyle(color: p.ink, fontSize: 22, fontWeight: FontWeight.w600))),
          if (widget.onAdd != null)
            IconButton(onPressed: widget.onAdd, icon: Icon(Icons.add, color: p.ink), tooltip: 'Добавить'),
        ]),
        const SizedBox(height: 14),
        if (widget.child != null) widget.child!,
      ]);

  Widget _dock() {
    final d = widget.dock!;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      if (open)
        Container(
          width: 240,
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
              color: p.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: p.line),
              boxShadow: const [BoxShadow(color: Color(0xAA000000), blurRadius: 40, offset: Offset(0, 14))]),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < d.length; i++)
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  setState(() {
                    dockI = i;
                    open = false;
                  });
                  widget.onDock?.call(d[i]);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                  decoration: BoxDecoration(color: i == dockI ? p.ink.withValues(alpha: .08) : null, borderRadius: BorderRadius.circular(10)),
                  child: Row(children: [
                    Icon(Icons.call_split, size: 17, color: p.mut),
                    const SizedBox(width: 10),
                    Expanded(child: Text(d[i], style: TextStyle(color: p.ink, fontSize: 13.5))),
                    if (i == dockI) Container(width: 8, height: 8, decoration: BoxDecoration(color: p.ok, shape: BoxShape.circle)),
                  ]),
                ),
              ),
          ]),
        ),
      GestureDetector(
        onTap: () => setState(() => open = !open),
        child: Container(
          height: 44,
          padding: const EdgeInsets.fromLTRB(16, 0, 14, 0),
          decoration: BoxDecoration(
              color: p.card.withValues(alpha: .9), borderRadius: BorderRadius.circular(13), border: Border.all(color: p.line),
              boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 30, offset: Offset(0, 10))]),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.call_split, size: 17, color: p.mut),
            const SizedBox(width: 10),
            Text(d[dockI], style: TextStyle(color: p.ink, fontSize: 13.5, fontWeight: FontWeight.w600)),
            const SizedBox(width: 14),
            AnimatedRotation(turns: open ? .5 : 0, duration: Motion.normal, child: Icon(Icons.keyboard_arrow_up, size: 18, color: p.ink)),
          ]),
        ),
      ),
    ]);
  }

  Widget _wide() => Stack(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _rail(horizontal: false),
          Expanded(child: _content(const EdgeInsets.fromLTRB(24, 18, 24, 90))),
        ]),
        if (widget.dock != null) Positioned(left: 0, right: 0, bottom: 12, child: Center(child: _dock())),
      ]);

  Widget _narrow() => Stack(children: [
        Positioned.fill(child: _content(const EdgeInsets.fromLTRB(16, 14, 16, 140))),
        if (widget.dock != null) Positioned(left: 0, right: 0, bottom: 72, child: Center(child: _dock())),
        Positioned(left: 0, right: 0, bottom: 10, child: Center(child: _rail(horizontal: true))),
      ]);
}

// Стеклянная плитка для содержимого оболочки.
class ShellTile extends StatelessWidget {
  const ShellTile(this.title, {super.key, this.sub, this.onTap});
  final String title;
  final String? sub;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<Pal>() ?? Pal.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        height: 96,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
            color: p.ink.withValues(alpha: .05), borderRadius: BorderRadius.circular(16), border: Border.all(color: p.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children: [
          Text(title, style: TextStyle(color: p.ink, fontSize: 14.5, fontWeight: FontWeight.w600)),
          if (sub != null) Text(sub!, style: TextStyle(color: p.mut, fontSize: 12.5)),
        ]),
      ),
    );
  }
}
