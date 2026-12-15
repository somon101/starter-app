// Пригласить в команду: поле с метками людей и кнопка «Пригласить», плашка со ссылкой и список участников. Нужен tokens.dart.
// Enter или запятая добавляют метку, крестик и Backspace убирают. Неверная почта — красная метка и подсказка.
// У каждого участника состояние (в сети, отошёл, неактивен) и меню «⋮». На узком экране состояние — цветная точка с подсказкой.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'tokens.dart';

enum TeamInviteState { ok, empty, err, sent }

Color _mix(Color a, Color b, double pa) => Color.lerp(b, a, pa)!;

String _ini(String n) => n.split(' ').where((w) => w.isNotEmpty).map((w) => w.characters.first).join().characters.take(2).toString();

bool _okMail(String v) => !v.contains('@') || RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v);

enum _St { on, a1, a2, off, inv }

class _Mem {
  _Mem(this.name, this.mail, this.st, this.ac, {this.fresh = false}) : id = _n++;
  static int _n = 0;
  final int id;
  final String name, mail;
  final _St st;
  final int ac;
  final bool fresh;
  bool out = false;
}

class TeamInvite extends StatefulWidget {
  const TeamInvite({super.key, this.state = TeamInviteState.ok, this.shareLink = 'https://studio.example/share/a1b2c3', this.onInvite});
  final TeamInviteState state;
  final String shareLink;
  final ValueChanged<List<String>>? onInvite;
  @override
  State<TeamInvite> createState() => _TeamInviteState();
}

class _TeamInviteState extends State<TeamInvite> {
  final _inp = TextEditingController();
  final _focus = FocusNode();
  final _list = ScrollController();
  final _cardKey = GlobalKey();
  final _menuGroup = Object();
  var _chips = <String>[];
  var _mem = <_Mem>[];
  String _note = '';
  String _noteKind = '';
  bool _copied = false;
  int? _menuFor;
  Offset _menuAt = Offset.zero;
  bool _menuUp = false;

  @override
  void initState() {
    super.initState();
    _load();
    _focus.addListener(() => setState(() {}));
  }

  void _load() {
    final k = widget.state;
    _chips = k == TeamInviteState.ok ? ['Ричард Вин'] : k == TeamInviteState.err ? ['tim@mail'] : [];
    const mb = [('Арина Фомина', 'arina@company.ru', _St.on), ('Юлия Ланина', 'yulia@company.ru', _St.a1), ('Роман Седов', 'roman@company.ru', _St.a2), ('Фёдор Юрин', 'fedor@company.ru', _St.off)];
    _mem = [for (var i = 0; i < mb.length; i++) _Mem(mb[i].$1, mb[i].$2, mb[i].$3, i)];
    if (k == TeamInviteState.sent) _mem.insert(0, _Mem('Ричард Вин', 'richard@company.ru', _St.inv, 4));
    _inp.text = k == TeamInviteState.ok ? 'Тим' : '';
    _note = k == TeamInviteState.sent ? 'Приглашение отправлено: Ричард Вин' : '';
    _noteKind = k == TeamInviteState.sent ? 'ok' : '';
    _menuFor = null;
    _chipsChanged();
  }

  @override
  void didUpdateWidget(TeamInvite o) {
    super.didUpdateWidget(o);
    if (o.state != widget.state) _load();
  }

  @override
  void dispose() {
    _inp.dispose();
    _focus.dispose();
    _list.dispose();
    super.dispose();
  }

  String? get _bad => _chips.where((n) => !_okMail(n)).firstOrNull;
  bool get _canGo => _bad == null && (_chips.isNotEmpty || _inp.text.trim().isNotEmpty);

  void _chipsChanged() {
    final b = _bad;
    if (b != null) {
      _note = 'Проверьте адрес: $b';
      _noteKind = 'bad';
    } else if (_noteKind == 'bad') {
      _note = '';
      _noteKind = '';
    }
  }

  void _add() {
    var v = _inp.text.trim();
    if (v.endsWith(',')) v = v.substring(0, v.length - 1).trim();
    if (v.isEmpty) return;
    _chips.add(v);
    _inp.clear();
    _chipsChanged();
  }

