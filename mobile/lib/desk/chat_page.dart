// Студия для ПК: «Чат», как в старой версии (studio/ui/app.js, chatPage).
// Пока без ИИ: обычный текст ищет компоненты и показывает их живыми карточками,
// «создай…» или фото — показывает, как это сделает ИИ.
import 'dart:io';
import 'dart:math' as math;
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../gen/tokens.dart';
import 'kit.dart';
import 'lib_data.dart';
import 'library_page.dart';
import 'repo.dart';

final _make = RegExp(r'(созда|сдела|добав|нарис|собер|нов[ыо][йме]|измени|поправ)', caseSensitive: false);

class _Msg {
  _Msg.me(this.text, this.img) : who = 'me', q = '', ids = const [], base = const [];
  _Msg.ai(this.text, this.img) : who = 'ai', q = '', ids = const [], base = const [];
  _Msg.res(this.q, this.ids, this.base) : who = 'res', text = '', img = null;
  final String who, text, q;
  final String? img;
  final List<String> ids, base;
}

/// Переписка живёт, пока открыта программа (как в старой версии).
final _msgs = <_Msg>[];
final _files = <String>[];

/// Что нашлось: компоненты и разделы «Основы». Каждое слово должно встретиться (терпит окончания).
(List<DComp>, List<String>) chatHits(String v) {
  final w = v.toLowerCase().split(RegExp(r'\s+')).where((x) => x.length > 1).toList();
  bool hit(String txt) => w.isNotEmpty && w.every((x) => txt.contains(x.substring(0, math.min(x.length, math.max(3, x.length - 2)))));
  final lib = Desk.i.lib;
  final list = lib.comps.where((c) => c.variants.isNotEmpty && hit([c.title, c.id, c.section, c.about, ...c.variants.map((x) => x.name)].join(' ').toLowerCase())).toList();
  final base = [
    ('colors', 'Цвета цвет палитра токен color'),
    ('sizes', 'Размеры размер отступ угол скругл шрифт анимац size'),
  ].where((b) => hit(b.$2.toLowerCase())).map((b) => b.$1).toList();
  return (list, base);
}

class DeskChatPage extends StatefulWidget {
  const DeskChatPage({super.key, required this.goLib});
  /// Открыть страницу раздела «Компоненты»: id компонента, colors, sizes.
  final void Function(String page) goLib;
  @override
  State<DeskChatPage> createState() => _DeskChatPageState();
}

class _DeskChatPageState extends State<DeskChatPage> {
  final q = TextEditingController();
  final focus = FocusNode();
  final sc = ScrollController();
  final sugs = OverlayPortalController();
  final link = LayerLink();

