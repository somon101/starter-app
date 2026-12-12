// Студия для ПК: проект открывается отдельным экраном (макет mockups/project-screen, одобрен).
// Шапка с числами и вкладки: Обзор, Компоненты, Макеты, Правила, История.
part of 'projects_page.dart';

const _tabs = [
  ('ov', Icons.dashboard_outlined, 'Обзор'),
  ('comp', Icons.grid_view_rounded, 'Компоненты'),
  ('mock', Icons.web_outlined, 'Макеты'),
  ('rules', Icons.shield_outlined, 'Правила'),
  ('files', Icons.folder_outlined, 'Файлы'),
  ('hist', Icons.schedule_rounded, 'История'),
];
const _mst = {'ok': 'Одобрен', 'run': 'Обсуждаем', 'no': 'Отклонён', 'bad': 'Отклонён'};
const _kindName = {'ag': 'Агент', 'me': 'Вы', 'st': 'Студия'};

extension _ProjectScreen on _DeskProjectsPageState {
  Color _stCol(Pal p, String s) => s == 'ok' ? p.ok : s == 'run' ? p.run : p.bad;
  Color _kindCol(Pal p, String k) => k == 'ag' ? p.plan : k == 'st' ? p.info : const Color(0xFFFF9A5F);
  IconData _kindIc(String k) => k == 'ag' ? Icons.smart_toy_outlined : k == 'st' ? Icons.grid_view_rounded : Icons.person_outline_rounded;

