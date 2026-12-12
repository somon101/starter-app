// Загрузка файлов: поле для файлов, список с типом и размером, «Загрузить N файлов».
// Во время загрузки строка заливается слева направо, справа проценты, в конце галочка. Нужен tokens.dart.
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'tokens.dart';

class UploadFile {
  UploadFile(this.name, this.bytes, [this.progress]);
  final String name;
  final int bytes;
  double? progress; // null — ещё не загружается, 0..1 — идёт, 1 — готово
}

enum UploadPreset { pick, empty, load, done }

List<UploadFile> demoUploadFiles([UploadPreset preset = UploadPreset.pick]) {
  if (preset == UploadPreset.empty) return [];
  double? p(double v) => switch (preset) { UploadPreset.done => 1, UploadPreset.load => v, _ => null };
  return [UploadFile('План на третий квартал.pdf', 16000000, p(.45)), UploadFile('Заметки со встречи.docx', 20000000, p(.18))];
}

String _size(num b) => b >= 1e9
    ? '${(b / 1e9).toStringAsFixed(1).replaceAll('.', ',')} ГБ'
    : b >= 1e6
        ? '${(b / 1e6).round()} МБ'
        : '${math.max(1, (b / 1e3).round())} КБ';

String _word(int n) {
  final a = n % 10, b = n % 100;
  if (a == 1 && b != 11) return 'файл';
  if (a >= 2 && a <= 4 && (b < 12 || b > 14)) return 'файла';
  return 'файлов';
}

class FileUpload extends StatefulWidget {
  const FileUpload({super.key, this.preset = UploadPreset.pick, this.title = 'Загрузка файлов', this.hint = 'PDF и Word, до 1 ГБ', this.onPick, this.onUpload});
  final UploadPreset preset;
  final String title, hint;
  /// Выбор файлов (file_picker и т. п.). Без него поле ничего не открывает.
  final Future<List<UploadFile>> Function()? onPick;
  /// Своя отправка: сообщай прогресс 0..1. Без неё загрузка показывается для примера.
  final Future<void> Function(UploadFile file, void Function(double) progress)? onUpload;

  @override
  State<FileUpload> createState() => _FileUploadState();
}

class _FileUploadState extends State<FileUpload> {
  late List<UploadFile> _f = demoUploadFiles(widget.preset);
  Timer? _demo;
  final _rnd = math.Random();

  bool get _running => _f.any((f) => f.progress != null && f.progress! < 1);
  bool get _allDone => _f.isNotEmpty && _f.every((f) => f.progress == 1);

  @override
  void initState() {
    super.initState();
    if (_running) _start();
  }

  @override
  void dispose() {
    _demo?.cancel();
    super.dispose();
  }

  void _start() {
    setState(() {
      for (final f in _f) {
        f.progress ??= 0;
      }
    });
    final up = widget.onUpload;
    if (up != null) {
      for (final f in _f.where((f) => f.progress! < 1)) {
        up(f, (v) => mounted ? setState(() => f.progress = v.clamp(0, 1)) : null).then((_) {
          if (mounted) setState(() => f.progress = 1);
        });
      }
      return;
    }
    _demo?.cancel();
    _demo = Timer.periodic(const Duration(milliseconds: 200), (t) {
      setState(() {
        for (final f in _f) {
          if (f.progress != null && f.progress! < 1) f.progress = math.min(1, f.progress! + (1 + _rnd.nextInt(6)) / 100);
        }
      });
      if (!_running) t.cancel();
    });
  }

