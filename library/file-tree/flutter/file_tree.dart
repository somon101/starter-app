// Дерево файлов: папки и файлы с линиями вложенности, поиск, метки происхождения. Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'tokens.dart';

/// Откуда файл: из Студии, из Студии и правили в проекте, создал агент.
enum FileMark { studio, edit, agent }

class FileNode {
  const FileNode(this.name, {this.children, this.mark});
  final String name;

  /// null — файл, список (даже пустой) — папка.
  final List<FileNode>? children;
  final FileMark? mark;
  bool get isDir => children != null;
  int get count => children == null ? 1 : children!.fold(0, (s, c) => s + (c.isDir ? c.count : 1));
}

const _tips = {FileMark.studio: 'из Студии', FileMark.edit: 'из Студии, правили в проекте', FileMark.agent: 'создал агент'};

class FileTree extends StatefulWidget {
  const FileTree({
    super.key,
    required this.items,
    this.open = const {},
    this.selected,
    this.search = false,
    this.legend = false,
    this.query = '',
    this.placeholder = 'Найти файл',
    this.emptyText = 'Здесь появятся файлы, когда агент сделает первый коммит.',
    this.onPick,
  });

  final List<FileNode> items;

  /// Пути открытых папок: 'lib', 'lib/ui'.
  final Set<String> open;
  final String? selected;
  final bool search, legend;
  final String query, placeholder, emptyText;
  final void Function(String path, FileNode node)? onPick;

  @override
  State<FileTree> createState() => _FileTreeState();
}

class _Row {
  _Row(this.node, this.path, this.dir, this.depth, this.anc, this.last);
  final FileNode node;
  final String path, dir;
  final int depth;
  final List<bool> anc;
  final bool last;
}

class _FileTreeState extends State<FileTree> {
  late Set<String> _open = {...widget.open};
  late String? _sel = widget.selected;
  late final _q = TextEditingController(text: widget.query);
  final _focus = FocusNode();
  int _cur = -1;

  @override
  void didUpdateWidget(FileTree old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) _sel = widget.selected;
    if (!setEquals(old.open, widget.open)) _open = {...widget.open};
  }

  @override
  void dispose() {
    _q.dispose();
    _focus.dispose();
    super.dispose();
  }

  List<FileNode> _sort(List<FileNode> a) => [...a.where((n) => n.isDir), ...a.where((n) => !n.isDir)];

  List<_Row> _rows() {
    final out = <_Row>[];
    final q = _q.text.trim().toLowerCase();
    if (q.isNotEmpty) {
      void walk(List<FileNode> l, String p) {
        for (final n in l) {
          final path = p.isEmpty ? n.name : '$p/${n.name}';
          if (n.name.toLowerCase().contains(q)) out.add(_Row(n, path, p, 0, const [], true));
          if (n.isDir) walk(n.children!, path);
        }
      }

      walk(widget.items, '');
      return out;
    }
    void walk(List<FileNode> l, String p, int dep, List<bool> anc) {
      final s = _sort(l);
      for (var j = 0; j < s.length; j++) {
        final n = s[j], last = j == s.length - 1;
        final path = p.isEmpty ? n.name : '$p/${n.name}';
        out.add(_Row(n, path, p, dep, anc, last));
        if (n.isDir && _open.contains(path)) walk(n.children!, path, dep + 1, dep > 0 ? [...anc, last] : const []);
      }
    }

    walk(widget.items, '', 0, const []);
    return out;
  }

  void _pick(_Row r, int i) {
    setState(() {
      if (r.node.isDir && _q.text.trim().isEmpty) {
        if (_open.contains(r.path) && _sel == r.path) {
          _open.remove(r.path);
        } else {
          _open.add(r.path);
        }
      }
      _sel = r.path;
      _cur = i;
    });
    _focus.requestFocus();
    widget.onPick?.call(r.path, r.node);
  }

  KeyEventResult _key(FocusNode _, KeyEvent e, List<_Row> rows) {
    if (e is! KeyDownEvent && e is! KeyRepeatEvent) return KeyEventResult.ignored;
    if (rows.isEmpty) return KeyEventResult.ignored;
    final i = _cur.clamp(0, rows.length - 1);
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.arrowDown) {
      setState(() => _cur = (i + 1).clamp(0, rows.length - 1));
    } else if (k == LogicalKeyboardKey.arrowUp) {
      setState(() => _cur = (i - 1).clamp(0, rows.length - 1));
    } else if (k == LogicalKeyboardKey.arrowRight && rows[i].node.isDir) {
      setState(() => _open.add(rows[i].path));
    } else if (k == LogicalKeyboardKey.arrowLeft && rows[i].node.isDir) {
      setState(() => _open.remove(rows[i].path));
    } else if (k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.space) {
      _pick(rows[i], i);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final rows = _rows();
    final searching = _q.text.trim().isNotEmpty;
    final marks = <FileMark>{};
    void collect(List<FileNode> l) {
      for (final n in l) {
        if (n.mark != null) marks.add(n.mark!);
        if (n.isDir) collect(n.children!);
      }
    }

    collect(widget.items);

    Widget empty(String title, String hint) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 28, 16, 28),
          child: Column(children: [
            Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: FontSize.body, fontWeight: FontWeight.w600, color: p.ink)),
            const SizedBox(height: 4),
            Text(hint, textAlign: TextAlign.center, style: TextStyle(fontSize: FontSize.small, color: p.mut)),
          ]),
        );

    final Widget list;
    if (widget.items.isEmpty) {
      list = empty('0 файлов', widget.emptyText);
    } else if (rows.isEmpty) {
      list = empty('Найдено 0', 'Ищите по имени файла или папки.');
    } else {
      list = Focus(
        focusNode: _focus,
        onKeyEvent: (n, e) => _key(n, e, rows),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(6, Space.sm, 6, Space.sm),
          itemCount: rows.length,
          itemBuilder: (_, i) => _RowView(
            row: rows[i],
            open: _open.contains(rows[i].path),
            on: _sel == rows[i].path,
            cursor: _focus.hasFocus && _cur == i,
            flat: searching,
            query: _q.text.trim().toLowerCase(),
            onTap: () => _pick(rows[i], i),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(color: p.card, border: Border.all(color: p.line), borderRadius: BorderRadius.circular(Radii.card)),
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        if (widget.search)
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.sm, Space.sm, Space.sm, 0),
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: Space.md),
              decoration: BoxDecoration(color: p.card2, border: Border.all(color: p.line), borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                Icon(Icons.search, size: 16, color: p.mut),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: TextField(
                    controller: _q,
                    onChanged: (_) => setState(() => _cur = -1),
                    style: TextStyle(fontSize: FontSize.small, color: p.ink),
                    decoration: InputDecoration.collapsed(hintText: widget.placeholder, hintStyle: TextStyle(fontSize: FontSize.small, color: p.mut)),
                  ),
                ),
              ]),
            ),
          ),
        Expanded(child: list),
        if (widget.legend && marks.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: p.line))),
            child: Wrap(spacing: 12, runSpacing: 4, children: [
              for (final m in FileMark.values)
                if (marks.contains(m))
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    _Dot(m),
                    const SizedBox(width: 6),
                    Text(_tips[m]!, style: TextStyle(fontSize: 12, color: p.mut)),
                  ]),
            ]),
          ),
      ]),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.m);
  final FileMark m;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final c = switch (m) { FileMark.studio => p.info, FileMark.edit => p.edit, FileMark.agent => p.plan };
    return Container(width: 7, height: 7, decoration: BoxDecoration(color: c, shape: BoxShape.circle));
  }
}