  Widget _screen(BuildContext c, GhRepo r) {
    final d = det;
    final old = d?.old ?? r.old;
    // путь «Проекты › название» и «Обновить» — в общей шапке (HeadNav), своей строки сверху нет
    return LayoutBuilder(builder: (c, box) {
      final narrow = box.maxWidth < 1000;
      final pad = box.maxWidth < 700 ? 16.0 : 32.0;
      final t = _tabOn(r, ptab) ? ptab : 'ov';
      Widget frame(Widget child) => Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1240), child: child));
      Widget side() => SizedBox(width: 210, child: Column(children: [for (final x in _tabs) _tabBtn(c, r, old, x)]));
      // «Файлы» занимают всю высоту окна: дерево и файл прокручиваются сами
      if (t == 'files') {
        return Padding(
          padding: EdgeInsets.fromLTRB(pad, 16, pad, 16),
          child: frame(narrow
              ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_tabStrip(c, r, old), const SizedBox(height: 12), Expanded(child: _filesTab(c, r, true))])
              : Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Align(alignment: Alignment.topCenter, child: side()), const SizedBox(width: 22), Expanded(child: _filesTab(c, r, false))])),
        );
      }
      final body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // большая карточка проекта — только в «Обзоре»
        if (t == 'ov') ...[_hero(c, r, old, box.maxWidth < 700), const SizedBox(height: 16)],
        _tabBody(c, r, old),
      ]);
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(pad, 16, pad, 48),
        child: frame(narrow
            ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_tabStrip(c, r, old), const SizedBox(height: 16), body])
            : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [side(), const SizedBox(width: 22), Expanded(child: body)])),
      );
    });
  }

  Widget _icb(Pal p, IconData ic, String tip, VoidCallback on, {Key? key}) => Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Tooltip(
          message: tip,
          child: Material(
            key: key,
            color: p.card2,
            shape: CircleBorder(side: BorderSide(color: p.line)),
            child: InkWell(customBorder: const CircleBorder(), onTap: on, child: SizedBox(width: 38, height: 38, child: Icon(ic, size: 17, color: p.ink))),
          ),
        ),
      );

  // ---------- шапка ----------
  Widget _hero(BuildContext c, GhRepo r, List<String> old, bool phone) {
    final p = dp(c);
    final d = det;
    Widget meta(IconData ic, String t, [Color? col]) => Row(mainAxisSize: MainAxisSize.min, children: [Icon(ic, size: 14, color: col ?? p.mut), const SizedBox(width: 6), Text(t, style: TextStyle(fontSize: 13, color: col ?? p.mut))]);
    final runs = d?.mocks.where((m) => m.status == 'run').length ?? 0;
    final fresh = d?.own.where((o) => _recent(o.when)).length ?? 0;
    final stats = r.studio
        ? [
            ('${r.uses.length}', 'из Студии', old.isEmpty ? '' : 'устарели: ${old.length}', p.run, 'comp', 'studio'),
            (d == null ? '…' : '${d.own.length}', 'созданы в проекте', fresh > 0 ? 'новых за неделю: $fresh' : '', p.plan, 'comp', 'own'),
            (d == null ? '…' : '${d.mocks.length}', 'макетов', runs > 0 ? 'обсуждаем: $runs' : '', p.run, 'mock', ''),
            (d == null ? '…' : '${d.rules.length}', 'правил проекта', '', p.mut, 'rules', ''),
          ]
        : [(d == null ? '…' : '${d.commits.length}', 'последних изменений', '', p.mut, 'hist', '')];
    final more = GlobalKey();
    final info = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Text(r.name, style: TextStyle(fontSize: phone ? 22 : 28, height: 1.15, fontWeight: FontWeight.w700, letterSpacing: -.5, color: p.ink))),
        _icb(p, Icons.open_in_new_rounded, 'Открыть на GitHub', () => g.openUrl(r.url)),
        _icb(p, Icons.more_horiz, 'Ещё: переименовать, кто видит, удалить', () => _menu(c, r, more), key: more),
      ]),
      const SizedBox(height: 10),
      Wrap(spacing: 16, runSpacing: 6, children: [
        meta(r.priv ? Icons.lock_outline : Icons.public, r.priv ? 'Закрытый' : 'Открытый', r.priv ? null : p.info),
        meta(Icons.inventory_2_outlined, _platOf(r)),
        if (r.when.isNotEmpty) meta(Icons.schedule_rounded, 'изменён ${ghAgo(r.when)}'),
        if (r.branch.isNotEmpty) meta(Icons.alt_route_rounded, r.branch),
      ]),
      const SizedBox(height: 14),
      LayoutBuilder(builder: (c, box) {
        final cols = box.maxWidth < 520 ? 2 : 4;
        final w = (box.maxWidth - 10 * (cols - 1)) / cols;
        return Wrap(spacing: 10, runSpacing: 10, children: [
          for (final (n, t, sub, col, tab, seg) in stats)
            SizedBox(
              width: w,
              child: _Hover(
                onTap: () => _set(() {
                  ptab = tab;
                  if (seg.isNotEmpty) cseg = seg;
                }),
                builder: (h) => Container(
                  padding: const EdgeInsets.fromLTRB(13, 10, 13, 10),
                  decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: h ? p.ink.withValues(alpha: .18) : p.line)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(n, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: p.ink, height: 1.1)),
                    Text(t, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: p.mut)),
                    SizedBox(height: 17, child: sub.isEmpty ? null : Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: col))),
                  ]),
                ),
              ),
            ),
        ]);
      }),
    ]);
    final shot = Container(
      height: phone ? 130 : 140,
      decoration: BoxDecoration(color: p.bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: p.line)),
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [Positioned(left: 0, right: 0, bottom: phone ? -50 : -20, child: Center(child: _stage(p, _colOf(p, r.id), _kindOf(r))))]),
    );
    return Container(
      padding: EdgeInsets.all(phone ? 14 : 18),
      decoration: BoxDecoration(color: p.card.withValues(alpha: .6), borderRadius: BorderRadius.circular(22), border: Border.all(color: p.line)),
      child: phone
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [shot, const SizedBox(height: 14), info])
          : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 260, child: shot), const SizedBox(width: 22), Expanded(child: info)]),
    );
  }

  bool _recent(String iso) {
    final t = DateTime.tryParse(iso);
    return t != null && DateTime.now().difference(t).inDays < 7;
  }

  // ---------- вкладки ----------
  String? _badge(GhRepo r, List<String> old, String t) {
    final d = det;
    if (t == 'comp' && r.studio) return old.isEmpty ? null : '${old.length}';
    if (t == 'mock') return d == null ? null : '${d.mocks.length}';
    if (t == 'rules') return d == null ? null : '${d.rules.length}';
    return null;
  }

  bool _tabOn(GhRepo r, String t) => r.studio || t == 'ov' || t == 'hist' || t == 'files';

  Widget _tabBtn(BuildContext c, GhRepo r, List<String> old, (String, IconData, String) t, {bool strip = false}) {
    final p = dp(c);
    final on = ptab == t.$1;
    final b = _badge(r, old, t.$1);
    final y = t.$1 == 'comp' && b != null;
    if (!_tabOn(r, t.$1)) return const SizedBox();
    return Padding(
      padding: EdgeInsets.only(bottom: strip ? 0 : 3, right: strip ? 4 : 0),
      child: Material(
        color: on ? p.card2 : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _set(() => ptab = t.$1),
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(mainAxisSize: strip ? MainAxisSize.min : MainAxisSize.max, children: [
              Icon(t.$2, size: 17, color: on ? p.ink : p.mut),
              const SizedBox(width: 10),
              strip ? _tabLabel(p, t.$3, on) : Expanded(child: _tabLabel(p, t.$3, on)),
              if (b != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                  decoration: BoxDecoration(color: y ? p.run : p.card2, borderRadius: BorderRadius.circular(999)),
                  child: Text(b, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: y ? const Color(0xFF111111) : p.mut)),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }

  Widget _tabLabel(Pal p, String t, bool on) => Text(t, maxLines: 1, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: on ? p.ink : p.mut));

  Widget _tabStrip(BuildContext c, GhRepo r, List<String> old) {
    final p = dp(c);
    return Container(
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
      padding: const EdgeInsets.only(bottom: 4),
      child: ShaderMask(
        shaderCallback: (b) => const LinearGradient(colors: [Colors.white, Colors.white, Colors.transparent], stops: [0, .9, 1]).createShader(b),
        blendMode: BlendMode.dstIn,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [for (final t in _tabs) _tabBtn(c, r, old, t, strip: true), const SizedBox(width: 30)]),
        ),
      ),
    );
  }

  Widget _tabBody(BuildContext c, GhRepo r, List<String> old) {
    final t = _tabOn(r, ptab) ? ptab : 'ov';
    return switch (t) {
      'comp' => _compTab(c, r, old),
      'mock' => _mockTab(c, r),
      'rules' => _rulesTab(c, r),
      'hist' => _histTab(c, r),
      _ => _ovTab(c, r, old),
    };
  }

  // ---------- общие куски ----------
  /// Строка над содержимым вкладки: фильтр слева (у него свой отступ снизу), «+ Слово» справа.
  /// Заголовка нет: открытую вкладку видно в меню.
  Widget _bar(Widget left, Widget right, {double gap = 0}) => Padding(
        padding: EdgeInsets.only(bottom: gap),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: left), const SizedBox(width: 10), right]),
      );
  Widget _secHead(Pal p, String t, [Widget? act]) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(children: [Expanded(child: Text(t, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: p.ink))), if (act != null) act]),
      );

  Widget _warn(Pal p, String t, [Widget? act]) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        decoration: BoxDecoration(color: p.run.withValues(alpha: .07), borderRadius: BorderRadius.circular(14), border: Border.all(color: p.run.withValues(alpha: .2))),
        child: Row(children: [
          Icon(Icons.warning_amber_rounded, size: 18, color: p.run),
          const SizedBox(width: 12),
          Expanded(child: Text(t, style: TextStyle(fontSize: 13.5, color: p.ink))),
          if (act != null) ...[const SizedBox(width: 10), act],
        ]),
      );

  Widget _loading(BuildContext c) {
    final p = dp(c);
    if (detErr.isNotEmpty) return Padding(padding: const EdgeInsets.all(8), child: Text('Не получилось прочитать проект: $detErr', style: TextStyle(color: p.bad)));
    return Padding(padding: const EdgeInsets.all(8), child: Text('Читаю проект…', style: TextStyle(color: p.mut)));
  }

  Widget _seg(Pal p, List<(String, String, int?)> items, String sel, void Function(String) on) => Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(11), border: Border.all(color: p.line)),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              for (final (k, t, n) in items)
                Material(
                  color: sel == k ? p.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => on(k),
                    child: Container(
                      height: 30,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      child: Text.rich(TextSpan(children: [
                        TextSpan(text: t),
                        if (n != null) TextSpan(text: '  $n', style: TextStyle(color: (sel == k ? p.onAccent : p.mut).withValues(alpha: .6))),
                      ]), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: sel == k ? p.onAccent : p.mut)),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      );

  Widget _grid(double min, List<Widget> kids) => LayoutBuilder(builder: (c, box) {
        final cols = (box.maxWidth / min).floor().clamp(1, 99);
        final w = (box.maxWidth - 12 * (cols - 1)) / cols;
        return Wrap(spacing: 12, runSpacing: 12, children: [for (final k in kids) SizedBox(width: w, child: k)]);
      });

  Widget _dot(Color col, [String? tip]) {
    final d = Container(width: 9, height: 9, decoration: BoxDecoration(color: col, shape: BoxShape.circle));
    return tip == null ? d : Tooltip(message: tip, child: d);
  }

  // ---------- Обзор ----------
  Widget _ovTab(BuildContext c, GhRepo r, List<String> old) {
    final p = dp(c);
    final d = det;
    if (!r.studio) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _secHead(p, 'Не подключён к Студии'),
        stNote(c, 'Студия положит в репозиторий studio.json, AGENTS.md и RULES.md. Твои файлы не меняются.'),
        const SizedBox(height: 10),
        DPill('Подключить к Студии', acc: true, onTap: () async {
          final e = await g.connect(id: r.id, branch: r.branch, plat: 'Flutter', uses: const []);
          if (!c.mounted) return;
          if (e != null) return toast(c, 'Не получилось: $e');
          await reload();
          openSheet(r.id);
          if (c.mounted) toast(c, '«${r.id}» подключён к Студии');
        }),
        const SizedBox(height: 24),
        _histTile(c, r),
      ]);
    }
    final ed = d?.edited.length ?? 0;
    Widget tile(String t, String link, String tab, List<Widget> body) => Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: p.line)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(t, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.ink))),
              _Link(link, () => _set(() => ptab = tab)),
            ]),
            const SizedBox(height: 12),
            ...body,
          ]),
        );
    Widget line(Widget lead, String t) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Padding(padding: const EdgeInsets.only(top: 5), child: lead), const SizedBox(width: 10), Expanded(child: Text(t, style: TextStyle(fontSize: 13.5, color: p.ink)))]),
        );
    final comps = Desk.i.lib;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (old.isNotEmpty) _warn(p, 'Компоненты, которые в Студии стали новее: ${old.length}.${ed > 0 ? ' Из них правили в проекте: $ed.' : ''}', DPill('Посмотреть', acc: true, sm: true, onTap: () => _set(() {
                ptab = 'comp';
                cseg = 'studio';
              }))),
      if (d == null) _loading(c),
      _grid(330, [
        tile('Компоненты', 'Все ${r.uses.length + (d?.own.length ?? 0)} ›', 'comp', [
          Row(children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 64,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(color: p.bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: p.line)),
                  child: i < r.uses.length && comps.byId(r.uses[i]) != null ? IgnorePointer(child: _mini(comps.byId(r.uses[i])!)) : null,
                ),
              ),
            ],
          ]),
          const SizedBox(height: 10),
          Text(d == null ? 'Из Студии: ${r.uses.length}' : 'Из Студии: ${r.uses.length}, созданы в проекте: ${d.own.length}', style: TextStyle(fontSize: 12.5, color: p.mut)),
        ]),
        tile('Макеты', 'Все ${d?.mocks.length ?? 0} ›', 'mock', [
          if (d == null || d.mocks.isEmpty)
            Text('Макетов 0. Агент проекта кладёт их в папку mockups/ репозитория.', style: TextStyle(fontSize: 13.5, color: p.mut))
          else ...[
            for (final m in d.mocks.take(3)) line(_dot(_stCol(p, m.status)), '${m.title} · ${_mst[m.status] ?? m.status}'),
          ],
        ]),
        tile('Правила проекта', 'Все ›', 'rules', [
          if (d == null || d.rules.isEmpty)
            Text('Правил 0. Добавьте первое во вкладке «Правила».', style: TextStyle(fontSize: 13.5, color: p.mut))
          else ...[
            for (var i = 0; i < d.rules.length && i < 3; i++) line(Text('${i + 1}.', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: p.mut, height: .9)), d.rules[i]),
            if (d.rules.length > 3) Text('и ещё ${d.rules.length - 3}', style: TextStyle(fontSize: 12.5, color: p.mut)),
          ],
        ]),
        _histTile(c, r),
      ]),
    ]);
  }

  Widget _histTile(BuildContext c, GhRepo r) {
    final p = dp(c);
    final d = det;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: p.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text('Последние изменения', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.ink))),
          _Link('История ›', () => _set(() => ptab = 'hist')),
        ]),
        const SizedBox(height: 12),
        if (d == null || d.commits.isEmpty) Text(d == null ? 'Читаю…' : 'Изменений 0', style: TextStyle(fontSize: 13.5, color: p.mut)),
        if (d != null)
          for (final cm in d.commits.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(padding: const EdgeInsets.only(top: 5), child: _dot(_kindCol(p, cm.kind), _kindName[cm.kind])),
                const SizedBox(width: 10),
                Expanded(child: Text(cm.msg, style: TextStyle(fontSize: 13.5, color: p.ink))),
                const SizedBox(width: 8),
                Text(ghAgo(cm.when), style: TextStyle(fontSize: 12, color: p.mut)),
              ]),
            ),
      ]),
    );
  }

  // ---------- Компоненты ----------
  Widget _compTab(BuildContext c, GhRepo r, List<String> old) {
    final p = dp(c);
    final d = det;
    final ed = d?.edited ?? const <String>[];
    final upd = old.where((u) => !ed.contains(u)).length;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _bar(_seg(p, [('studio', 'Из Студии', r.uses.length), ('own', 'Созданы в проекте', d?.own.length)], cseg, (k) => _set(() => cseg = k)),
          DPill('Компонент', icon: Icons.add_rounded, sm: true, onTap: () => _addcDlg(c, r))),
      if (cseg == 'studio') ...[
        if (old.isNotEmpty)
          _warn(
            p,
            'Устарели: ${old.length}.${ed.isNotEmpty ? ' Правили в проекте: ${ed.length}, при обновлении спросим, что делать с правкой.' : ''}',
            upd > 0 || ed.isNotEmpty ? DPill(ed.isEmpty ? 'Обновить все · $upd' : 'Обновить · ${old.length}', acc: true, sm: true, onTap: () => _update(c, r, null)) : null,
          ),
        _grid(250, [
          for (final u in r.uses) _studioCard(c, r, u, old.contains(u), ed.contains(u)),
          if (old.contains('tokens')) _studioCard(c, r, 'tokens', true, ed.contains('tokens')),
        ]),
        const SizedBox(height: 12),
        Wrap(spacing: 14, runSpacing: 4, children: [
          for (final (col, t) in [(p.ok, 'свежий'), (p.run, 'в Студии новее'), (const Color(0xFFFF9A5F), 'правили в проекте')])
            Row(mainAxisSize: MainAxisSize.min, children: [_dot(col), const SizedBox(width: 6), Text(t, style: TextStyle(fontSize: 12.5, color: p.mut))]),
        ]),
      ] else ...[
        stNote(c, 'Эти файлы интерфейса сделали в самом проекте (обычно агент проекта), в Студии их нет. «В Студию» открывает редактор компонента с этим кодом: допишите вторую версию (HTML) и сохраните, тогда его можно брать в другие проекты.'),
        const SizedBox(height: 12),
        if (d == null)
          _loading(c)
        else if (d.own.isEmpty)
          Text('Своих компонентов 0. Когда агент проекта сделает новый виджет, он появится здесь.', style: TextStyle(fontSize: 14, color: p.mut))
        else
          _grid(250, [for (final o in d.own) _ownCard(c, r, o)]),
      ],
    ]);
  }

  Widget _studioCard(BuildContext c, GhRepo r, String u, bool isOld, bool isEd) {
    final p = dp(c);
    const org = Color(0xFFFF9A5F);
    final dc = Desk.i.lib.byId(u);
    final col = isEd ? org : isOld ? p.run : p.ok;
    final st = isEd ? 'правили в проекте' : isOld ? 'в Студии новее' : 'свежий';
    final file = u == 'tokens' ? 'tokens.dart · colors · sizes' : dc?.flutter?.file.split('/').last ?? dc?.css?.file.split('/').last ?? u;
    return _Hover(
      onTap: dc == null ? null : () => _compDlg(c, dc.title, dc.flutter?.code ?? dc.css?.code ?? '', dc.flutter != null ? 'dart' : 'css', preview: dc),
      builder: (h) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: h ? p.ink.withValues(alpha: .18) : p.line)),
        child: Stack(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              height: 124,
              decoration: BoxDecoration(color: p.bg, border: Border(bottom: BorderSide(color: p.line))),
              child: dc == null ? Icon(Icons.palette_outlined, color: p.mut) : IgnorePointer(child: _mini(dc)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(13, 10, 10, 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(u == 'tokens' ? 'Токены (цвета, размеры)' : dc?.title ?? cname(u), style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: p.ink)),
                const SizedBox(height: 2),
                Text(file, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontFamily: 'Consolas', color: p.mut)),
                const SizedBox(height: 6),
                SizedBox(
                  height: 32,
                  child: Row(children: [
                    Expanded(child: Text(st, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: p.mut))),
                    if (isOld) DPill('Обновить', sm: true, onTap: () => _update(c, r, [u])),
                  ]),
                ),
              ]),
            ),
          ]),
          Positioned(top: 10, right: 10, child: _dot(col, st)),
        ]),
      ),
    );
  }

  /// Живое Dart-превью компонента Студии, уменьшенное в карточку.
  Widget _mini(DComp dc) => ClipRect(
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(width: dc.phone ? 346 : 420, height: dc.phone ? 680 : dc.stageH.clamp(160, 420).toDouble(), child: DartStage(dc, 0, 'dark')),
        ),
      );

  Widget _ownCard(BuildContext c, GhRepo r, GhOwn o) {
    final p = dp(c);
    final isNew = _recent(o.when);
    final lang = o.path.endsWith('.dart') ? 'dart' : o.path.endsWith('.css') ? 'css' : 'js';
    return _Hover(
      onTap: () => _ownDlg(c, r, o, lang),
      builder: (h) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: h ? p.ink.withValues(alpha: .18) : p.line)),
        child: Stack(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              height: 124,
              decoration: BoxDecoration(color: p.bg, border: Border(bottom: BorderSide(color: p.line))),
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.code_rounded, size: 26, color: p.mut),
                  const SizedBox(height: 6),
                  Text('${lang.toUpperCase()} · ${(o.size / 1024).toStringAsFixed(1)} КБ', style: TextStyle(fontSize: 12, color: p.mut)),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(13, 10, 10, 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_titleOf(o.name), style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: p.ink)),
                const SizedBox(height: 2),
                Text(o.path, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontFamily: 'Consolas', color: p.mut)),
                const SizedBox(height: 6),
                SizedBox(
                  height: 32,
                  child: Row(children: [
                    Expanded(
                      child: Tooltip(
                        message: o.author.isEmpty ? '' : 'Последним менял: ${o.author}',
                        child: Text('${_kindName[o.kind]} · ${ghAgo(o.when)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: o.kind == 'ag' ? p.plan : p.mut)),
                      ),
                    ),
                    if (lang == 'dart') DPill('В Студию', sm: true, onTap: () => _toStudio(c, r, o)),
                  ]),
                ),
              ]),
            ),
          ]),
          if (isNew) Positioned(top: 10, right: 10, child: _dot(p.plan, 'Новый: меняли за последнюю неделю')),
        ]),
      ),
    );
  }

  String _titleOf(String file) {
    final b = file.replaceAll(RegExp(r'\.(dart|css|js)$'), '').replaceAll(RegExp(r'[_-]+'), ' ');
    return b.isEmpty ? file : b[0].toUpperCase() + b.substring(1);
  }

  Future<void> _ownDlg(BuildContext c, GhRepo r, GhOwn o, String lang) async {
    toast(c, 'Читаю ${o.path}…');
    final (code, e) = await g.readText(r.id, o.path);
    if (!c.mounted) return;
    if (code == null) return toast(c, 'Не получилось: ${e ?? 'файла нет'}');
    _compDlg(c, _titleOf(o.name), code, lang, path: o.path, onStudio: lang == 'dart' ? () => _toStudio(c, r, o, code: code) : null, gh: '${r.url}/blob/${r.branch}/${o.path}');
  }

  void _compDlg(BuildContext c, String title, String code, String lang, {DComp? preview, String? path, VoidCallback? onStudio, String? gh}) {
    deskDialog(c, (dc, set) {
      final p = dp(dc);
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        dlgTitle(dc, title),
        if (preview != null)
          Container(
            height: 200,
            margin: const EdgeInsets.only(bottom: 12),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(color: p.bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: p.line)),
            child: _mini(preview),
          ),
        if (path != null) dlgNote(dc, path),
        Container(
          constraints: const BoxConstraints(maxHeight: 320),
          decoration: BoxDecoration(color: p.bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: p.line)),
          child: SingleChildScrollView(child: CodePane(code, lang)),
        ),
        const SizedBox(height: 16),
        Wrap(alignment: WrapAlignment.end, spacing: 8, runSpacing: 8, children: [
          if (gh != null) DPill('Открыть на GitHub', onTap: () => g.openUrl(gh)),
          if (onStudio != null)
            DPill('В Студию', onTap: () {
              Navigator.pop(dc);
              onStudio();
            }),
          DPill('Готово', acc: true, onTap: () => Navigator.pop(dc)),
        ]),
      ]);
    }, width: 720);
  }

  Future<void> _toStudio(BuildContext c, GhRepo r, GhOwn o, {String? code}) async {
    if (!Desk.i.repo) return toast(c, 'Сначала подключите папку Студии в «Настройках»: компонент сохраняется в неё.');
    var src = code;
    if (src == null) {
      toast(c, 'Читаю ${o.path}…');
      final (t, e) = await g.readText(r.id, o.path);
      if (!c.mounted) return;
      if (t == null) return toast(c, 'Не получилось: ${e ?? 'файла нет'}');
      src = t;
    }
    DeskEditor.fromProject(_titleOf(o.name), src, 'Из проекта «${r.name}» (${o.path}).');
    widget.goLib('new');
  }

  // ---------- Макеты ----------
  Widget _mockTab(BuildContext c, GhRepo r) {
    final p = dp(c);
    final d = det;
    if (d == null) return _loading(c);
    final all = d.mocks;
    int n(String k) => all.where((m) => k == 'all' || m.status == k || (k == 'no' && m.status == 'bad')).length;
    final list = all.where((m) => mflt == 'all' || m.status == mflt || (mflt == 'no' && m.status == 'bad')).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _seg(p, [('all', 'Все', n('all')), ('run', 'Обсуждаем', n('run')), ('ok', 'Одобрены', n('ok')), ('no', 'Отклонены', n('no'))], mflt, (k) => _set(() => mflt = k)),
      if (list.isEmpty)
        Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: p.line)),
          alignment: Alignment.center,
          child: Text(all.isEmpty ? 'Макетов 0. Попросите агента проекта: каждый макет он кладёт в mockups/имя/ репозитория.' : 'Макетов 0 в этом фильтре.', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: p.mut)),
        )
      else
        _grid(280, [for (final m in list) _mockCard(c, r, m)]),
      const SizedBox(height: 12),
      stNote(c, 'Макеты лежат в репозитории проекта в папке mockups/, в том же виде, что и в Студии. Нажмите на карточку: макет откроется целиком.'),
    ]);
  }

  Widget _mockCard(BuildContext c, GhRepo r, GhMock m) {
    final p = dp(c);
    Widget bar(double h, [double? w, double a = .1]) => Container(height: h, width: w, margin: const EdgeInsets.only(bottom: 8), decoration: BoxDecoration(color: p.ink.withValues(alpha: a), borderRadius: BorderRadius.circular(h / 2)));
    return _Hover(
      onTap: () => _mockView(c, r, m),
      builder: (h) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: h ? p.ink.withValues(alpha: .18) : p.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            height: 140,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: p.bg, border: Border(bottom: BorderSide(color: p.line))),
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(width: 46, decoration: BoxDecoration(color: p.ink.withValues(alpha: .05), borderRadius: BorderRadius.circular(8))),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  bar(14, 90, .16),
                  bar(10),
                  Expanded(child: Row(children: [for (var i = 0; i < 3; i++) Expanded(child: Container(margin: EdgeInsets.only(right: i < 2 ? 7 : 0), decoration: BoxDecoration(color: p.ink.withValues(alpha: .08), borderRadius: BorderRadius.circular(8))))])),
                ]),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(13, 10, 13, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(m.title, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: p.ink))),
                const SizedBox(width: 8),
                _stChip(p, m.status),
              ]),
              const SizedBox(height: 4),
              Text([if (m.date.isNotEmpty) m.date, 'версий: ${m.versions < 1 ? 1 : m.versions}'].join(' · '), style: TextStyle(fontSize: 12.5, color: p.mut)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _stChip(Pal p, String s) => Container(
        height: 22,
        padding: const EdgeInsets.symmetric(horizontal: 9),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: _stCol(p, s).withValues(alpha: .12), borderRadius: BorderRadius.circular(999)),
        child: Text(_mst[s] ?? s, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: _stCol(p, s))),
      );

  Future<void> _mockView(BuildContext c, GhRepo r, GhMock m) async {
    toast(c, 'Открываю «${m.title}»…');
    final (html, e) = await g.readText(r.id, 'mockups/${m.id}/index.html');
    if (!c.mounted) return;
    if (html == null) return toast(c, 'Не получилось: ${e ?? 'нет mockups/${m.id}/index.html'}');
    var dev = 'pc';
    showDialog(
      context: c,
      barrierColor: Colors.black87,
      builder: (dc) => StatefulBuilder(builder: (dc, set) {
        final p = dp(dc);
        final w = dev == 'pc' ? double.infinity : dev == 'tab' ? 820.0 : 390.0;
        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          backgroundColor: p.card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: BorderSide(color: p.line)),
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 10, runSpacing: 8, children: [
                _icb(p, Icons.arrow_back_rounded, 'Назад', () => Navigator.pop(dc)),
                ConstrainedBox(constraints: const BoxConstraints(maxWidth: 360), child: Text(m.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.ink))),
                _seg(p, [('pc', 'ПК', null), ('tab', 'Планшет', null), ('ph', 'Телефон', null)], dev, (k) => set(() => dev = k)),
                _seg(p, [for (final k in ['run', 'ok', 'no']) (k, _mst[k]!, null)], m.status == 'bad' ? 'no' : m.status, (k) async {
                  final was = m.status;
                  set(() => m.status = k);
                  _set(() {});
                  final e = await g.setMockStatus(r.id, m.id, k);
                  if (!dc.mounted) return;
                  if (e != null) {
                    set(() => m.status = was);
                    _set(() {});
                    return toast(dc, 'Не получилось: $e');
                  }
                  toast(dc, 'Статус «${_mst[k]}» записан в GitHub');
                }),
              ]),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                color: p.bg,
                alignment: Alignment.topCenter,
                padding: const EdgeInsets.all(14),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: w),
                  child: ClipRRect(borderRadius: BorderRadius.circular(14), child: HtmlStage(html, key: ValueKey('mk${m.id}'))),
                ),
              ),
            ),
          ]),
        );
      }),
    );
  }

  // ---------- Правила ----------
  Widget _rulesTab(BuildContext c, GhRepo r) {
    final p = dp(c);
    final d = det;
    if (d == null) return _loading(c);
    final rules = d.rules;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _bar(const SizedBox(), gap: 14, DPill('Правило', icon: Icons.add_rounded, sm: true, onTap: () => _ruleDlg(c, r, null))),
      Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: p.line)),
        child: Row(children: [
          Icon(Icons.shield_outlined, size: 17, color: p.mut),
          const SizedBox(width: 10),
          Expanded(child: Text('Агент проекта читает сначала правила Студии, потом эти. Если спорят, побеждают правила Студии. Файл: RULES.md', style: TextStyle(fontSize: 13, color: p.mut))),
        ]),
      ),
      Container(
        decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: p.line)),
        clipBehavior: Clip.antiAlias,
        child: rules.isEmpty
            ? Padding(padding: const EdgeInsets.all(26), child: Text('Правил 0. Нажмите «+ Правило»: агент проекта прочитает его после правил Студии.', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: p.mut)))
            : ReorderableListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                onReorder: (a, b) {
                  if (b > a) b--;
                  final next = [...rules];
                  next.insert(b, next.removeAt(a));
                  _saveRules(c, r, next, 'Студия: порядок правил проекта', 'Порядок сохранён в GitHub');
                },
                children: [
                  for (var i = 0; i < rules.length; i++)
                    Container(
                      key: ValueKey('r$i${rules[i]}'),
                      decoration: BoxDecoration(color: p.card, border: i > 0 ? Border(top: BorderSide(color: p.line)) : null),
                      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                      child: Row(children: [
                        ReorderableDragStartListener(
                          index: i,
                          child: MouseRegion(cursor: SystemMouseCursors.grab, child: Padding(padding: const EdgeInsets.all(6), child: Icon(Icons.drag_indicator_rounded, size: 18, color: p.mut))),
                        ),
                        SizedBox(width: 26, child: Text('${i + 1}.', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.mut))),
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => _ruleDlg(c, r, i),
                            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8), child: Text(rules[i], style: TextStyle(fontSize: 14, color: p.ink))),
                          ),
                        ),
                        IconButton(tooltip: 'Поправить', onPressed: () => _ruleDlg(c, r, i), icon: Icon(Icons.edit_outlined, size: 17, color: p.mut)),
                        IconButton(tooltip: 'Удалить правило', onPressed: () => _ruleDel(c, r, i), icon: Icon(Icons.delete_outline_rounded, size: 18, color: p.mut)),
                      ]),
                    ),
                ],
              ),
      ),
      const SizedBox(height: 10),
      stNote(c, 'Нажмите на правило, чтобы поправить. Тяните за ручку слева, чтобы поменять порядок. Каждое изменение сразу уходит в GitHub одним коммитом.'),
    ]);
  }

  Future<void> _saveRules(BuildContext c, GhRepo r, List<String> next, String msg, String ok) async {
    final d = det;
    if (d == null) return;
    final was = [...d.rules];
    _set(() => d.rules
      ..clear()
      ..addAll(next));
    final e = await g.setRules(r.id, next, msg);
    if (!c.mounted) return;
    if (e != null) {
      _set(() => d.rules
        ..clear()
        ..addAll(was));
      return toast(c, 'Не получилось: $e');
    }
    toast(c, ok);
  }

  void _ruleDlg(BuildContext c, GhRepo r, int? i) {
    final d = det;
    if (d == null) return;
    final ctl = TextEditingController(text: i == null ? '' : d.rules[i]);
    deskDialog(c, (dc, set) {
      final p = dp(dc);
      void go() {
        final v = ctl.text.replaceAll(RegExp(r'\s+'), ' ').trim();
        if (v.isEmpty) return;
        Navigator.pop(dc);
        if (i != null && v == d.rules[i]) return;
        final next = [...d.rules];
        i == null ? next.add(v) : next[i] = v;
        _saveRules(c, r, next, i == null ? 'Студия: новое правило проекта' : 'Студия: правило проекта поправлено', i == null ? 'Правило добавлено' : 'Правило сохранено');
      }

      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        dlgTitle(dc, i == null ? 'Новое правило' : 'Правило ${i + 1}'),
        TextField(
          controller: ctl,
          autofocus: true,
          minLines: 2,
          maxLines: 6,
          onSubmitted: (_) => go(),
          style: TextStyle(fontSize: 15, color: p.ink),
          decoration: InputDecoration(
            hintText: 'Например: все экраны работают без интернета',
            hintStyle: TextStyle(color: p.mut),
            filled: true,
            fillColor: p.bg,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: p.line)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: p.line)),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(alignment: WrapAlignment.end, spacing: 8, children: [
          DPill('Отмена', onTap: () => Navigator.pop(dc)),
          DPill(i == null ? 'Добавить' : 'Сохранить', acc: true, onTap: go),
        ]),
      ]);
    });
  }

  void _ruleDel(BuildContext c, GhRepo r, int i) {
    final d = det;
    if (d == null) return;
    deskDialog(c, (dc, set) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          dlgTitle(dc, 'Удалить правило?'),
          dlgNote(dc, '«${d.rules[i]}»'),
          const SizedBox(height: 6),
          Wrap(alignment: WrapAlignment.end, spacing: 8, children: [
            DPill('Отмена', onTap: () => Navigator.pop(dc)),
            DPill('Удалить', bad: true, onTap: () {
              Navigator.pop(dc);
              _saveRules(c, r, [...d.rules]..removeAt(i), 'Студия: правило проекта удалено', 'Правило удалено');
            }),
          ]),
        ]));
  }

  // ---------- История ----------
  Widget _histTab(BuildContext c, GhRepo r) {
    final p = dp(c);
    final d = det;
    if (d == null) return _loading(c);
    final list = d.commits.where((cm) => hflt == 'all' || cm.kind == hflt).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _bar(_seg(p, [('all', 'Все', d.commits.length), for (final k in ['ag', 'me', 'st']) (k, k == 'ag' ? 'Агенты' : _kindName[k]!, d.commits.where((cm) => cm.kind == k).length)], hflt, (k) => _set(() => hflt = k)),
          _Link('Все на GitHub ›', () => g.openUrl('${r.url}/commits'))),
      Container(
        decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: p.line)),
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: list.isEmpty
            ? Padding(padding: const EdgeInsets.all(26), child: Text('Изменений 0 в этом фильтре.', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: p.mut)))
            : Column(children: [
                for (var i = 0; i < list.length; i++)
                  IntrinsicHeight(
                    child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      SizedBox(
                        width: 58,
                        child: Stack(alignment: Alignment.topCenter, children: [
                          if (i < list.length - 1) Positioned(top: 42, bottom: 0, child: Container(width: 2, color: p.line)),
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Tooltip(
                              message: _kindName[list[i].kind]!,
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(color: _kindCol(p, list[i].kind).withValues(alpha: .14), shape: BoxShape.circle),
                                child: Icon(_kindIc(list[i].kind), size: 16, color: _kindCol(p, list[i].kind)),
                              ),
                            ),
                          ),
                        ]),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(0, 10, 14, 10),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Expanded(child: Text(list[i].msg, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink))),
                              const SizedBox(width: 10),
                              Text(ghAgo(list[i].when), style: TextStyle(fontSize: 12.5, color: p.mut)),
                            ]),
                            if (list[i].body.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: Text(list[i].body, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: p.mut))),
                            if (list[i].author.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: Text(list[i].author, style: TextStyle(fontSize: 12, color: p.mut))),
                          ]),
                        ),
                      ),
                    ]),
                  ),
              ]),
      ),
    ]);
  }
}

