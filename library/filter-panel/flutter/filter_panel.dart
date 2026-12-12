// Панель фильтров: кнопка «Фильтры» с числом выбранного, поиск по полям, значения поля с галочками. Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';

class FilterField {
  FilterField(this.id, this.title, this.icon, this.values, [Set<int>? on]) : on = on ?? <int>{};
  final String id, title;
  final IconData icon;
  final List<String> values;
  final Set<int> on;
}

List<FilterField> demoFilterFields() => [
      FilterField('name', 'Имя', Icons.contact_page_outlined, ['Есть', 'Нет']),
      FilterField('mail', 'Почта', Icons.alternate_email, ['gmail.com', 'mail.ru', 'yandex.ru', 'Рабочая почта компании'], {0, 3}),
      FilterField('status', 'Статус', Icons.toggle_on_outlined, ['Активен', 'Приглашён', 'Заблокирован'], {0}),
      FilterField('desc', 'Описание', Icons.badge_outlined, ['Заполнено', 'Пусто']),
      FilterField('company', 'Компания', Icons.apartment_outlined, ['Сомон Групп', 'ТаджикЭйр', 'Алиф Банк', 'Душанбе Сити', 'Дом печати'], {0, 1, 2}),
      FilterField('job', 'Должность', Icons.person_search_outlined,
          ['Дизайнер', 'Разработчик', 'Менеджер проектов', 'Аналитик', 'Руководитель отдела продаж и работы с ключевыми клиентами', 'Стажёр'], {0, 1, 2, 3, 4}),
      FilterField('phone', 'Номер телефона', Icons.phone_outlined, ['Есть', 'Нет']),
    ];

class FilterPanel extends StatefulWidget {
  const FilterPanel({super.key, this.fields, this.query = '', this.openField, this.open = true, this.onChanged});
  final List<FilterField>? fields;
  final String query;
  final String? openField;
  final bool open;
  final ValueChanged<List<FilterField>>? onChanged;

  @override
  State<FilterPanel> createState() => _FilterPanelState();
}

class _FilterPanelState extends State<FilterPanel> {
  late List<FilterField> _d = widget.fields ?? demoFilterFields();
  late bool _open = widget.open;
  late String? _lv = widget.openField;
  late final TextEditingController _q = TextEditingController(text: widget.query);
  bool _back = false;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  int get _total => _d.fold(0, (a, x) => a + x.on.length);