  void _go() {
    setState(() {
      _add();
      if (_chips.isEmpty || _bad != null) return;
      final sent = [..._chips];
      _chips.clear();
      for (var j = 0; j < sent.length; j++) {
        final n = sent[j];
        _mem.insert(0, _Mem(n, n.contains('@') ? n : '${n.split(' ').first.toLowerCase()}@company.ru', _St.inv, (j + 4) % 6, fresh: true));
      }
      _note = 'Приглашение отправлено: ${sent.join(', ')}';
      _noteKind = 'ok';
      widget.onInvite?.call(sent);
    });
    if (_list.hasClients) _list.jumpTo(0);
  }

  void _copy() {
    Clipboard.setData(ClipboardData(text: widget.shareLink)).catchError((_) {});
    setState(() => _copied = true);
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  void _openMenu(int id, BuildContext btn) {
    if (_menuFor != null) {
      setState(() => _menuFor = null);
      return;
    }
    final card = _cardKey.currentContext?.findRenderObject() as RenderBox?;
    final b = btn.findRenderObject() as RenderBox?;
    if (card == null || b == null) return;
    final tl = b.localToGlobal(Offset.zero, ancestor: card);
    final br = tl + Offset(b.size.width, b.size.height);
    var top = br.dy + 4;
    _menuUp = top + 140 > card.size.height;
    if (_menuUp) top = tl.dy - 140;
    setState(() {
      _menuFor = id;
      _menuAt = Offset(card.size.width - br.dx, top);
    });
  }

  void _menuAct(String a) {
    final m = _mem.where((x) => x.id == _menuFor).firstOrNull;
    setState(() => _menuFor = null);
    if (m == null) return;
    if (a == 'rm') {
      setState(() => m.out = true);
      Future.delayed(const Duration(milliseconds: 250), () {
        if (mounted) setState(() => _mem.remove(m));
      });
    } else {
      setState(() {
        _note = a == 'adm' ? '${m.name} теперь админ' : 'Приглашение отправлено ещё раз: ${m.name}';
        _noteKind = 'ok';
      });
    }
  }

  static const _x = '<path d="M6 6l12 12M18 6L6 18"/>';
  static const _lnk = '<path d="M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1"/><path d="M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1"/>';
  static const _err = '<circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/>';
  static const _ok = '<path d="M5 12.5l4.5 4.5L19 7.5"/>';
  static const _vmore = '<path d="M12 5h.01M12 12h.01M12 19h.01" stroke-width="3"/>';
  static const _tr = '<path d="M4 7h16M9 7V5h6v2M6.5 7l1 13h9l1-13M10 11v5M14 11v5"/>';

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final ac = [p.blue, p.pink, p.teal, p.orange, p.plan, p.cyan];
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: LayoutBuilder(builder: (context, c) {
          final w = c.maxWidth;
          final dots = w <= 380, tiny = w <= 330;
          return Container(
            key: _cardKey,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: p.line),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .22), blurRadius: 44, offset: const Offset(0, 20))],
            ),
            child: Stack(children: [
              Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 14),
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
                  child: Row(children: [
                    Expanded(child: Text('Пригласить в команду', style: TextStyle(fontSize: tiny ? 17 : 18, fontWeight: FontWeight.w600, height: 1.5, color: p.ink))),
                    const SizedBox(width: 10),
                    _XBtn(
                      icon: _x,
                      label: 'Закрыть',
                      onTap: () => setState(() {
                        _chips.clear();
                        _inp.clear();
                        _note = '';
                        _noteKind = '';
                      }),
                    ),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    _inputRow(p, ac, dots, tiny),
                    const SizedBox(height: 6),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 17),
                      child: Padding(
                        padding: const EdgeInsets.only(left: 14),
                        child: Text(_note, style: TextStyle(fontSize: 12.5, height: 1.35, color: _noteKind == 'bad' ? p.bad : _noteKind == 'ok' ? p.ok : p.mut)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _linkBox(p),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 252,
                      child: _mem.isEmpty
                          ? Center(
                              child: Column(mainAxisSize: MainAxisSize.min, children: [
                                Text('0 участников', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, height: 1.5, color: p.ink)),
                                const SizedBox(height: 4),
                                Text('Пригласите людей по имени или почте', textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, height: 1.5, color: p.mut)),
                              ]),
                            )
                          : ScrollConfiguration(
                              behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
                              child: ListView(
                                controller: _list,
                                padding: EdgeInsets.zero,
                                children: [
                                  for (final m in _mem)
                                    _MemRow(
                                      key: ValueKey(m.id),
                                      m: m,
                                      color: ac[m.ac],
                                      dots: dots,
                                      tiny: tiny,
                                      menuGroup: _menuGroup,
                                      onMore: (ctx) => _openMenu(m.id, ctx),
                                      vmore: _vmore,
                                      err: _err,
                                    ),
                                ],
                              ),
                            ),
                    ),
                  ]),
                ),
              ]),
              if (_menuFor != null)
                Positioned(
                  right: _menuAt.dx,
                  top: _menuAt.dy,
                  child: TapRegion(
                    groupId: _menuGroup,
                    onTapOutside: (_) => setState(() => _menuFor = null),
                    child: _Menu(onAct: _menuAct, trash: _tr),
                  ),
                ),
            ]),
          );
        }),
      ),
    );
  }

  Widget _inputRow(Pal p, List<Color> ac, bool dots, bool tiny) {
    final box = LayoutBuilder(builder: (context, c) {
      final inner = c.maxWidth - 2 - 5 - 12;
      final base = DefaultTextStyle.of(context).style.merge(const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, height: 1.2));
      final scale = MediaQuery.textScalerOf(context);
      // где кончается последняя строка меток: поле ввода занимает остаток, если в нём хотя бы 60 px
      var x = 0.0;
      for (final n in _chips) {
        final tw = (TextPainter(text: TextSpan(text: n, style: base), textDirection: TextDirection.ltr, textScaler: scale)..layout()).width;
        final cw = (tw + 71).clamp(0, inner).toDouble();
        if (x > 0 && x + cw > inner) x = 0;
        x += cw + 6;
        if (x >= inner) x = 0;
      }
      final rest = inner - x;
      final iw = rest >= 60 ? rest : inner;
      final chips = [
        for (var i = 0; i < _chips.length; i++)
          _Chip(
            name: _chips[i],
            bad: !_okMail(_chips[i]),
            color: ac[(i + 4) % 6],
            tiny: tiny,
            onRemove: () => setState(() {
              _chips.removeAt(i);
              _chipsChanged();
            }),
          ),
      ];
      final field = SizedBox(
        width: iw,
        height: 34,
        child: Focus(
          onKeyEvent: (_, e) {
            if (e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.backspace && _inp.text.isEmpty && _chips.isNotEmpty) {
              setState(() {
                _chips.removeLast();
                _chipsChanged();
              });
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Center(
              child: TextField(
                controller: _inp,
                focusNode: _focus,
                cursorColor: p.ink,
                onChanged: (v) => setState(() {
                  if (v.endsWith(',')) _add();
                }),
                onSubmitted: (_) {
                  setState(_add);
                  _focus.requestFocus();
                },
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500, color: p.ink),
                decoration: InputDecoration.collapsed(hintText: 'Имя или почта', hintStyle: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500, color: p.mut)),
              ),
            ),
          ),
        ),
      );
      final content = Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [...chips, field]);
      return MouseRegion(
        cursor: SystemMouseCursors.text,
        child: GestureDetector(
          onTap: () => _focus.requestFocus(),
          child: Container(
            constraints: BoxConstraints(minHeight: 46, maxHeight: tiny ? double.infinity : 96),
            padding: const EdgeInsets.fromLTRB(5, 5, 12, 5),
            decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(24), border: Border.all(color: _focus.hasFocus ? p.blue : p.line)),
            child: tiny ? content : SingleChildScrollView(child: content),
          ),
        ),
      );
    });
    final go = MouseRegion(
      cursor: _canGo ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: _canGo ? _go : null,
        child: Opacity(
          opacity: _canGo ? 1 : .4,
          child: Container(
            height: 46,
            padding: EdgeInsets.symmetric(horizontal: dots ? 14 : 18),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: p.accent, borderRadius: BorderRadius.circular(99)),
            child: Text('Пригласить', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: p.onAccent)),
          ),
        ),
      ),
    );
    if (tiny) return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [box, const SizedBox(height: 8), go]);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: box), const SizedBox(width: 8), go]);
  }

  Widget _linkBox(Pal p) {
    final icon = SizedBox(
      width: 46,
      height: 46,
      child: Stack(children: [
        Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, color: p.card, border: Border.all(color: p.line)),
          child: _Ico(_lnk, size: 19, color: p.ink),
        ),
        Positioned(
          right: 2,
          top: 2,
          child: Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: p.bad, boxShadow: [BoxShadow(color: p.card2, spreadRadius: 2)])),
        ),
      ]),
    );
    final text = Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Text('Ссылка для доступа готова', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, height: 1.3, color: p.ink)),
      Text('Получите ссылку и поделитесь файлом', style: TextStyle(fontSize: 12.5, height: 1.35, color: p.mut)),
    ]);
    final btn = _Ghost(
      onTap: _copy,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (_copied) ...[_Ico(_ok, size: 15, stroke: 2.2, color: p.ok), const SizedBox(width: 6)],
        Text(_copied ? 'Скопировано' : 'Получить ссылку', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: p.ink)),
      ]),
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(18), border: Border.all(color: p.line)),
      child: LayoutBuilder(builder: (context, c) {
        // как flex-wrap: значок и текст (не уже 160) в строку, кнопка справа; не влезла — кнопка ниже, справа
        final base = DefaultTextStyle.of(context).style.merge(const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600));
        final bw = (TextPainter(text: TextSpan(text: 'Получить ссылку', style: base), textDirection: TextDirection.ltr, textScaler: MediaQuery.textScalerOf(context))..layout()).width + 30;
        final one = 46 + 14 + 160 + 14 + bw <= c.maxWidth;
        if (one) return Row(children: [icon, const SizedBox(width: 14), Expanded(child: text), const SizedBox(width: 14), btn]);
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [icon, const SizedBox(width: 14), Expanded(child: text)]),
          const SizedBox(height: 10),
          Align(alignment: Alignment.centerRight, child: btn),
        ]);
      }),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.name, required this.bad, required this.color, required this.tiny, required this.onRemove});
  final String name;
  final bool bad, tiny;
  final Color color;
  final VoidCallback onRemove;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final a = bad ? p.bad : color;
    return Container(
      constraints: const BoxConstraints(minHeight: 34),
      padding: const EdgeInsets.fromLTRB(3, 0, 4, 0),
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(99), border: Border.all(color: bad ? p.bad : p.line)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        _Av(text: bad ? '!' : _ini(name), color: a, size: 26, font: 10.5),
        const SizedBox(width: 6),
        Flexible(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Text(name, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, height: 1.2, color: bad ? p.bad : p.ink)),
          ),
        ),
        const SizedBox(width: 6),
        Semantics(
          button: true,
          label: 'Убрать $name',
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: onRemove,
              child: SizedBox(width: 24, height: 24, child: Center(child: _Ico(_TeamInviteState._x, size: 14, color: p.mut))),
            ),
          ),
        ),
      ]),
    );
  }
}