class _Hover extends StatefulWidget {
  const _Hover({required this.builder, this.onTap});
  final Widget Function(bool hover) builder;
  final VoidCallback? onTap;
  @override
  State<_Hover> createState() => _HoverState();
}

class _HoverState extends State<_Hover> {
  bool h = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: widget.onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
        onEnter: (_) => setState(() => h = true),
        onExit: (_) => setState(() => h = false),
        child: GestureDetector(onTap: widget.onTap, child: widget.builder(h)),
      );
}

class _Link extends StatefulWidget {
  const _Link(this.t, this.on);
  final String t;
  final VoidCallback on;
  @override
  State<_Link> createState() => _LinkState();
}

class _LinkState extends State<_Link> {
  bool h = false;
  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => h = true),
      onExit: (_) => setState(() => h = false),
      child: GestureDetector(onTap: widget.on, child: Text(widget.t, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: h ? p.ink : p.mut))),
    );
  }
}

// ---------- Файлы (макет mockups/project-files, одобрен) ----------
const _textExt = {'dart', 'js', 'ts', 'css', 'html', 'htm', 'json', 'yaml', 'yml', 'md', 'txt', 'gradle', 'xml', 'kt', 'swift', 'py', 'sh', 'toml', 'lock', 'gitignore', 'env', 'csv', 'svg', 'properties', 'plist', 'cfg', 'ini'};
const _imgExt = {'png', 'jpg', 'jpeg', 'gif', 'webp'};
String _ext(String path) {
  final n = path.split('/').last;
  final i = n.lastIndexOf('.');
  return i <= 0 ? n.toLowerCase().replaceFirst('.', '') : n.substring(i + 1).toLowerCase();
}

