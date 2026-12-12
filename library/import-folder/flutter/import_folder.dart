// Папка импорта: результат импорта на створке папки. Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';

enum ImportState { done, running, empty }

class ImportFolder extends StatefulWidget {
  /// count — сколько записей пришло. mark — буква программы на кружке.
  const ImportFolder({super.key, this.state = ImportState.done, this.count = 0, this.mark = 'S', this.onTap});
  final ImportState state;
  final int count;
  final String mark;
  final VoidCallback? onTap;

  @override
  State<ImportFolder> createState() => _ImportFolderState();
}

/// 3721 → «3 721 запись», 2 → «2 записи», 5 → «5 записей».
String recordsLabel(int n) {
  final s = n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ' ');
  final m10 = n % 10, m100 = n % 100;
  final w = (m10 == 1 && m100 != 11) ? 'запись' : (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) ? 'записи' : 'записей';
  return '$s $w';
}

class _ImportFolderState extends State<ImportFolder> with SingleTickerProviderStateMixin {
  bool _hover = false, _tap = false;
  late final AnimationController _run = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(ImportFolder old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.state == ImportState.running) {
      if (!_run.isAnimating) _run.repeat(reverse: true);
    } else {
      _run.stop();
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final light = Theme.of(context).brightness == Brightness.light;
    final bk = light ? Color.lerp(p.card, p.ink, .48)! : Color.lerp(p.card2, p.ink, .16)!;
    final ft = light ? Color.lerp(p.card, p.ink, .68)! : Color.lerp(p.card2, p.ink, .30)!;
    final pp = light ? p.card : Color.lerp(p.card, p.ink, .75)!;
    final tx = light ? p.card : p.ink;
    final sd = light ? p.ink.withValues(alpha: .14) : p.bg.withValues(alpha: .7);
    final go = _hover || _tap;
    const dur = Duration(milliseconds: 350);

    final (String title, String? sub) = switch (widget.state) {
      ImportState.done => ('Импортировано', recordsLabel(widget.count)),
      ImportState.running => ('Импорт…', null),
      ImportState.empty => ('Пока пусто', '0 записей'),
    };

    final label = Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Text(title, style: TextStyle(color: tx, fontSize: 15, fontWeight: FontWeight.w700, height: 1.2)),
      if (sub != null) Text(sub, style: TextStyle(color: tx.withValues(alpha: .6), fontSize: 13, height: 1.2)),
      if (widget.state == ImportState.running)
        Container(
          width: 96,
          height: 4,
          margin: const EdgeInsets.only(top: 6),
          decoration: BoxDecoration(color: tx.withValues(alpha: .2), borderRadius: BorderRadius.circular(Radii.pill)),
          alignment: Alignment.centerLeft,
          child: AnimatedBuilder(
            animation: _run,
            builder: (_, __) => FractionallySizedBox(
              widthFactor: .1 + .8 * Curves.easeInOut.transform(_run.value),
              child: Container(decoration: BoxDecoration(color: p.run, borderRadius: BorderRadius.circular(Radii.pill))),
            ),
          ),
        ),
    ]);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: () {
          setState(() => _tap = !_tap);
          widget.onTap?.call();
        },
        child: SizedBox(
          width: 197,
          height: 142,
          child: Stack(clipBehavior: Clip.none, children: [
            // задняя стенка с ушком
            Positioned(right: 12, top: -8, child: Container(width: 50, height: 14, decoration: BoxDecoration(color: bk, borderRadius: const BorderRadius.vertical(top: Radius.circular(8))))),
            Positioned.fill(
              child: Container(decoration: BoxDecoration(color: bk, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: sd, blurRadius: 28, offset: const Offset(0, 14))])),
            ),
            // лист внутри
            Positioned(
              left: 10,
              right: 10,
              top: 10,
              child: AnimatedContainer(
                duration: dur,
                curve: Motion.curve,
                height: 48,
                transform: Matrix4.translationValues(0, go ? -14 : 0, 0),
                decoration: BoxDecoration(color: pp, borderRadius: BorderRadius.circular(8), border: Border.all(color: p.line)),
              ),
            ),
            // передняя створка
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 98,
              child: AnimatedContainer(
                duration: dur,
                curve: Motion.curve,
                transformAlignment: Alignment.bottomCenter,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 1 / 300)
                  ..rotateX(go ? 12 * 3.14159 / 180 : 0),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: ft,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12), bottom: Radius.circular(14)),
                  border: Border(top: BorderSide(color: tx.withValues(alpha: .18))),
                ),
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: tx, shape: BoxShape.circle),
                    child: Text(widget.mark, style: TextStyle(color: ft, fontSize: 13, fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: label),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