class _MemRow extends StatefulWidget {
  const _MemRow({super.key, required this.m, required this.color, required this.dots, required this.tiny, required this.menuGroup, required this.onMore, required this.vmore, required this.err});
  final _Mem m;
  final Color color;
  final bool dots, tiny;
  final Object menuGroup;
  final void Function(BuildContext) onMore;
  final String vmore, err;
  @override
  State<_MemRow> createState() => _MemRowState();
}

class _MemRowState extends State<_MemRow> with SingleTickerProviderStateMixin {
  late final AnimationController _in = AnimationController(vsync: this, duration: const Duration(milliseconds: 300), value: widget.m.fresh ? 0 : 1)..forward();
  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final m = widget.m;
    final (c, t) = switch (m.st) {
      _St.on => (p.ok, 'В сети'),
      _St.a1 => (p.run, 'Отошла (2 мин)'),
      _St.a2 => (p.run, 'Отошёл (2 дня)'),
      _St.off => (p.bad, 'Неактивен (1 год)'),
      _St.inv => (p.mut, 'Приглашён'),
    };
    final status = Tooltip(
      message: t,
      child: widget.dots
          ? Container(width: 9, height: 9, decoration: BoxDecoration(shape: BoxShape.circle, color: c))
          : Row(mainAxisSize: MainAxisSize.min, children: [
              if (m.st == _St.off) ...[_Ico(widget.err, size: 15, color: c), const SizedBox(width: 6)],
              Text(t, maxLines: 1, softWrap: false, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c)),
            ]),
    );
    final row = Container(
      constraints: BoxConstraints(minHeight: widget.tiny ? 62 : 62, maxHeight: widget.tiny ? double.infinity : 62),
      padding: EdgeInsets.symmetric(vertical: widget.tiny ? 8 : 0),
      child: Row(children: [
        _Av(text: _ini(m.name), color: widget.color, size: 40, font: 14),
        const SizedBox(width: 12),
        Expanded(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m.name, style: TextStyle(fontSize: widget.tiny ? 14 : 14.5, fontWeight: FontWeight.w500, height: 1.3, color: p.ink)),
            Text(m.mail, style: TextStyle(fontSize: widget.tiny ? 12 : 12.5, height: 1.3, color: p.mut)),
          ]),
        ),
        const SizedBox(width: 12),
        status,
        const SizedBox(width: 12),
        TapRegion(
          groupId: widget.menuGroup,
          child: Builder(
            builder: (bc) => Semantics(
              button: true,
              label: 'Действия: ${m.name}',
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => widget.onMore(bc),
                  child: Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: p.card, border: Border.all(color: p.line)),
                    child: _Ico(widget.vmore, size: 16, color: p.ink),
                  ),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      alignment: Alignment.topCenter,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: m.out ? 0 : 1,
        child: m.out
            ? const SizedBox(width: double.infinity)
            : AnimatedBuilder(
                animation: _in,
                builder: (_, ch) => Opacity(opacity: _in.value, child: Transform.translate(offset: Offset(0, -4 * (1 - Curves.easeOut.transform(_in.value))), child: ch)),
                child: row,
              ),
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({required this.onAct, required this.trash});
  final ValueChanged<String> onAct;
  final String trash;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      builder: (_, v, ch) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, -4 * (1 - v)), child: ch)),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.line),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .3), blurRadius: 34, offset: const Offset(0, 14))],
        ),
        child: IntrinsicWidth(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            _MenuBtn(label: 'Сделать админом', onTap: () => onAct('adm')),
            const SizedBox(height: 2),
            _MenuBtn(label: 'Отправить ещё раз', onTap: () => onAct('re')),
            const SizedBox(height: 2),
            _MenuBtn(label: 'Убрать из команды', icon: trash, bad: true, onTap: () => onAct('rm')),
          ]),
        ),
      ),
    );
  }
}

