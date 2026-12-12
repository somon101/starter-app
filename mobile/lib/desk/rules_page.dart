// Студия для ПК: «Правила студии» — как в старой версии (Electron): карточки правил,
// раскрытие, «Изменить», подпункты, порядок, «+ Правило», отправка в GitHub.
import 'package:flutter/material.dart';
import '../gen/tokens.dart';
import '../ui.dart';
import 'kit.dart';
import 'repo.dart';

/// `код` и **жирный** внутри текста правила
TextSpan inl(Pal p, String s, TextStyle base) {
  final out = <InlineSpan>[];
  final re = RegExp(r'`([^`]+)`|\*\*([^*]+)\*\*');
  var i = 0;
  for (final m in re.allMatches(s)) {
    if (m.start > i) out.add(TextSpan(text: s.substring(i, m.start)));
    if (m.group(1) != null) {
      out.add(WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
          decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(6)),
          child: Text(m.group(1)!, style: monoFont.copyWith(fontSize: 13, color: p.ink)),
        ),
      ));
    } else {
      out.add(TextSpan(text: m.group(2), style: TextStyle(fontWeight: FontWeight.w700, color: p.ink)));
    }
    i = m.end;
  }
  if (i < s.length) out.add(TextSpan(text: s.substring(i)));
  return TextSpan(style: base, children: out);
}

class DeskRulesPage extends StatefulWidget {
  const DeskRulesPage({super.key});
  @override
  State<DeskRulesPage> createState() => _DeskRulesPageState();
}

class _DeskRulesPageState extends State<DeskRulesPage> {
  final open = <String>{'0.0'};
  String? edit;
  bool pushing = false;
  final d = Desk.i;

  Future<bool> _save(RulesDoc doc, [String? msg]) async {
    final e = await d.saveRules(doc);
    if (!mounted) return false;
    if (e != null) {
      toast(context, 'Не сохранилось: $e');
      return false;
    }
    if (msg != null) toast(context, msg);
    return true;
  }

  Future<void> _move(int si, int ri, int dir) async {
    final doc = d.rules.copy(), list = doc.sections[si].rules, to = ri + dir;
    if (to < 0 || to >= list.length) return;
    final t = list[ri];
    list[ri] = list[to];
    list[to] = t;
    setState(() {
      open.remove('$si.$ri');
      open.add('$si.$to');
    });
    await _save(doc);
  }

  Future<void> _newRule() async {
    final secs = d.rules.sections;
    await deskDialog(context, (c, set) => _RuleForm(
          draft: RRule('', '', []),
          sections: [for (final s in secs) s.name],
          onCancel: () => Navigator.pop(c),
          onSave: (r, sec, secName) async {
            final doc = d.rules.copy();
            int si;
            if (sec < 0) {
              final n = secName.trim();
              if (n.isEmpty) return 'Напишите название раздела.';
              doc.sections.add(RSection(n, [], []));
              si = doc.sections.length - 1;
            } else {
              si = sec;
            }
            doc.sections[si].rules.add(r);
            if (await _save(doc, 'Правило «${r.t}» добавлено') && c.mounted) {
              Navigator.pop(c);
              setState(() => open.add('$si.${doc.sections[si].rules.length - 1}'));
            }
            return null;
          },
        ), width: 640);
  }

