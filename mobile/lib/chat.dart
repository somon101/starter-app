// Чат: главный экран. Слева панель чатов (свайп или ☰), справа — новый чат.
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'data.dart';
import 'ui.dart';
import 'main.dart';
import 'library_page.dart';
import 'other.dart';

final _make = RegExp(r'созда|сдела|нов|добав|нарису|собер|придума', caseSensitive: false);

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _q = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  final _scaffold = GlobalKey<ScaffoldState>();
  String? _cur;
  final List<Uint8List> _imgs = [];

  @override
  void initState() {
    super.initState();
    _q.addListener(() => setState(() {}));
    Nav.chatDraft.addListener(_draft);
  }

  void _draft() {
    final d = Nav.chatDraft.value;
    if (d == null) return;
    Nav.chatDraft.value = null;
    setState(() {
      _cur = null;
      _q.text = d;
    });
    _focus.requestFocus();
  }

  @override
  void dispose() {
    Nav.chatDraft.removeListener(_draft);
    super.dispose();
  }

  Chat? get chat => StoreScope.read(context).chats.where((c) => c.id == _cur).firstOrNull;

  void _send() {
    final s = StoreScope.read(context);
    final text = _q.text.trim();
    if (text.isEmpty && _imgs.isEmpty) return;
    haptic();
    var c = chat;
    if (c == null) {
      c = s.newChat(text.isEmpty ? 'Фото экрана' : (text.length > 40 ? '${text.substring(0, 40)}…' : text));
      _cur = c.id;
    }
    c.at = DateTime.now();
    c.msgs.add(ChatMsg(me: true, text: text, images: _imgs.length));
    final make = _imgs.isNotEmpty || _make.hasMatch(text);
    c.msgs.add(ChatMsg(me: false, text: make ? 'make' : text, found: make ? const [] : s.cat.search(text).map((x) => x.id).toList()));
    _q.clear();
    _imgs.clear();
    s.changed();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
  }

  Future<void> _attach() async {
    try {
      final files = await ImagePicker().pickMultiImage(limit: 4, imageQuality: 80);
      for (final f in files) {
        _imgs.add(await f.readAsBytes());
      }
      setState(() {});
    } catch (_) {
      if (mounted) toast(context, 'Не удалось открыть галерею');
    }
  }

  void _open(Comp c) {
    _focus.unfocus();
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => CompPage(c)));
  }

  void _select(String? id) {
    setState(() => _cur = id);
    _scaffold.currentState?.closeDrawer();
  }

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final p = pal(context);
    final c = chat;
    final hits = s.cat.search(_q.text).take(4).toList();
    final wide = isWide(context);
    final dock = Stack(clipBehavior: Clip.none, children: [
      _composer(p),
      if (hits.isNotEmpty && _focus.hasFocus)
        Positioned(left: 10, right: 10, bottom: '\n'.allMatches(_q.text).length * 22 + 104, child: _suggest(hits, p)),
    ]);
    final empty = c == null || c.msgs.isEmpty;
    return Scaffold(
      key: _scaffold,
      drawerEdgeDragWidth: 32,
      drawer: ChatDrawer(current: _cur, onSelect: _select),
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SizedBox(
            height: 52,
            child: Row(children: [
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Чаты',
                onPressed: () => _scaffold.currentState?.openDrawer(),
                icon: const CustomPaint(size: Size(22, 22), painter: _MenuIcon()),
              ),
              Expanded(
                child: Text(c?.title ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
              IconButton(tooltip: 'Новый чат', onPressed: () => _select(null), icon: const Icon(Icons.add_comment_outlined, size: 23)),
              const SizedBox(width: 4),
            ]),
          ),
          if (wide && empty) ...[
            const Spacer(),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(children: [
                  Text.rich(
                      TextSpan(children: [const TextSpan(text: 'Что соберём '), TextSpan(text: 'сегодня?', style: TextStyle(color: p.mut))]),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700, letterSpacing: -.6)),
                  const SizedBox(height: 22),
                  dock,
                ]),
              ),
            ),
            const Spacer(flex: 2),
          ] else ...[
            Expanded(
              child: GestureDetector(
                onTap: () => _focus.unfocus(),
                behavior: HitTestBehavior.translucent,
                child: empty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 30),
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            Text.rich(
                                TextSpan(children: [const TextSpan(text: 'Что соберём '), TextSpan(text: 'сегодня?', style: TextStyle(color: p.mut))]),
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -.4)),
                            const SizedBox(height: 8),
                            Text('Найти, поправить или создать компонент — просто напишите',
                                textAlign: TextAlign.center, style: TextStyle(color: p.mut, fontSize: 13)),
                          ]),
                        ),
                      )
                    : Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: wide ? 860 : double.infinity),
                          child: ListView.separated(
                            controller: _scroll,
                            padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
                            itemCount: c.msgs.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 14),
                            itemBuilder: (_, i) => _msg(c.msgs[i]),
                          ),
                        ),
                      ),
              ),
            ),
            Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: wide ? 860 : double.infinity), child: dock)),
          ],
        ]),
      ),
    );
  }

  Widget _msg(ChatMsg m) {
    final p = pal(context);
    final s = StoreScope.of(context);
    if (m.me) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .8),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(color: p.card2, borderRadius: const BorderRadius.only(topLeft: Radius.circular(18), topRight: Radius.circular(18), bottomLeft: Radius.circular(18), bottomRight: Radius.circular(6))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            if (m.images > 0) Text('📎 ${m.images} фото', style: TextStyle(color: p.mut, fontSize: 12.5)),
            if (m.text.isNotEmpty) Text(m.text, style: const TextStyle(fontSize: 15)),
          ]),
        ),
      );
    }
    final small = TextStyle(fontSize: 12, color: p.mut);
    final found = [for (final id in m.found) s.cat.byId(id)].whereType<Comp>().toList();
    if (m.text == 'make') {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [const _AiDot(), const SizedBox(width: 6), Text('Студия ИИ · скоро', style: small)]),
        const SizedBox(height: 6),
        const Text('Когда подключим ИИ: пойму, что нужно, соберу HTML и Dart только из токенов и компонентов Студии и покажу карточку с вариантами. Вы скажете «делаем» — сохраню в library/.',
            style: TextStyle(fontSize: 14, height: 1.45)),
      ]);
    }
    if (found.isEmpty) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [const _AiDot(), const SizedBox(width: 6), Flexible(child: Text('По «${m.text}» ничего нет', style: small))]),
        const SizedBox(height: 4),
        Text('Попробуйте другое слово или напишите, что создать.', style: TextStyle(fontSize: 14, color: p.mut)),
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [const _AiDot(), const SizedBox(width: 6), Text('Нашёл ${found.length}', style: small)]),
      const SizedBox(height: 8),
      CompGrid(found, open: _open, pad: EdgeInsets.zero),
    ]);
  }

  Widget _suggest(List<Comp> hits, dynamic p) {
    return Material(
      color: p.card,
      elevation: 10,
      shadowColor: Colors.black54,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: p.line)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final c in hits)
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _open(c),
              child: Padding(
                padding: const EdgeInsets.all(7),
                child: Row(children: [
                  ClipRRect(borderRadius: BorderRadius.circular(9), child: SizedBox(width: 38, height: 38, child: Preview(c, interactive: false))),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(c.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                      Text('${c.section} · ${variantsWord(c.variants.length)}', style: TextStyle(fontSize: 11.5, color: p.mut)),
                    ]),
                  ),
                  Icon(Icons.chevron_right_rounded, color: p.mut, size: 20),
                ]),
              ),
            ),
        ]),
      ),
    );
  }

  Widget _composer(dynamic p) {
    final has = _q.text.trim().isNotEmpty || _imgs.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
      child: Container(
        padding: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(colors: [Color(0xFFFB7185), Color(0xFFA78BFA), Color(0xFF60A5FA)]),
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(6, 2, 6, 6),
          decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(21)),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (_imgs.isNotEmpty)
              SizedBox(
                height: 56,
                child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(4, 6, 4, 0), children: [
                  for (var i = 0; i < _imgs.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Stack(children: [
                        ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.memory(_imgs[i], width: 50, height: 50, fit: BoxFit.cover)),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: GestureDetector(
                            onTap: () => setState(() => _imgs.removeAt(i)),
                            child: Container(
                                decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                                child: const Icon(Icons.close_rounded, size: 14, color: Colors.white)),
                          ),
                        ),
                      ]),
                    ),
                ]),
              ),
            TextField(
              controller: _q,
              focusNode: _focus,
              minLines: 1,
              maxLines: 5,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              onTap: () => setState(() {}),
              style: const TextStyle(fontSize: 15, height: 1.4),
              decoration: InputDecoration(
                hintText: 'Напишите, что найти или создать…',
                hintStyle: TextStyle(color: p.mut),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
              ),
            ),
            Row(children: [
              _round(Icons.add_rounded, _attach, p.mut),
              const Spacer(),
              _round(Icons.mic_none_rounded, () => toast(context, 'Голосовой ввод — скоро'), p.mut),
              const SizedBox(width: 2),
              GestureDetector(
                onTap: has ? _send : () => toast(context, 'Голосовой режим — скоро'),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(color: p.accent, shape: BoxShape.circle),
                  child: Icon(has ? Icons.arrow_upward_rounded : Icons.graphic_eq_rounded, size: 19, color: p.onAccent),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _round(IconData i, VoidCallback f, Color c) =>
      SizedBox(width: 34, height: 34, child: IconButton(padding: EdgeInsets.zero, onPressed: f, icon: Icon(i, size: 22, color: c)));
}

class _AiDot extends StatelessWidget {
  const _AiDot();
  @override
  Widget build(BuildContext context) => Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            gradient: const LinearGradient(colors: [Color(0xFFFB7185), Color(0xFFA78BFA), Color(0xFF60A5FA)])),
      );
}