class _MenuBtn extends StatefulWidget {
  const _MenuBtn({required this.label, required this.onTap, this.icon, this.bad = false});
  final String label;
  final String? icon;
  final bool bad;
  final VoidCallback onTap;
  @override
  State<_MenuBtn> createState() => _MenuBtnState();
}

class _MenuBtnState extends State<_MenuBtn> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final c = widget.bad ? p.bad : p.ink;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(9), color: _h ? (widget.bad ? p.bad.withValues(alpha: .12) : p.ink.withValues(alpha: .07)) : null),
          child: Row(children: [
            if (widget.icon != null) ...[_Ico(widget.icon!, size: 17, color: c), const SizedBox(width: 10)],
            Text(widget.label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c)),
          ]),
        ),
      ),
    );
  }
}

class _Av extends StatelessWidget {
  const _Av({required this.text, required this.color, required this.size, required this.font});
  final String text;
  final Color color;
  final double size, font;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(begin: const Alignment(-.5, -.87), end: const Alignment(.5, .87), colors: [_mix(color, Colors.white, .7), color]),
        ),
        child: Text(text, style: TextStyle(fontSize: font, fontWeight: FontWeight.w700, height: 1, color: Colors.white)),
      );
}

class _Ghost extends StatefulWidget {
  const _Ghost({required this.child, required this.onTap});
  final Widget child;
  final VoidCallback onTap;
  @override
  State<_Ghost> createState() => _GhostState();
}

class _GhostState extends State<_Ghost> {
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
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: _h ? _mix(p.card, p.ink, .9) : p.card, borderRadius: BorderRadius.circular(99), border: Border.all(color: p.line)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [widget.child]),
        ),
      ),
    );
  }
}
class _XBtn extends StatefulWidget {
  const _XBtn({required this.icon, required this.label, required this.onTap});
  final String icon, label;
  final VoidCallback onTap;
  @override
  State<_XBtn> createState() => _XBtnState();
}

class _XBtnState extends State<_XBtn> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Semantics(
      button: true,
      label: widget.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _h = true),
        onExit: (_) => setState(() => _h = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(9), color: _h ? p.ink.withValues(alpha: .07) : null),
            child: _Ico(widget.icon, size: 18, color: _h ? p.ink : p.mut),
          ),
        ),
      ),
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