  @override
  void dispose() {
    d.holds.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // пока правится правило, обновление само не принимается
    edit != null ? d.holds.add(this) : d.holds.remove(this);
    final p = dp(context);
    return ListenableBuilder(
      listenable: d,
      builder: (context, _) {
        final doc = d.rules;
        var n = 0;
        return Column(children: [
          DTop('Правила студии', help: 'rules', actions: [
            if (d.canEdit) DPill('Правило', icon: Icons.add_rounded, acc: true, onTap: _newRule),
          ]),
          Expanded(
            child: Stack(children: [
              ListView(
                padding: const EdgeInsets.fromLTRB(32, 20, 32, 90),
                children: [
                  Align(
                    alignment: Alignment.topLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 980),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        if (doc.sections.isEmpty)
                          Text('Правил пока нет.', style: TextStyle(color: p.mut)),
                        for (var si = 0; si < doc.sections.length; si++) ...[
                          Padding(
                            padding: EdgeInsets.fromLTRB(6, si == 0 ? 0 : 18, 6, 4),
                            child: Row(children: [
                              Expanded(child: Text(doc.sections[si].name, style: TextStyle(fontSize: 13, color: p.mut, fontWeight: FontWeight.w600))),
                              Text('${doc.sections[si].rules.length}', style: TextStyle(fontSize: 13, color: p.mut, fontWeight: FontWeight.w500)),
                            ]),
                          ),
                          const SizedBox(height: 10),
                          if (doc.sections[si].intro.isNotEmpty) ...[
                            Text.rich(inl(p, doc.sections[si].intro.join(' '), TextStyle(fontSize: 13, color: p.mut, height: 1.5))),
                            const SizedBox(height: 10),
                          ],
                          if (doc.sections[si].rules.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(28),
                              decoration: BoxDecoration(border: Border.all(color: p.line), borderRadius: BorderRadius.circular(20)),
                              child: Text('0 правил в разделе. Нажмите «+ Правило» вверху справа.', textAlign: TextAlign.center, style: TextStyle(color: p.mut)),
                            ),
                          for (var ri = 0; ri < doc.sections[si].rules.length; ri++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _ruleCard(p, si, ri, ++n),
                            ),
                        ],
                      ]),
                    ),
                  ),
                ],
              ),
              if (d.rulesDirty && d.git)
                Positioned(
                  left: 32,
                  bottom: 16,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: (MediaQuery.sizeOf(context).width - 64).clamp(200, 980)),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(18, 10, 10, 10),
                      decoration: BoxDecoration(
                        color: p.card2,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: p.line),
                        boxShadow: const [BoxShadow(color: Color(0x88000000), blurRadius: 30, offset: Offset(0, 12))],
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Flexible(child: Text('Правила изменены. Агенты в GitHub увидят их после отправки.', style: TextStyle(fontSize: 14, color: p.mut))),
                        const SizedBox(width: 12),
                        DPill('Отправить в GitHub', icon: Icons.arrow_upward_rounded, acc: true, onTap: pushing
                            ? null
                            : () async {
                                setState(() => pushing = true);
                                final e = await d.pushRules();
                                if (!mounted) return;
                                setState(() => pushing = false);
                                toast(this.context, e == null ? 'Правила отправлены в GitHub' : e.isEmpty ? 'Нечего отправлять: всё уже в GitHub' : 'Ошибка: $e');
                              }),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
        ]);
      },
    );
  }

  Widget _ruleCard(Pal p, int si, int ri, int n) {
    final r = d.rules.sections[si].rules[ri], k = '$si.$ri', editing = edit == k, isOpen = open.contains(k) || editing;
    return _Hover(builder: (hover) {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: hover || isOpen ? const Color(0x30FFFFFF) : p.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          InkWell(
            onTap: editing ? null : () => setState(() => open.contains(k) ? open.remove(k) : open.add(k)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 12, 8),
                child: Row(children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isOpen ? p.accent : p.card2,
                      shape: BoxShape.circle,
                      border: Border.all(color: isOpen ? Colors.transparent : p.line),
                    ),
                    child: Text('$n', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: isOpen ? p.onAccent : p.mut)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(r.t, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: p.ink))),
                  if (r.s.isNotEmpty) ...[
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(999)),
                      child: Text('${r.s.length} подп.', style: TextStyle(fontSize: 12, color: p.mut)),
                    ),
                  ],
                  if (d.canEdit && !editing) ...[
                    const SizedBox(width: 12),
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 180),
                      opacity: isOpen ? 1 : 0,
                      child: IgnorePointer(
                        ignoring: !isOpen,
                        child: DPill('Изменить', sm: true, icon: Icons.edit_outlined, onTap: () => setState(() => edit = k)),
                      ),
                    ),
                  ],
                  const SizedBox(width: 12),
                  AnimatedRotation(
                    turns: isOpen ? .5 : 0,
                    duration: const Duration(milliseconds: 220),
                    curve: const Cubic(.2, .9, .3, 1.1),
                    child: Icon(Icons.expand_more_rounded, size: 20, color: p.mut),
                  ),
                ]),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: const Cubic(.2, .9, .3, 1.1),
            alignment: Alignment.topCenter,
            child: !isOpen
                ? const SizedBox(width: double.infinity)
                : editing
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        child: _RuleForm(
                          key: ValueKey('f$k'),
                          draft: r.copy(),
                          onCancel: () => setState(() => edit = null),
                          onDelete: () async {
                            final ok = await _confirm('Удалить правило «${r.t}»?');
                            if (!ok) return;
                            final doc = d.rules.copy();
                            doc.sections[si].rules.removeAt(ri);
                            setState(() {
                              edit = null;
                              open.clear();
                            });
                            await _save(doc, 'Правило «${r.t}» удалено');
                          },
                          onSave: (nr, _, __) async {
                            final doc = d.rules.copy();
                            doc.sections[si].rules[ri] = nr;
                            if (await _save(doc)) setState(() => edit = null);
                            return null;
                          },
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(56, 0, 16, 14),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          if (r.x.isNotEmpty) Text.rich(inl(p, r.x, TextStyle(fontSize: 15, color: p.mut, height: 1.5))),
                          if (r.s.isNotEmpty) ...[
                            if (r.x.isNotEmpty) const SizedBox(height: 10),
                            for (final x in r.s)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Container(margin: const EdgeInsets.only(top: 9, right: 10), width: 6, height: 6, decoration: BoxDecoration(color: p.mut, shape: BoxShape.circle)),
                                  Expanded(child: Text.rich(inl(p, x, TextStyle(fontSize: 15, color: p.ink, height: 1.5)))),
                                ]),
                              ),
                          ],
                          if (d.canEdit) ...[
                            const SizedBox(height: 10),
                            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                              DIcb(Icons.expand_less_rounded, tip: 'Выше', onTap: () => _move(si, ri, -1)),
                              const SizedBox(width: 8),
                              DIcb(Icons.expand_more_rounded, tip: 'Ниже', onTap: () => _move(si, ri, 1)),
                            ]),
                          ],
                        ]),
                      ),
          ),
        ]),
      );
    });
  }

  Future<bool> _confirm(String q) async {
    final r = await deskDialog<bool>(context, (c, set) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          dlgTitle(c, q),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            DPill('Отмена', onTap: () => Navigator.pop(c, false)),
            const SizedBox(width: 8),
            DPill('Удалить', bad: true, onTap: () => Navigator.pop(c, true)),
          ]),
        ]), width: 440);
    return r == true;
  }
}