  @override
  void initState() {
    super.initState();
    q.addListener(_typed);
    focus.addListener(() => setState(() {}));
    focus.onKeyEvent = (node, e) {
      if (e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.enter && !HardwareKeyboard.instance.isShiftPressed) {
        _send();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    };
  }

  void _typed() {
    final v = q.text.trim();
    final show = v.length >= 2 && !_make.hasMatch(v) && focus.hasFocus;
    show ? sugs.show() : sugs.hide();
    setState(() {});
  }

  @override
  void dispose() {
    q.dispose();
    focus.dispose();
    sc.dispose();
    super.dispose();
  }

  void _post(String text, String? img) {
    if (img != null || _make.hasMatch(text)) {
      _msgs.addAll([_Msg.me(text, img), _Msg.ai(text, img)]);
    } else {
      final (list, base) = chatHits(text);
      _msgs.addAll([_Msg.me(text, null), _Msg.res(text, list.map((c) => c.id).toList(), base)]);
    }
    q.clear();
    _files.clear();
    sugs.hide();
    setState(() {});
    // карточки строятся по мере прокрутки: доезжаем до конца в несколько кадров
    var n = 0;
    void end(_) {
      if (!mounted) return;
      if (sc.hasClients && sc.offset < sc.position.maxScrollExtent) sc.jumpTo(sc.position.maxScrollExtent);
      if (++n < 6) WidgetsBinding.instance.addPostFrameCallback(end);
    }

    WidgetsBinding.instance.addPostFrameCallback(end);
    focus.requestFocus();
  }

  void _send() {
    final v = q.text.trim();
    if (v.isEmpty && _files.isEmpty) return;
    _post(v, _files.isEmpty ? null : _files.first);
  }

  Future<void> _attach() async {
    final fs = await openFiles(acceptedTypeGroups: const [XTypeGroup(label: 'Фото', extensions: ['png', 'jpg', 'jpeg', 'gif', 'webp'])]);
    if (!mounted) return;
    setState(() {
      for (final f in fs.take(4)) {
        if (_files.length < 4) _files.add(f.path);
      }
    });
  }

  void _open(String page) => widget.goLib(page);

  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    return ListenableBuilder(
      listenable: Desk.i,
      builder: (context, _) {
        if (_msgs.isEmpty) {
          return LayoutBuilder(builder: (context, box) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(32, 28, 32, box.maxHeight * .12),
                  child: Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text.rich(
                        TextSpan(text: 'Что соберём ', children: [TextSpan(text: 'сегодня?', style: TextStyle(color: p.mut))]),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: (box.maxWidth * .04).clamp(28.0, 38.0), fontWeight: FontWeight.w700, letterSpacing: -.7, color: p.ink),
                      ),
                      const SizedBox(height: 26),
                      _composer(p),
                    ]),
                  ),
                ),
              ),
            );
          });
        }
        return Column(children: [
          Expanded(
            child: LayoutBuilder(builder: (context, box) {
              final w = (box.maxWidth - 64).clamp(280.0, 980.0);
              return Scrollbar(
                controller: sc,
                child: ListView(
                  controller: sc,
                  padding: const EdgeInsets.fromLTRB(32, 28, 32, 16),
                  children: [
                    for (final m in _msgs)
                      Center(child: SizedBox(width: w, child: Padding(padding: const EdgeInsets.only(bottom: 18), child: _msg(p, m, w)))),
                  ],
                ),
              );
            }),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(32, 10, 32, 16),
            decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [p.bg.withValues(alpha: 0), p.bg], stops: const [0, .35])),
            child: Center(child: _composer(p)),
          ),
        ]);
      },
    );
  }

  // ---------- сообщения ----------
  Widget _who(Pal p, String t) => Row(children: [
        Container(width: 20, height: 20, decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFF9A6B), Color(0xFFB07CFF)]))),
        const SizedBox(width: 8),
        Flexible(child: Text(t, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.mut))),
      ]);

  Widget _img(String path, double w, double h, {double r = 12}) => ClipRRect(
        borderRadius: BorderRadius.circular(r),
        child: Image.file(File(path), width: w, height: h, fit: BoxFit.cover, errorBuilder: (_, __, ___) => SizedBox(width: w, height: h)),
      );

  Widget _msg(Pal p, _Msg m, double w) {
    if (m.who == 'me') {
      return Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: w * .8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            if (m.img != null) Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: p.line)), child: _img(m.img!, 140, 100)),
            if (m.img != null && m.text.isNotEmpty) const SizedBox(height: 6),
            if (m.text.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(color: p.card2, borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16), bottomLeft: Radius.circular(16), bottomRight: Radius.circular(4))),
                child: SelectableText(m.text, style: TextStyle(fontSize: 15, color: p.ink)),
              ),
          ]),
        ),
      );
    }
    if (m.who == 'ai') {
      Widget step(int n, String t) => Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(children: [
              Container(width: 22, height: 22, alignment: Alignment.center, decoration: BoxDecoration(color: p.card2, shape: BoxShape.circle), child: Text('$n', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: p.ink))),
              const SizedBox(width: 10),
              Expanded(child: Text(t, style: TextStyle(fontSize: 14, color: p.mut))),
            ]),
          );
      return Align(
        alignment: Alignment.centerLeft,
        child: Container(
          width: w < 620 ? w : 620,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: p.line)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _who(p, 'Студия ИИ · скоро'),
            const SizedBox(height: 12),
            Text('${m.text.isNotEmpty ? '«${m.text}» — ' : ''}так это будет работать, когда подключим ИИ:', style: TextStyle(fontSize: 15, color: p.ink)),
            if (m.img != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0x24FFFFFF))),
                child: Row(children: [
                  _img(m.img!, 56, 56, r: 10),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(height: 9, decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(5))),
                      const SizedBox(height: 7),
                      FractionallySizedBox(widthFactor: .6, child: Container(height: 9, decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(5)))),
                    ]),
                  ),
                ]),
              ),
            ],
            const SizedBox(height: 4),
            step(1, m.img != null ? 'Разберёт фото: блоки, цвета, отступы' : 'Поймёт, что нужно собрать'),
            step(2, 'Соберёт HTML и Dart только из токенов и компонентов Студии'),
            step(3, 'Покажет карточку с вариантами — вы скажете «делаем»'),
            step(4, 'Сохранит в library/ и отправит в GitHub'),
          ]),
        ),
      );
    }
    final lib = Desk.i.lib;
    final list = m.ids.map(lib.byId).whereType<DComp>().toList();
    final n = list.length + m.base.length;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _who(p, n > 0 ? 'Нашёл $n по «${m.q}»' : 'По «${m.q}» ничего нет'),
      if (m.base.isNotEmpty) ...[
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final b in m.base) DPill(b == 'colors' ? 'Цвета' : 'Размеры', icon: b == 'colors' ? Icons.palette_outlined : Icons.smart_button_outlined, onTap: () => _open(b)),
        ]),
      ],
      if (list.isNotEmpty) ...[
        const SizedBox(height: 10),
        ...flowGrid(w, [for (final c in list) (CapCard(c, onOpen: () => _open(c.id)), c.phone ? 'phone' : '')]),
      ] else if (n == 0) ...[
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: p.line)),
          child: Center(child: Text('Попробуйте другое слово или напишите, что создать', textAlign: TextAlign.center, style: TextStyle(color: p.mut))),
        ),
      ],
    ]);
  }

  // ---------- поле ввода ----------
  Widget _composer(Pal p) {
    final glow = focus.hasFocus || _files.isNotEmpty;
    final has = _files.isNotEmpty || q.text.trim().isNotEmpty;
    Widget gh2(IconData i, String tip, VoidCallback? f) => Tooltip(
          message: tip,
          child: InkWell(
            borderRadius: BorderRadius.circular(9),
            onTap: f,
            child: SizedBox(width: 32, height: 32, child: Icon(i, size: 18, color: p.mut)),
          ),
        );
    final inner = Container(
      padding: const EdgeInsets.fromLTRB(11, 11, 11, 9),
      decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(14), border: Border.all(color: p.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (_files.isNotEmpty) ...[
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < _files.length; i++)
              Stack(children: [
                Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: p.line)), child: _img(_files[i], 58, 58, r: 10)),
                Positioned(
                  top: 3,
                  right: 3,
                  child: Material(
                    color: const Color(0xCC000000),
                    shape: const CircleBorder(),
                    child: InkWell(customBorder: const CircleBorder(), onTap: () => setState(() => _files.removeAt(i)), child: const SizedBox(width: 20, height: 20, child: Icon(Icons.close_rounded, size: 11, color: Colors.white))),
                  ),
                ),
              ]),
          ]),
          const SizedBox(height: 10),
        ],
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 46, maxHeight: 180),
          child: TextField(
            controller: q,
            focusNode: focus,
            minLines: 2,
            maxLines: null,
            cursorColor: const Color(0xFFFF8A65),
            style: TextStyle(fontSize: 15, color: p.ink),
            decoration: InputDecoration(
              hintText: 'Напишите, что найти или создать…',
              hintStyle: TextStyle(color: p.mut),
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(children: [
          gh2(Icons.add_rounded, 'Прикрепить фото', _attach),
          const Spacer(),
          gh2(Icons.mic_none_rounded, 'Голос — скоро', null),
          const SizedBox(width: 6),
          Material(
            color: p.accent,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _send,
              child: SizedBox(width: 34, height: 34, child: Icon(has ? Icons.arrow_upward_rounded : Icons.graphic_eq_rounded, size: 17, color: p.onAccent)),
            ),
          ),
        ]),
      ]),
    );
    final box = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(10, 5, 10, 8),
        child: Row(children: [
          Icon(Icons.auto_awesome_outlined, size: 13, color: p.mut),
          const SizedBox(width: 8),
          Expanded(child: Text('Скоро здесь ИИ: сам поймёт — найти, поправить или создать компонент', maxLines: 2, style: monoFont.copyWith(fontSize: 11.5, height: 1.4, color: p.mut))),
        ]),
      ),
      inner,
    ]);
    final ai = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.all(glow ? 1 : 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: glow ? const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFF9A6B), Color(0xFFFF6BB0), Color(0xFFB07CFF), Color(0xFF6FB0FF), Color(0xFFE8E8E8)], stops: [0, .3, .55, .8, 1]) : null,
        boxShadow: glow ? const [BoxShadow(color: Color(0x14B07CFF), blurRadius: 40)] : null,
      ),
      child: Container(
        padding: EdgeInsets.all(glow ? 4 : 4),
        decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(glow ? 17 : 18), border: glow ? null : Border.all(color: p.line)),
        child: box,
      ),
    );
    return SizedBox(
      width: 640,
      child: OverlayPortal(
        controller: sugs,
        overlayChildBuilder: (context) => CompositedTransformFollower(
          link: link,
          targetAnchor: Alignment.topLeft,
          followerAnchor: Alignment.bottomLeft,
          offset: const Offset(0, -8),
          child: UnconstrainedBox(alignment: Alignment.bottomLeft, constrainedAxis: null, child: SizedBox(width: 640, child: _sugs(p))),
        ),
        child: CompositedTransformTarget(link: link, child: ai),
      ),
    );
  }

  Widget _sugs(Pal p) {
    final v = q.text.trim();
    if (v.length < 2 || _make.hasMatch(v)) return const SizedBox.shrink();
    final (list, base) = chatHits(v);
    final items = <(IconData, String, String, VoidCallback)>[
      for (final b in base) (b == 'colors' ? Icons.palette_outlined : Icons.smart_button_outlined, b == 'colors' ? 'Цвета' : 'Размеры', 'Основа', () => _open(b)),
      for (final c in list) (Icons.code_rounded, c.title, '${c.section} · ${vword(c.variants.length)}', () => _post(c.title, null)),
    ].take(5).toList();
    if (items.isEmpty) return const SizedBox.shrink();
    return Material(
      color: p.card2,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: p.line)),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 40, offset: Offset(0, -10))]),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final (ic, t, sub, f) in items)
            InkWell(
              borderRadius: BorderRadius.circular(10),
              hoverColor: const Color(0x0DFFFFFF),
              onTap: f,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(children: [
                  Icon(ic, size: 15, color: p.mut),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
                      Text(sub, style: TextStyle(fontSize: 12, color: p.mut)),
                    ]),
                  ),
                  Text('›', style: TextStyle(color: p.mut)),
                ]),
              ),
            ),
        ]),
      ),
    );
  }
}