String _fsize(int b) => b < 1024 ? '$b Б' : b < 1024 * 1024 ? '${(b / 1024).toStringAsFixed(1).replaceAll('.', ',')} КБ' : '${(b / 1024 / 1024).toStringAsFixed(1).replaceAll('.', ',')} МБ';

extension _FilesTab on _DeskProjectsPageState {
  List<FileNode> _fileItems(GhDetail d) {
    if (fitems != null && identical(fitemsOf, d)) return fitems!;
    final agent = {for (final o in d.own) if (o.kind == 'ag') o.path};
    // дерево из списка путей
    final root = <String, dynamic>{};
    for (final path in d.files.keys) {
      var m = root;
      final parts = path.split('/');
      for (var i = 0; i < parts.length - 1; i++) {
        m = (m[parts[i]] ??= <String, dynamic>{}) as Map<String, dynamic>;
      }
      m[parts.last] = path;
    }
    List<FileNode> build(Map<String, dynamic> m) {
      final keys = m.keys.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
      return [
        for (final k in keys)
          if (m[k] is Map)
            FileNode(k, children: build(m[k] as Map<String, dynamic>))
          else
            FileNode(k,
                mark: d.editedFiles.contains(m[k])
                    ? FileMark.edit
                    : d.fromStudio.contains(m[k])
                        ? FileMark.studio
                        : agent.contains(m[k])
                            ? FileMark.agent
                            : null),
      ];
    }

    fitemsOf = d;
    fitems = build(root);
    if (fopen.isEmpty && fitems!.any((n) => n.name == 'lib' && n.isDir)) fopen.add('lib');
    return fitems!;
  }