/// Значок «две полоски»: длинная и короткая.
class _MenuIcon extends CustomPainter {
  const _MenuIcon();
  @override
  void paint(Canvas c, Size s) {
    final pt = Paint()
      ..color = const Color(0xFF8D929C)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    c.drawLine(Offset(3, s.height * .36), Offset(s.width - 3, s.height * .36), pt);
    c.drawLine(Offset(3, s.height * .66), Offset(s.width * .55, s.height * .66), pt);
  }
  @override
  bool shouldRepaint(_) => false;
}

/// Панель чатов: поиск, группы по датам, выбор нескольких, аккаунт снизу.
class ChatDrawer extends StatefulWidget {
  const ChatDrawer({super.key, required this.current, required this.onSelect});
  final String? current;
  final void Function(String?) onSelect;
  @override
  State<ChatDrawer> createState() => _ChatDrawerState();
}

class _ChatDrawerState extends State<ChatDrawer> {
  String _q = '';
  Set<String>? _sel;
  String? _hl;

  String _group(Chat c) {
    if (c.pin) return 'Закреплённые';
    final now = DateTime.now();
    final d = DateTime(now.year, now.month, now.day).difference(DateTime(c.at.year, c.at.month, c.at.day)).inDays;
    return d <= 0 ? 'Сегодня' : d == 1 ? 'Вчера' : d <= 7 ? '7 дней' : d <= 30 ? '30 дней' : 'Раньше';
  }