  void _changed() => widget.onChanged?.call(_d);

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return SizedBox(
      width: 340,
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
        _Btn(total: _total, onTap: () => setState(() {
              _open = !_open;
              _lv = null;
            })),
        const SizedBox(height: 10),
        AnimatedSwitcher(
          duration: Motion.normal,
          switchInCurve: Motion.curve,
          transitionBuilder: (c, a) => FadeTransition(
              opacity: a, child: ScaleTransition(scale: Tween(begin: .86, end: 1.0).animate(a), alignment: Alignment.topRight, child: c)),
          child: !_open
              ? const SizedBox.shrink(key: ValueKey('shut'))
              : Container(
                  key: const ValueKey('open'),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: p.card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: p.line),
                    boxShadow: [BoxShadow(color: Theme.of(context).brightness == Brightness.light ? p.ink.withValues(alpha: .14) : p.bg.withValues(alpha: .7), blurRadius: 40, offset: const Offset(0, 18))],
                  ),
                  child: AnimatedSwitcher(
                    duration: Motion.normal,
                    transitionBuilder: (c, a) => FadeTransition(
                        opacity: a,
                        child: SlideTransition(position: Tween(begin: Offset(_back ? -.04 : .04, 0), end: Offset.zero).animate(a), child: c)),
                    child: _lv == null ? _list(p) : _values(p, _d.firstWhere((x) => x.id == _lv)),
                  ),
                ),
        ),
      ]),
    );
  }

  Widget _head(Pal p, String title, {bool back = false}) => Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: EdgeInsets.fromLTRB(back ? 6 : 18, 8, 10, 8),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
        child: Row(children: [
          if (back) _Ic(Icons.chevron_left, 'Назад', () => setState(() {
                _back = true;
                _lv = null;
              })),
          Expanded(child: Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: p.ink))),
          _Ic(Icons.close, 'Закрыть', () => setState(() => _open = false)),
        ]),
      );

  Widget _list(Pal p) {
    final q = _q.text.trim().toLowerCase();
    final rows = _d.where((x) => q.isEmpty || x.title.toLowerCase().contains(q)).toList();
    return Column(key: const ValueKey('list'), mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _head(p, 'Фильтры'),
      Padding(
        padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 0, 6, 12),
            child: TextField(
              controller: _q,
              onChanged: (_) => setState(() {}),
              style: TextStyle(fontSize: 16, color: p.ink),
              decoration: InputDecoration(
                isDense: true,
                hintText: 'Поиск по полям',
                hintStyle: TextStyle(color: p.mut),
                filled: true,
                fillColor: p.card2,
                suffixIcon: Icon(Icons.search, size: 18, color: p.mut),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: p.line)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: p.ink.withValues(alpha: .35))),
              ),
            ),
          ),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 18, 12, 14),
              child: Column(children: [
                Text('0', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600, height: 1, color: p.ink)),
                const SizedBox(height: 6),
                Text('Таких полей нет. Проверьте слово или очистите поиск.', textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, color: p.mut)),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => setState(() => _q.clear()),
                  style: OutlinedButton.styleFrom(
                      foregroundColor: p.ink,
                      backgroundColor: p.card2,
                      side: BorderSide(color: p.line),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  child: const Text('Очистить поиск'),
                ),
              ]),
            )
          else ...[
            Padding(padding: const EdgeInsets.fromLTRB(10, 2, 10, 6), child: Text('Поля пользователя', style: TextStyle(fontSize: 13, color: p.mut))),
            for (final x in rows)
              _Row(
                onTap: () => setState(() {
                  _back = false;
                  _lv = x.id;
                }),
                children: [
                  Icon(x.icon, size: 20, color: p.mut),
                  const SizedBox(width: 12),
                  Expanded(child: Text(x.title, style: TextStyle(fontSize: 15, color: p.ink))),
                  if (x.on.isNotEmpty)
                    Container(
                      constraints: const BoxConstraints(minWidth: 22),
                      height: 22,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(7), border: Border.all(color: p.line)),
                      child: Text('${x.on.length}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.ink)),
                    ),
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right, size: 18, color: p.mut),
                ],
              ),
          ],
        ]),
      ),
    ]);
  }

  Widget _values(Pal p, FilterField a) => Column(key: ValueKey('v${a.id}'), mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _head(p, a.title, back: true),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < a.values.length; i++)
              _Row(
                onTap: () {
                  setState(() => a.on.contains(i) ? a.on.remove(i) : a.on.add(i));
                  _changed();
                },
                children: [
                  AnimatedContainer(
                    duration: Motion.fast,
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: a.on.contains(i) ? p.accent : null,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: a.on.contains(i) ? p.accent : p.ink.withValues(alpha: .3), width: 1.5),
                    ),
                    child: a.on.contains(i) ? Icon(Icons.check, size: 14, color: p.onAccent) : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(a.values[i], style: TextStyle(fontSize: 15, color: p.ink))),
                ],
              ),
          ]),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 6, 8, 8),
          decoration: BoxDecoration(border: Border(top: BorderSide(color: p.line))),
          child: Row(children: [
            Expanded(child: Text('Выбрано: ${a.on.length} из ${a.values.length}', style: TextStyle(fontSize: 13, color: p.mut))),
            TextButton(
              onPressed: () {
                setState(() => a.on.clear());
                _changed();
              },
              style: TextButton.styleFrom(foregroundColor: p.ink),
              child: const Text('Сбросить', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
            ),
          ]),
        ),
      ]);
}

class _Btn extends StatelessWidget {
  const _Btn({required this.total, required this.onTap});
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Material(
      color: p.card2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: p.line)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 46,
          padding: const EdgeInsets.fromLTRB(14, 0, 16, 0),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.filter_list, size: 20, color: p.ink),
            const SizedBox(width: 10),
            Text('Фильтры', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: p.ink)),
            if (total > 0) ...[
              const SizedBox(width: 10),
              Container(
                constraints: const BoxConstraints(minWidth: 22),
                height: 22,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: p.accent, borderRadius: BorderRadius.circular(7)),
                child: Text('$total', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.onAccent)),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.onTap, required this.children});
  final VoidCallback onTap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          hoverColor: p.card2,
          highlightColor: p.card2,
          splashColor: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(padding: const EdgeInsets.fromLTRB(10, 8, 8, 8), child: Row(children: children)),
          ),
        ),
      ),
    );
  }
}

class _Ic extends StatelessWidget {
  const _Ic(this.icon, this.tip, this.onTap);
  final IconData icon;
  final String tip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return IconButton(
      onPressed: onTap,
      tooltip: tip,
      icon: Icon(icon, size: 20),
      color: p.mut,
      hoverColor: p.card2,
      constraints: const BoxConstraints.tightFor(width: 36, height: 36),
      padding: EdgeInsets.zero,
      style: const ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
    );
  }
}