class _RowView extends StatefulWidget {
  const _RowView({required this.row, required this.open, required this.on, required this.cursor, required this.flat, required this.query, required this.onTap});
  final _Row row;
  final bool open, on, cursor, flat;
  final String query;
  final VoidCallback onTap;
  @override
  State<_RowView> createState() => _RowViewState();
}

class _RowViewState extends State<_RowView> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final r = widget.row, n = r.node;
    final x = 8.0 + r.depth * 22;
    final ink = widget.on ? p.ink : p.mut;
    final name = n.name;
    final q = widget.query;
    final at = q.isEmpty ? -1 : name.toLowerCase().indexOf(q);
    final base = TextStyle(fontSize: 14, height: 18 / 14, fontWeight: widget.on ? FontWeight.w600 : FontWeight.w500, color: p.ink);
    final title = at < 0
        ? TextSpan(text: name, style: base)
        : TextSpan(style: base, children: [
            TextSpan(text: name.substring(0, at)),
            TextSpan(text: name.substring(at, at + q.length), style: TextStyle(backgroundColor: p.run.withValues(alpha: .3))),
            TextSpan(text: name.substring(at + q.length)),
          ]);
    final kind = n.isDir
        ? (widget.open ? _Ic.open : _Ic.dir)
        : RegExp(r'\.(dart|js|ts|css|html|json|ya?ml)$').hasMatch(name)
            ? _Ic.code
            : RegExp(r'\.(png|jpe?g|svg|gif|webp)$').hasMatch(name)
                ? _Ic.img
                : _Ic.file;
    final bg = widget.on || _hover ? p.card2 : Colors.transparent;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: CustomPaint(
          painter: _Guides(r, p.off),
          child: Stack(children: [
            Positioned(
              left: x - 5,
              right: 0,
              top: 1,
              bottom: 1,
              child: AnimatedContainer(
                duration: Motion.fast,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(12),
                  border: widget.cursor ? Border.all(color: p.mut, width: 2) : widget.on ? Border.all(color: p.line) : null,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(x, 8, 8, 8),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(width: 17, height: 18, child: CustomPaint(painter: _IconPainter(kind, ink))),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text.rich(title, softWrap: true),
                    if (widget.flat && r.dir.isNotEmpty) Text('${r.dir}/', style: TextStyle(fontSize: 12, color: p.mut)),
                  ]),
                ),
                if (n.mark != null) ...[
                  const SizedBox(width: 9),
                  Padding(padding: const EdgeInsets.only(top: 6), child: Tooltip(message: _tips[n.mark]!, child: _Dot(n.mark!))),
                ],
                if (n.isDir) ...[
                  const SizedBox(width: 9),
                  Container(
                    constraints: const BoxConstraints(minWidth: 26),
                    height: 21,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Radii.pill),
                      border: Border.all(color: widget.on ? p.mut : p.line),
                    ),
                    child: Text('${n.count}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: widget.on ? p.ink : p.mut)),
                  ),
                ],
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Линии вложенности: вертикали предков и уголок к своей строке.
class _Guides extends CustomPainter {
  _Guides(this.r, this.color);
  final _Row r;
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    if (r.depth == 0) return;
    final pen = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    for (var k = 0; k < r.anc.length; k++) {
      if (!r.anc[k]) c.drawLine(Offset(16.75 + k * 22, 0), Offset(16.75 + k * 22, s.height), pen);
    }
    final lx = 16.75 + (r.depth - 1) * 22;
    if (!r.last) c.drawLine(Offset(lx, 0), Offset(lx, s.height), pen);
    c.drawPath(
        Path()
          ..moveTo(lx, 0)
          ..lineTo(lx, 10)
          ..quadraticBezierTo(lx, 17, lx + 7, 17)
          ..lineTo(lx + 9, 17),
        pen);
  }

  @override
  bool shouldRepaint(_Guides o) => o.r != r || o.color != color;
}