  FileNode? _fnode(List<FileNode> items, String path) {
    var list = items;
    FileNode? n;
    for (final part in path.split('/')) {
      n = list.where((x) => x.name == part).firstOrNull;
      if (n == null) return null;
      list = n.children ?? const [];
    }
    return n;
  }

  void _fpick(GhRepo r, String path, FileNode n) {
    _set(() {
      fsel = path;
      fview = true;
    });
    _fneed(r, path);
    if (n.isDir) {
      for (final c in n.children!.take(30)) {
        _fneed(r, path.isEmpty ? c.name : '$path/${c.name}');
      }
    } else {
      _fload(r, path);
    }
  }

  /// последний коммит по пути: один раз, потом из памяти
  void _fneed(GhRepo r, String path) {
    if (path.isEmpty || flast.containsKey(path)) return;
    flast[path] = null;
    g.lastCommit(r.id, path).then((cm) {
      if (mounted && cm != null) _set(() => flast[path] = cm);
    });
  }

  void _fload(GhRepo r, String path) {
    if (ftext.containsKey(path)) return;
    final size = det?.files[path] ?? 0;
    final ext = _ext(path);
    if (size > 1000000) {
      ftext[path] = (null, null, 'Файл ${_fsize(size)}: здесь показываются файлы до 1 МБ. Откройте его на GitHub.');
      return;
    }
    if (_imgExt.contains(ext)) {
      ftext[path] = (null, null, null);
      g.readBytes(r.id, path).then((x) {
        if (mounted) _set(() => ftext[path] = (null, x.$1, x.$2 ?? (x.$1 == null ? 'Файл не нашёлся' : null)));
      });
    } else if (_textExt.contains(ext) || !path.split('/').last.contains('.') || size < 200000) {
      ftext[path] = (null, null, null);
      g.readText(r.id, path).then((x) {
        if (!mounted) return;
        final t = x.$1;
        final bin = t != null && t.contains('\u0000');
        _set(() => ftext[path] = bin ? (null, null, 'Это не текст. Откройте файл на GitHub.') : (t, null, x.$2 ?? (t == null ? 'Файл не нашёлся' : null)));
      });
    } else {
      ftext[path] = (null, null, 'Это не текст. Откройте файл на GitHub.');
    }
  }