  Future<void> _pick() async {
    final pick = widget.onPick;
    if (pick == null) return;
    final add = await pick();
    if (!mounted || add.isEmpty) return;
    setState(() {
      if (_allDone) _f = [];
      _f.addAll(add);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final light = Theme.of(context).brightness == Brightness.light;
    final n = _f.length, run = _running;
    final label = run ? 'Загружается…' : _allDone ? 'Загрузить ещё' : n > 0 ? 'Загрузить $n ${_word(n)}' : 'Загрузить';
    final enabled = n > 0 && !run;
    return Container(
      constraints: const BoxConstraints(maxWidth: 380),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: p.line),
        boxShadow: [BoxShadow(color: light ? p.ink.withValues(alpha: .12) : p.bg.withValues(alpha: .7), blurRadius: 40, offset: const Offset(0, 18))],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Text(widget.title, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: p.ink)),
        ),
        const SizedBox(height: 12),
        _Drop(hint: widget.hint, onTap: _pick),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 200),
          child: n == 0
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(0, 6, 0, 2),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text('0 файлов', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: p.ink, height: 1.2)),
                    const SizedBox(height: 2),
                    Text('Перетащите их в поле выше или нажмите «выберите».', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: p.mut)),
                  ]),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: n,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) => _Row(f: _f[i], onRemove: () => setState(() => _f.removeAt(i))),
                ),
        ),
        const SizedBox(height: 12),
        AnimatedOpacity(
          duration: Motion.fast,
          opacity: enabled ? 1 : .35,
          child: Material(
            color: p.accent,
            shape: const StadiumBorder(),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: enabled ? (_allDone ? _pick : _start) : null,
              child: SizedBox(
                height: 46,
                child: Center(child: Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: p.onAccent))),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _Drop extends StatefulWidget {
  const _Drop({required this.hint, required this.onTap});
  final String hint;
  final VoidCallback onTap;
  @override
  State<_Drop> createState() => _DropState();
}

class _DropState extends State<_Drop> {
  bool _hover = false;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: Motion.normal,
          constraints: const BoxConstraints(minHeight: 140),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: p.card2,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _hover ? p.ink.withValues(alpha: .22) : Colors.transparent, width: 1.5),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.file_upload_outlined, size: 26, color: p.mut),
            const SizedBox(height: 8),
            Text.rich(
              TextSpan(children: [
                const TextSpan(text: 'Перетащите файл сюда или '),
                const TextSpan(text: 'выберите', style: TextStyle(decoration: TextDecoration.underline)),
              ]),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: p.ink),
            ),
            const SizedBox(height: 4),
            Text(widget.hint, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: p.mut)),
          ]),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.f, required this.onRemove});
  final UploadFile f;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final ext = f.name.split('.').last.toLowerCase();
    final (Color ic, String tag) = ext == 'pdf' ? (p.bad, 'PDF') : (ext == 'doc' || ext == 'docx') ? (p.indigo, 'WORD') : (p.mut, 'ФАЙЛ');
    final pr = f.progress;
    final done = pr == 1;
    final sub = pr != null && pr < 1 ? '${_size(f.bytes * pr)} из ${_size(f.bytes)}' : _size(f.bytes);
    final Widget tail = done
        ? TweenAnimationBuilder<double>(
            tween: Tween(begin: .4, end: 1),
            duration: const Duration(milliseconds: 350),
            curve: const Cubic(.2, .9, .3, 1.4),
            builder: (_, v, c) => Opacity(opacity: ((v - .4) / .6).clamp(0, 1), child: Transform.scale(scale: v, child: c)),
            child: SizedBox(width: 36, height: 36, child: Icon(Icons.check_circle_outline, size: 22, color: p.ok)),
          )
        : pr == null
            ? Tooltip(
                message: 'Убрать',
                child: IconButton(
                  onPressed: onRemove,
                  iconSize: 20,
                  constraints: const BoxConstraints.tightFor(width: 36, height: 36),
                  padding: EdgeInsets.zero,
                  style: const ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                  color: p.mut,
                  hoverColor: p.card2,
                  icon: const Icon(Icons.delete_outline),
                ),
              )
            : SizedBox(
                width: 44,
                child: Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text('${(pr * 100).round()}%', textAlign: TextAlign.right, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.ink, fontFeatures: const [FontFeature.tabularFigures()])),
                ),
              );
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: p.line)),
        child: Stack(children: [
          // заливка слева направо; после загрузки гаснет
          Positioned.fill(
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 400),
              opacity: done ? 0 : 1,
              child: Align(
                alignment: Alignment.centerLeft,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: done ? 1 : (pr ?? 0)),
                  duration: const Duration(milliseconds: 250),
                  builder: (_, v, __) => FractionallySizedBox(widthFactor: v, heightFactor: 1, child: ColoredBox(color: p.ink.withValues(alpha: .09))),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
            child: Row(children: [
              _FileIcon(color: ic, tag: tag),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(f.name, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500, color: p.ink, height: 1.3)),
                  const SizedBox(height: 2),
                  Text(sub, style: TextStyle(fontSize: 12.5, color: p.mut, fontFeatures: const [FontFeature.tabularFigures()])),
                ]),
              ),
              const SizedBox(width: 12),
              tail,
            ]),
          ),
        ]),
      ),
    );
  }
}

class _FileIcon extends StatelessWidget {
  const _FileIcon({required this.color, required this.tag});
  final Color color;
  final String tag;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      width: 28,
      height: 32,
      padding: const EdgeInsets.only(bottom: 5),
      alignment: Alignment.bottomCenter,
      decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.only(topLeft: Radius.circular(5), topRight: Radius.circular(9), bottomLeft: Radius.circular(5), bottomRight: Radius.circular(5))),
      child: Stack(clipBehavior: Clip.none, alignment: Alignment.bottomCenter, children: [
        Text(tag, style: TextStyle(fontSize: 7.5, fontWeight: FontWeight.w700, color: p.card, height: 1, letterSpacing: .15)),
      ]),
    );
  }
}