class _Hover extends StatefulWidget {
  const _Hover({required this.builder});
  final Widget Function(bool hover) builder;
  @override
  State<_Hover> createState() => _HoverState();
}

class _HoverState extends State<_Hover> {
  bool h = false;
  @override
  Widget build(BuildContext context) => MouseRegion(onEnter: (_) => setState(() => h = true), onExit: (_) => setState(() => h = false), child: widget.builder(h));
}

/// Форма правила (form.red): раздел (только для нового), заголовок, пояснение, подпункты.
class _RuleForm extends StatefulWidget {
  const _RuleForm({super.key, required this.draft, required this.onSave, required this.onCancel, this.onDelete, this.sections});
  final RRule draft;
  final List<String>? sections; // есть — значит новое правило
  final Future<String?> Function(RRule r, int sec, String secName) onSave;
  final VoidCallback onCancel;
  final VoidCallback? onDelete;
  @override
  State<_RuleForm> createState() => _RuleFormState();
}

class _RuleFormState extends State<_RuleForm> {
  late final t = TextEditingController(text: widget.draft.t);
  late final x = TextEditingController(text: widget.draft.x);
  late final subs = [for (final s in widget.draft.s) TextEditingController(text: s)];
  final secName = TextEditingController();
  final subFocus = <FocusNode>[];
  int sec = 0;
  String err = '';
  bool busy = false;