  Widget _filesTab(BuildContext c, GhRepo r, bool narrow) {
    final d = det;
    if (d == null) return Align(alignment: Alignment.topLeft, child: _loading(c));
    final items = _fileItems(d);
    final sel = fsel != null && _fnode(items, fsel!) != null ? fsel! : null;
    final tree = FileTree(
      key: ValueKey('ft-${r.id}'),
      items: items,
      open: {...fopen},
      selected: sel,
      search: true,
      legend: true,
      onPick: (path, n) {
        if (n.isDir) {
          fopen.contains(path) && fsel == path ? fopen.remove(path) : fopen.add(path);
        }
        _fpick(r, path, n);
      },
    );
    final view = _fileView(c, r, items, sel ?? '', narrow);
    if (narrow) return fview ? view : tree;
    return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SizedBox(width: 300, child: tree),
      const SizedBox(width: 12),
      Expanded(child: view),
    ]);
  }

  Widget _fileView(BuildContext c, GhRepo r, List<FileNode> items, String path, bool narrow) {
    final p = dp(c);
    final n = path.isEmpty ? null : _fnode(items, path);
    final isDir = n == null || n.isDir;
    final parts = path.isEmpty ? <String>[] : path.split('/');
    final br = r.branch.isEmpty ? 'HEAD' : r.branch;
    final cm = path.isEmpty ? (det!.commits.isEmpty ? null : det!.commits.first) : flast[path];
    final tx = isDir ? null : ftext[path];
    void go(String to) {
      final nn = to.isEmpty ? null : _fnode(items, to);
      if (to.isEmpty) {
        _set(() {
          fsel = null;
          fview = true;
        });
        for (final x in items.take(30)) {
          _fneed(r, x.name);
        }
      } else if (nn != null) {
        fopen.add(to);
        _fpick(r, to, nn);
      }
    }

    // путь: «проект › lib › ui › файл»
    final crumbs = ShaderMask(
      shaderCallback: (b) => LinearGradient(colors: const [Colors.transparent, Colors.white], stops: [0, b.width <= 0 ? 0 : 8 / b.width]).createShader(b),
      blendMode: BlendMode.dstIn,
      child: LayoutBuilder(builder: (_, k) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        reverse: true,
        child: ConstrainedBox(constraints: BoxConstraints(minWidth: k.maxWidth), child: Row(children: [
          const SizedBox(width: 8),
          _Link(r.name, () => go('')),
          for (var i = 0; i < parts.length; i++) ...[
            Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: Text('›', style: TextStyle(fontSize: 13, color: p.mut))),
            i == parts.length - 1
                ? Padding(padding: const EdgeInsets.symmetric(horizontal: 5), child: Text(parts[i], style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: p.ink)))
                : _Link(parts[i], () => go(parts.sublist(0, i + 1).join('/'))),
          ],
        ])),
      )),
    );
    final mark = n?.mark;
    final markT = switch (mark) { FileMark.studio => 'Из Студии', FileMark.edit => 'Из Студии, правили в проекте', FileMark.agent => 'Создал агент', null => '' };
    final markC = switch (mark) { FileMark.studio => p.info, FileMark.edit => p.edit, FileMark.agent => p.plan, null => p.mut };
    Widget info(IconData ic, String t) => Row(mainAxisSize: MainAxisSize.min, children: [Icon(ic, size: 13, color: p.mut), const SizedBox(width: 6), Flexible(child: Text(t, style: TextStyle(fontSize: 12.5, color: p.mut)))]);
    final meta = Wrap(spacing: 14, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
      if (mark != null)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(color: markC.withValues(alpha: .13), borderRadius: BorderRadius.circular(999)),
          child: Text(markT, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: markC)),
        ),
      if (isDir) Text(n == null ? 'Файлов: ${det!.files.length}' : 'В папке: ${n.children!.length} · файлов всего: ${n.count}', style: TextStyle(fontSize: 12.5, color: p.mut)),
      if (!isDir) Text(_fsize(det!.files[path] ?? 0), style: TextStyle(fontSize: 12.5, color: p.mut)),
      if (cm != null) info(Icons.schedule_rounded, '${cm.msg} · ${ghAgo(cm.when)}'),
    ]);

    Widget body;
    if (isDir) {
      final list = [...(n?.children ?? items)]..sort((a, b) => a.isDir == b.isDir ? a.name.toLowerCase().compareTo(b.name.toLowerCase()) : (a.isDir ? -1 : 1));
      body = list.isEmpty
          ? Center(child: Text('Файлов 0. Здесь появятся файлы, когда агент их добавит.', style: TextStyle(color: p.mut)))
          : ListView(children: [
              if (parts.isNotEmpty) _fRow(p, Icons.arrow_back_rounded, '..', '', '', () => go(parts.sublist(0, parts.length - 1).join('/'))),
              for (final x in list)
                Builder(builder: (_) {
                  final xp = path.isEmpty ? x.name : '$path/${x.name}';
                  final xc = flast[xp];
                  return _fRow(p, x.isDir ? Icons.folder_outlined : Icons.description_outlined, x.name, xc?.msg ?? '', xc == null ? '' : ghAgo(xc.when), () => go(xp), dir: x.isDir);
                }),
            ]);
    } else if (tx == null || (tx.$1 == null && tx.$2 == null && tx.$3 == null)) {
      body = Center(child: Text('Читаю файл…', style: TextStyle(color: p.mut)));
    } else if (tx.$3 != null) {
      body = Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(tx.$3!, textAlign: TextAlign.center, style: TextStyle(color: p.mut))));
    } else if (tx.$2 != null) {
      body = Container(
        color: p.bg,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        child: Image.memory(Uint8List.fromList(tx.$2!), fit: BoxFit.contain, errorBuilder: (_, __, ___) => Text('Картинку не получилось показать. Откройте её на GitHub.', style: TextStyle(color: p.mut))),
      );
    } else if (_ext(path) == 'md') {
      body = _Markdown(tx.$1!);
    } else {
      body = _Lines(tx.$1!, switch (_ext(path)) { 'dart' => 'dart', 'js' || 'ts' || 'json' => 'js', 'css' => 'css', 'html' || 'htm' || 'svg' || 'xml' => 'html', _ => null });
    }

    return Container(
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: p.line)),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 8, 10, 8),
          child: Row(children: [
            if (narrow) ...[DIcb(Icons.arrow_back_rounded, tip: 'К списку', onTap: () => _set(() => fview = false)), const SizedBox(width: 6)],
            Expanded(child: crumbs),
            if (tx?.$1 != null) ...[
              const SizedBox(width: 6),
              DIcb(Icons.copy_rounded, tip: 'Скопировать текст', onTap: () {
                Clipboard.setData(ClipboardData(text: tx!.$1!));
                toast(c, 'Текст файла скопирован');
              }),
            ],
            const SizedBox(width: 6),
            DIcb(Icons.open_in_new_rounded, tip: 'Открыть на GitHub', onTap: () => g.openUrl(path.isEmpty ? r.url : '${r.url}/${isDir ? 'tree' : 'blob'}/$br/$path')),
          ]),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
          decoration: BoxDecoration(border: Border.symmetric(horizontal: BorderSide(color: p.line))),
          child: meta,
        ),
        Expanded(child: body),
      ]),
    );
  }

  Widget _fRow(Pal p, IconData ic, String name, String msg, String when, VoidCallback on, {bool dir = false}) => _Hover(
        onTap: on,
        builder: (h) => Container(
          padding: const EdgeInsets.fromLTRB(16, 9, 16, 9),
          decoration: BoxDecoration(color: h ? p.card2 : Colors.transparent, border: Border(bottom: BorderSide(color: p.line))),
          child: LayoutBuilder(builder: (_, box) {
            final wide = box.maxWidth > 560;
            return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(ic, size: 16, color: p.mut),
              const SizedBox(width: 10),
              Expanded(flex: 2, child: Text(name, style: TextStyle(fontSize: 13.5, color: p.ink))),
              if (wide) ...[const SizedBox(width: 10), Expanded(flex: 3, child: Text(msg, style: TextStyle(fontSize: 12.5, color: p.mut)))],
              const SizedBox(width: 10),
              Text(when, style: TextStyle(fontSize: 12.5, color: p.mut)),
            ]);
          }),
        ),
      );
}