enum _Ic { dir, open, file, code, img }

/// Линейные значки 24×24, как в HTML-версии.
class _IconPainter extends CustomPainter {
  _IconPainter(this.k, this.color);
  final _Ic k;
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.translate(0, .5);
    c.scale(17 / 24);
    final pen = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;
    switch (k) {
      case _Ic.dir:
        c.drawPath(
            Path()
              ..moveTo(3, 7)
              ..quadraticBezierTo(3, 5, 5, 5)
              ..lineTo(9, 5)
              ..lineTo(11, 7)
              ..lineTo(19, 7)
              ..quadraticBezierTo(21, 7, 21, 9)
              ..lineTo(21, 17)
              ..quadraticBezierTo(21, 19, 19, 19)
              ..lineTo(5, 19)
              ..quadraticBezierTo(3, 19, 3, 17)
              ..close(),
            pen);
      case _Ic.open:
        final back = Path()
          ..moveTo(3, 7)
          ..quadraticBezierTo(3, 5, 5, 5)
          ..lineTo(9, 5)
          ..lineTo(11, 7)
          ..lineTo(18, 7)
          ..quadraticBezierTo(20, 7, 20, 9)
          ..lineTo(20, 10)
          ..lineTo(8.5, 10)
          ..quadraticBezierTo(7, 10, 6.6, 11.4)
          ..lineTo(4, 19.5)
          ..quadraticBezierTo(3, 19.2, 3, 18)
          ..close();
        c.drawPath(back, fill);
        c.drawPath(back, pen);
        final front = Path()
          ..moveTo(6.6, 11.4)
          ..quadraticBezierTo(7, 10, 8.5, 10)
          ..lineTo(21, 10)
          ..quadraticBezierTo(22.3, 10.2, 22, 11.3)
          ..lineTo(19.8, 18.4)
          ..quadraticBezierTo(19.3, 20, 17.9, 20)
          ..lineTo(5, 20)
          ..quadraticBezierTo(3.7, 19.9, 4, 18.7)
          ..close();
        c.drawPath(front, Paint()..color = color.withValues(alpha: .6));
        c.drawPath(front, pen..color = color.withValues(alpha: .6));
      case _Ic.file:
        c.drawPath(Path()..moveTo(6, 3)..lineTo(14, 3)..lineTo(18, 7)..lineTo(18, 21)..lineTo(6, 21)..close(), pen);
        c.drawPath(Path()..moveTo(14, 3)..lineTo(14, 7)..lineTo(18, 7), pen);
      case _Ic.code:
        c.drawPath(Path()..moveTo(8, 8)..lineTo(4, 12)..lineTo(8, 16)..moveTo(16, 8)..lineTo(20, 12)..lineTo(16, 16), pen);
      case _Ic.img:
        c.drawRRect(RRect.fromLTRBR(4, 4, 20, 20, const Radius.circular(2)), pen);
        c.drawCircle(const Offset(9, 9), 1.5, pen);
        c.drawPath(Path()..moveTo(20, 15)..lineTo(15, 10)..lineTo(6, 19), pen);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_IconPainter o) => o.k != k || o.color != color;
}