  @override
  void dispose() {
    for (final c in [t, x, secName, ...subs]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _label(Pal p, String s) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(s, style: TextStyle(fontSize: 13, color: p.mut)));

  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    final isNew = widget.sections != null;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (isNew) ...[
        dlgTitle(context, 'Новое правило'),
        _label(p, 'Раздел'),
        DropdownButtonFormField<int>(
          initialValue: sec,
          isExpanded: true,
          dropdownColor: p.card2,
          borderRadius: BorderRadius.circular(15),
          decoration: deskField(p),
          items: [
            for (var i = 0; i < widget.sections!.length; i++) DropdownMenuItem(value: i, child: Text(widget.sections![i], overflow: TextOverflow.ellipsis)),
            const DropdownMenuItem(value: -1, child: Text('Новый раздел…')),
          ],
          onChanged: (v) => setState(() => sec = v ?? 0),
        ),
        const SizedBox(height: 12),
        if (sec < 0) ...[
          _label(p, 'Название раздела'),
          TextField(controller: secName, autofocus: true, decoration: deskField(p, hint: 'Например, Анимации')),
          const SizedBox(height: 12),
        ],
      ],
      _label(p, 'Заголовок правила'),
      TextField(controller: t, autofocus: true, style: const TextStyle(fontSize: 15), decoration: deskField(p, hint: 'Коротко, например «Кнопки не шире экрана»')),
      const SizedBox(height: 12),
      _label(p, 'Пояснение'),
      TextField(controller: x, minLines: 3, maxLines: 8, style: const TextStyle(fontSize: 15), decoration: deskField(p, hint: 'Что именно и почему')),
      const SizedBox(height: 12),
      _label(p, 'Подпункты'),
      for (var i = 0; i < subs.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(children: [
            Expanded(child: TextField(controller: subs[i], autofocus: i == subs.length - 1 && subs[i].text.isEmpty, style: const TextStyle(fontSize: 15), decoration: deskField(p, hint: 'Подпункт'))),
            const SizedBox(width: 6),
            DIcb(Icons.close_rounded, tip: 'Убрать подпункт', onTap: () => setState(() => subs.removeAt(i).dispose())),
          ]),
        ),
      Align(alignment: Alignment.centerLeft, child: DPill('Подпункт', sm: true, icon: Icons.add_rounded, onTap: () => setState(() => subs.add(TextEditingController())))),
      const SizedBox(height: 12),
      if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(err, style: TextStyle(fontSize: 14, color: p.bad))),
      Row(children: [
        if (widget.onDelete != null) DPill('Удалить правило', sm: true, bad: true, onTap: widget.onDelete),
        const Spacer(),
        DPill('Отмена', onTap: widget.onCancel),
        const SizedBox(width: 8),
        DPill('Сохранить', acc: true, onTap: busy
            ? null
            : () async {
                if (t.text.trim().isEmpty) return setState(() => err = 'Напишите заголовок правила.');
                setState(() {
                  busy = true;
                  err = '';
                });
                final e = await widget.onSave(RRule(t.text.trim(), x.text, [for (final s in subs) s.text]), sec, secName.text);
                if (mounted) {
                  setState(() {
                    busy = false;
                    err = e ?? '';
                  });
                }
              }),
      ]),
    ]);
  }
}
