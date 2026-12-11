// Окно кода: CodeWindow(file: 'colors.css', code: '...').
// Три точки, имя файла, «Копировать всё», номера строк, подсветка. Нужен tokens.dart и toast.dart.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'tokens.dart';

class CodeWindow extends StatelessWidget {
  const CodeWindow({super.key, required this.file, required this.code, this.onClose});
  final String file;
  final String code;
  final VoidCallback? onClose;

  static final _rx = RegExp(
      r'''(/\*.*?\*/|//.*$)|(--[\w-]+)(?=\s*:)|(#[0-9A-Fa-f]{6,8}\b)|\b(static|const|final|class|import|return|double|int|void|var)\b|\b([A-Z][A-Za-z0-9]+)\b|(0x[0-9A-Fa-f]+|\b\d+(?:\.\d+)?(?:px|ms|s|%)?\b)|('[^']*'|"[^"]*")|(^\s*[:.\[\w][^{]*(?=\{\s*$))''');

  static Color? _hex(String h) {
    final x = h.substring(1);
    final v = int.tryParse(x.length == 8 ? x.substring(6) + x.substring(0, 6) : 'FF$x', radix: 16);
    return v == null ? null : Color(v);
  }

  List<InlineSpan> _line(String l, Pal p) {
    final out = <InlineSpan>[];
    var i = 0;
    for (final m in _rx.allMatches(l)) {
      if (m.start > i) out.add(TextSpan(text: l.substring(i, m.start)));
      final t = m.group(0)!;
      Color c;
      if (m.group(1) != null) {
        c = p.mut;
      } else if (m.group(2) != null || m.group(5) != null) {
        c = p.info;
      } else if (m.group(3) != null) {
        final sw = _hex(t);
        if (sw != null) {
          out.add(WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Container(
              width: 11,
              height: 11,
              margin: const EdgeInsets.only(right: 5),
              decoration: BoxDecoration(
                color: sw,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: p.ink.withValues(alpha: .2)),
              ),
            ),
          ));
        }
        c = p.ok;
      } else if (m.group(4) != null) {
        c = p.plan;
      } else if (m.group(7) != null) {
        c = p.ok;
      } else {
        c = p.run;
      }
      out.add(TextSpan(text: t, style: TextStyle(color: c)));
      i = m.end;
    }
    if (i < l.length) out.add(TextSpan(text: l.substring(i)));
    return out;
  }

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, box) => _build(context, box.maxWidth >= 420));

  Widget _build(BuildContext context, bool wide) {
    final p = context.pal;
    final lines = code.trim().split('\n');
    const mono = TextStyle(fontFamily: 'monospace', fontSize: 13, height: 1.7);
    return Container(
      decoration: BoxDecoration(
        color: p.card,
        border: Border.all(color: p.line),
        borderRadius: BorderRadius.circular(Radii.menu),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
          child: Row(children: [
            for (final c in const [Color(0xFFFF5F57), Color(0xFFFEBC2E), Color(0xFF28C840)])
              Container(width: 12, height: 12, margin: const EdgeInsets.only(right: 7), decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            _Pill(child: Text(file, style: TextStyle(color: p.ink, fontSize: 14, fontWeight: FontWeight.w600))),
            const Spacer(),
            Builder(builder: (context) {
              // узкое окно: только значок; широкое: значок и «Копировать всё»
              void copy() {
                Clipboard.setData(ClipboardData(text: code.trim()));
                toast(context, 'Скопировано: $file');
              }
              return _Pill(
                onTap: copy,
                round: !wide,
                child: wide
                    ? Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.copy_rounded, size: 16, color: p.ink),
                        const SizedBox(width: 6),
                        Text('Копировать всё', style: TextStyle(color: p.ink, fontSize: 13, fontWeight: FontWeight.w600)),
                      ])
                    : Icon(Icons.copy_rounded, size: 16, color: p.mut),
              );
            }),
            if (onClose != null) ...[
              const SizedBox(width: 8),
              _Pill(onTap: onClose, round: true, child: Icon(Icons.close_rounded, size: 16, color: p.mut)),
            ],
          ]),
        ),
        Flexible(
          child: Container(
            margin: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(Radii.item)),
            clipBehavior: Clip.antiAlias,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 12, 0),
                  child: Text(List.generate(lines.length, (k) => '${k + 1}').join('\n'),
                      textAlign: TextAlign.right, style: mono.copyWith(color: p.ink.withValues(alpha: .25))),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(right: 20),
                    child: Text.rich(
                      TextSpan(style: mono.copyWith(color: p.ink), children: [
                        for (var k = 0; k < lines.length; k++) ...[
                          ..._line(lines[k], p),
                          if (k < lines.length - 1) const TextSpan(text: '\n'),
                        ],
                      ]),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.child, this.onTap, this.round = false});
  final Widget child;
  final VoidCallback? onTap;
  final bool round;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Material(
      color: p.card2,
      shape: StadiumBorder(side: BorderSide(color: p.line)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 32,
          width: round ? 32 : null,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: round ? 0 : 12),
            child: Center(widthFactor: round ? null : 1, child: child),
          ),
        ),
      ),
    );
  }
}