  Future<void> _menu(Chat c, Offset at) async {
    final s = StoreScope.read(context);
    final p = pal(context);
    haptic();
    setState(() => _hl = c.id);
    final size = MediaQuery.of(context).size;
    final r = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(size.width * .84 - 232, at.dy + 8, size.width * .16 + 12, 0),
      items: [
        _mi('ren', Icons.edit_outlined, 'Переименовать', p.ink),
        _mi('pin', Icons.push_pin_outlined, c.pin ? 'Открепить' : 'Закрепить', p.ink),
        _mi('sel', Icons.checklist_rounded, 'Выбрать несколько', p.ink),
        _mi('del', Icons.delete_outline_rounded, 'Удалить', p.bad),
      ],
    );
    if (!mounted) return;
    setState(() => _hl = null);
    switch (r) {
      case 'ren':
        final name = await _rename(c.title);
        if (name != null && name.trim().isNotEmpty) {
          c.title = name.trim();
          s.changed();
        }
      case 'pin':
        c.pin = !c.pin;
        s.changed();
        if (mounted) toast(context, c.pin ? 'Закреплено' : 'Откреплено');
      case 'sel':
        setState(() => _sel = {c.id});
      case 'del':
        if (c.id == widget.current) widget.onSelect(null);
        s.deleteChats({c.id});
        if (mounted) toast(context, 'Чат удалён');
    }
  }

  PopupMenuItem<String> _mi(String v, IconData i, String t, Color c) => PopupMenuItem(
        value: v,
        height: 46,
        child: Row(children: [Icon(i, size: 20, color: c), const SizedBox(width: 12), Text(t, style: TextStyle(color: c, fontSize: 15, fontWeight: FontWeight.w500))]),
      );

  Future<String?> _rename(String cur) {
    final t = TextEditingController(text: cur);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Переименовать', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        content: TextField(controller: t, autofocus: true, onSubmitted: (v) => Navigator.pop(ctx, v)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Отмена', style: TextStyle(color: pal(ctx).mut))),
          TextButton(onPressed: () => Navigator.pop(ctx, t.text), child: Text('Сохранить', style: TextStyle(color: pal(ctx).ink, fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final p = pal(context);
    final list = s.chats.where((c) => _q.isEmpty || c.title.toLowerCase().contains(_q.toLowerCase()) || c.msgs.any((m) => m.text.toLowerCase().contains(_q.toLowerCase()))).toList()
      ..sort((a, b) => b.at.compareTo(a.at));
    final groups = <String, List<Chat>>{};
    for (final g in ['Закреплённые', 'Сегодня', 'Вчера', '7 дней', '30 дней', 'Раньше']) {
      final l = list.where((c) => _group(c) == g).toList();
      if (l.isNotEmpty) groups[g] = l;
    }
    return Drawer(
      width: MediaQuery.of(context).size.width * .84,
      backgroundColor: p.bg,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Column(children: [
          Container(
            margin: const EdgeInsets.fromLTRB(12, 10, 12, 4),
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(22)),
            child: Row(children: [
              Icon(Icons.search_rounded, color: p.mut, size: 21),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _q = v),
                  style: const TextStyle(fontSize: 15),
                  decoration: InputDecoration(hintText: 'Поиск в чатах…', hintStyle: TextStyle(color: p.mut), border: InputBorder.none, isDense: true),
                ),
              ),
            ]),
          ),
          Expanded(
            child: groups.isEmpty
                ? Center(child: Text(s.chats.isEmpty ? 'Пока нет чатов' : 'Ничего не нашлось', style: TextStyle(color: p.mut)))
                : ListView(padding: const EdgeInsets.fromLTRB(6, 0, 6, 8), children: [
                    for (final (i, g) in groups.entries.indexed) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 4, 2),
                        child: Row(children: [
                          Expanded(child: Text(g.key, style: TextStyle(fontSize: 12.5, color: p.mut, fontWeight: FontWeight.w500))),
                          if (i == 0 && _sel == null)
                            SizedBox(
                              width: 32,
                              height: 28,
                              child: IconButton(
                                  padding: EdgeInsets.zero,
                                  tooltip: 'Выбрать',
                                  onPressed: () => setState(() => _sel = {}),
                                  icon: Icon(Icons.checklist_rounded, size: 19, color: p.mut)),
                            ),
                        ]),
                      ),
                      for (final c in g.value) _item(c, p),
                    ],
                  ]),
          ),
          Container(
            decoration: BoxDecoration(border: Border(top: BorderSide(color: p.line))),
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
            child: _sel != null
                ? Row(children: [
                    Expanded(child: _barBtn('Отмена', p.card, p.ink, () => setState(() => _sel = null))),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _barBtn('Удалить${_sel!.isEmpty ? '' : ' (${_sel!.length})'}', p.bad.withValues(alpha: _sel!.isEmpty ? .4 : 1), Colors.white, () {
                        if (_sel!.isEmpty) return;
                        final n = _sel!.length;
                        if (_sel!.contains(widget.current)) widget.onSelect(null);
                        s.deleteChats(_sel!);
                        setState(() => _sel = null);
                        toast(context, 'Удалено: $n');
                      }),
                    ),
                  ])
                : InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => accountSheet(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                      child: Row(children: [
                        Avatar(s.account, size: 34),
                        const SizedBox(width: 10),
                        Expanded(child: Text(s.account, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15))),
                        Icon(Icons.more_horiz_rounded, color: p.mut),
                        const SizedBox(width: 6),
                      ]),
                    ),
                  ),
          ),
        ]),
      ),
    );
  }

  Widget _barBtn(String t, Color bg, Color fg, VoidCallback f) => Material(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: f,
          child: SizedBox(height: 44, child: Center(child: Text(t, style: TextStyle(color: fg, fontWeight: FontWeight.w600)))),
        ),
      );

  Widget _item(Chat c, dynamic p) {
    final on = c.id == widget.current || c.id == _hl;
    final sel = _sel;
    return GestureDetector(
      onLongPressStart: sel != null ? null : (d) => _menu(c, d.globalPosition),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 1),
        child: Material(
          color: on ? p.card : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              if (sel != null) {
                setState(() => sel.contains(c.id) ? sel.remove(c.id) : sel.add(c.id));
              } else {
                widget.onSelect(c.id);
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              child: Row(children: [
                if (sel != null) ...[
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: sel.contains(c.id) ? p.accent : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: sel.contains(c.id) ? p.accent : p.mut, width: 1.5),
                    ),
                    child: sel.contains(c.id) ? Icon(Icons.check_rounded, size: 15, color: p.onAccent) : null,
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(child: Text(c.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15))),
                if (c.pin && sel == null) Icon(Icons.push_pin_outlined, size: 15, color: p.mut),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