/// Код с номерами строк и подсветкой; прокрутка в обе стороны.
class _Lines extends StatelessWidget {
  const _Lines(this.code, this.lang);
  final String code;
  final String? lang;
  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    final src = code.replaceAll('\r\n', '\n');
    final n = '\n'.allMatches(src).length + 1;
    final st = monoFont.copyWith(fontSize: 12.5, height: 1.65, color: p.ink);
    return Container(
      color: p.bg,
      child: Scrollbar(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 12, 0),
                child: Text(List.generate(n, (i) => '${i + 1}').join('\n'), textAlign: TextAlign.right, style: st.copyWith(color: p.mut.withValues(alpha: .55))),
              ),
              Padding(padding: const EdgeInsets.only(right: 20), child: SelectableText.rich(highlight(src, lang, st))),
            ]),
          ),
        ),
      ),
    );
  }
}

/// README и другие .md: заголовки, списки, `код` и **жирный**.
class _Markdown extends StatelessWidget {
  const _Markdown(this.md);
  final String md;
  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    final base = TextStyle(fontSize: 14, height: 1.6, color: p.ink);
    TextSpan inline(String t) {
      final out = <InlineSpan>[];
      final re = RegExp(r'`([^`]+)`|\*\*([^*]+)\*\*|\[([^\]]+)\]\([^)]+\)');
      var last = 0;
      for (final m in re.allMatches(t)) {
        if (m.start > last) out.add(TextSpan(text: t.substring(last, m.start)));
        if (m.group(1) != null) {
          out.add(TextSpan(text: m.group(1), style: monoFont.copyWith(fontSize: 12.5, backgroundColor: p.card2, color: p.ink)));
        } else if (m.group(2) != null) {
          out.add(TextSpan(text: m.group(2), style: const TextStyle(fontWeight: FontWeight.w700)));
        } else {
          out.add(TextSpan(text: m.group(3), style: TextStyle(color: p.info)));
        }
        last = m.end;
      }
      if (last < t.length) out.add(TextSpan(text: t.substring(last)));
      return TextSpan(style: base, children: out);
    }

    final kids = <Widget>[];
    var code = false;
    final buf = <String>[];
    for (final raw in md.replaceAll('\r\n', '\n').split('\n')) {
      if (raw.trimLeft().startsWith('```')) {
        if (code) {
          kids.add(Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(10)),
            child: SelectableText(buf.join('\n'), style: monoFont.copyWith(fontSize: 12.5, height: 1.55, color: p.ink)),
          ));
          buf.clear();
        }
        code = !code;
        continue;
      }
      if (code) {
        buf.add(raw);
        continue;
      }
      final l = raw.trimRight();
      if (l.isEmpty) {
        kids.add(const SizedBox(height: 6));
      } else if (RegExp(r'^#{1,6}\s').hasMatch(l)) {
        final lvl = l.indexOf(' ');
        kids.add(Padding(
          padding: EdgeInsets.only(top: lvl == 1 ? 4 : 12, bottom: 4),
          child: Text(l.substring(lvl + 1), style: TextStyle(fontSize: lvl == 1 ? 22 : lvl == 2 ? 17 : 15, fontWeight: FontWeight.w700, color: p.ink)),
        ));
      } else if (RegExp(r'^\s*([-*]|\d+\.)\s').hasMatch(l)) {
        final m = RegExp(r'^(\s*)([-*]|\d+\.)\s(.*)$').firstMatch(l)!;
        final num = m.group(2)!.endsWith('.');
        kids.add(Padding(
          padding: EdgeInsets.only(left: 6.0 + m.group(1)!.length * 6, top: 2),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 22, child: Text(num ? m.group(2)! : '•', style: base.copyWith(color: p.mut))),
            Expanded(child: Text.rich(inline(m.group(3)!))),
          ]),
        ));
      } else {
        kids.add(Text.rich(inline(l)));
      }
    }
    return SelectionArea(
      child: ListView(padding: const EdgeInsets.fromLTRB(26, 20, 26, 26), children: [
        Align(alignment: Alignment.topLeft, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: kids))),
      ]),
    );
  }
}
