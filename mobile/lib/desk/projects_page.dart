// Студия для ПК: раздел «Проекты» — репозитории GitHub карточками «Превью». Как studio/ui/projects.js.
import 'package:flutter/material.dart';
import '../gen/tokens.dart';
import '../ui.dart';
import '../data.dart';
import 'github.dart';
import 'kit.dart';
import 'settings_page.dart';

/// Куда перейти из раздела (в Shell): «Открыть настройки».
typedef GoSettings = void Function();

const _kind = {'Flutter': 'phone', 'Сайт': 'web', 'Flutter + сайт': 'phone', 'Python backend': 'server'};
const _lang = {
  'Dart': 'phone', 'Kotlin': 'phone', 'Swift': 'phone', 'HTML': 'web', 'CSS': 'web', 'SCSS': 'web', 'JavaScript': 'web', 'TypeScript': 'web', 'Vue': 'web', 'Svelte': 'web', 'Astro': 'web', 'PHP': 'web', //
  'Python': 'server', 'Go': 'server', 'Ruby': 'server', 'Java': 'server', 'C#': 'server', 'Rust': 'server', 'Shell': 'server',
};
String _kindOf(GhRepo r) => r.studio ? _kind[r.plat] ?? 'phone' : _lang[r.lang] ?? 'code';
String _platOf(GhRepo r) => r.studio ? r.plat : r.lang == 'Dart' ? 'Flutter' : r.lang.isEmpty ? 'Код' : r.lang;
Color _colOf(Pal p, String id) => [p.plan, p.info, p.ok, p.run][id.codeUnits.fold<int>(0, (a, c) => a + c) % 4];

class DeskProjectsPage extends StatefulWidget {
  const DeskProjectsPage({super.key, required this.cat, required this.goSettings});
  final Catalog cat;
  final GoSettings goSettings;
  @override
  State<DeskProjectsPage> createState() => _DeskProjectsPageState();
}

class _DeskProjectsPageState extends State<DeskProjectsPage> {
  final q = TextEditingController();
  final ruleCtl = TextEditingController();
  String? open;
  GhDetail? det;
  String detErr = '';
  bool detLoading = false;

  Gh get g => Gh.i;
  List<GhRepo> get items => g.items ?? [];
  GhRepo? find(String? id) => items.where((x) => x.id == id).firstOrNull;
  List<Comp> get comps => widget.cat.comps.where((c) => c.variants.isNotEmpty && !c.phone).toList();
  String cname(String id) => widget.cat.byId(id)?.title ?? id;

  List<GhRepo> get shown {
    final s = q.text.trim().toLowerCase();
    return items.where((x) => !x.self && (s.isEmpty || '${x.name} ${x.id}'.toLowerCase().contains(s))).toList()..sort((a, b) => b.when.compareTo(a.when));
  }

  Future<void> reload() => g.load(force: true);

  Future<void> openSheet(String id) async {
    setState(() {
      open = id;
      det = null;
      detErr = '';
    });
    final r = find(id);
    if (r == null || !r.studio) return;
    setState(() => detLoading = true);
    final (d, e) = await g.detail(id, r.branch);
    if (!mounted || open != id) return;
    setState(() {
      detLoading = false;
      det = d;
      detErr = e ?? '';
    });
  }

  void closeSheet() => setState(() {
        open = null;
        det = null;
      });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: g,
      builder: (context, _) {
        if (g.connected && g.items == null && !g.loading && g.err.isEmpty) WidgetsBinding.instance.addPostFrameCallback((_) => g.load());
        final p = dp(context);
        return Stack(children: [
          Column(children: [
            DTop('Проекты', help: 'projects', actions: [if (g.connected) DPill('Проект', icon: Icons.add_rounded, acc: true, onTap: () => _newDlg(context))]),
            Expanded(child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(32, 20, 32, 40), child: _body(context))),
          ]),
          if (open != null && find(open) != null) ...[
            Positioned.fill(child: GestureDetector(onTap: closeSheet, child: Container(color: Colors.black.withValues(alpha: .44)))),
            Positioned(
              top: 0,
              right: 0,
              bottom: 0,
              child: LayoutBuilder(builder: (c, _) {
                final w = MediaQuery.sizeOf(c).width;
                return Container(
                  width: w < 560 ? w : 560,
                  decoration: BoxDecoration(color: p.card, border: Border(left: BorderSide(color: p.line)), boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 60, offset: Offset(-30, 0))]),
                  child: _sheet(context, find(open)!),
                );
              }),
            ),
          ],
        ]);
      },
    );
  }

  Widget _empty(BuildContext c, String text, {Widget? action}) {
    final p = dp(c);
    return CustomPaint(
      painter: _Dashed(p.line, 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        child: Column(children: [
          Text('0', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: p.ink)),
          const SizedBox(height: 8),
          Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: p.mut)),
          if (action != null) ...[const SizedBox(height: 8), action],
        ]),
      ),
    );
  }

  Widget _body(BuildContext c) {
    final p = dp(c);
    if (!g.connected) {
      return _empty(c, 'GitHub не подключён. Подключи его в «Настройках», и проекты появятся здесь сами.', action: DPill('Открыть настройки', acc: true, onTap: widget.goSettings));
    }
    if (g.err.isNotEmpty && g.items == null) return _empty(c, g.err, action: DPill('Повторить', onTap: reload));
    if (g.items == null) return Text('Читаю репозитории…', style: TextStyle(color: p.mut));
    final n = items.where((x) => !x.self).length;
    if (n == 0) return _empty(c, 'Репозиториев 0. Нажми «+ Проект» вверху справа и создай первый.');
    final list = shown;
    return Column(children: [
      Container(
        height: 42,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(999), border: Border.all(color: p.line)),
        child: Row(children: [
          Icon(Icons.search_rounded, size: 17, color: p.mut),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: q,
              onChanged: (_) => setState(() {}),
              style: TextStyle(fontSize: 15, color: p.ink),
              decoration: InputDecoration(isCollapsed: true, border: InputBorder.none, hintText: 'Найти проект', hintStyle: TextStyle(color: p.mut)),
            ),
          ),
        ]),
      ),
      if (list.isEmpty && q.text.trim().isNotEmpty) _empty(c, 'Ничего не найдено. Измени запрос.'),
      LayoutBuilder(builder: (c, box) {
        final cols = (box.maxWidth / 314).floor().clamp(1, 99);
        final w = (box.maxWidth - 14 * (cols - 1)) / cols;
        return Wrap(spacing: 14, runSpacing: 14, children: [for (final r in list) SizedBox(width: w, child: _card(c, r))]);
      }),
    ]);
  }

  // ---------- карточка «Превью» (library/project-preview) ----------
  Widget _card(BuildContext c, GhRepo r) {
    final p = dp(c);
    final col = _colOf(p, r.id);
    final more = GlobalKey();
    return Material(
      color: p.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.card), side: BorderSide(color: p.line)),
      child: InkWell(
        onTap: () => openSheet(r.id),
        child: Stack(children: [
          Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              height: 150,
              decoration: BoxDecoration(color: p.bg, border: Border(bottom: BorderSide(color: p.line))),
              child: Stack(clipBehavior: Clip.hardEdge, children: [Positioned(left: 0, right: 0, bottom: -30, child: Center(child: _stage(p, col, _kindOf(r))))]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, 6, Space.md),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(r.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.ink, fontSize: FontSize.body, fontWeight: FontWeight.w700, height: 1.25)),
                    const SizedBox(height: 2),
                    Text('${_platOf(r)} · ${ghAgo(r.when)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.mut, fontSize: FontSize.small)),
                  ]),
                ),
                const SizedBox(width: Space.sm),
                Tooltip(message: r.priv ? 'Закрытый' : 'Открытый', child: Icon(r.priv ? Icons.lock_outline : Icons.public, size: 16, color: r.priv ? p.mut : p.info)),
                IconButton(key: more, onPressed: () => _menu(c, r, more), tooltip: 'Ещё', color: p.mut, icon: const Icon(Icons.more_horiz)),
              ]),
            ),
          ]),
          if (!r.studio || r.old.isNotEmpty)
            Positioned(
              top: 10,
              right: 10,
              child: Tooltip(
                message: !r.studio ? 'Не подключён к Студии' : 'Есть обновления компонентов: ${r.old.length}',
                child: Container(width: 9, height: 9, decoration: BoxDecoration(color: r.studio ? p.run : p.mut, shape: BoxShape.circle, boxShadow: [BoxShadow(color: p.bg, spreadRadius: 3)])),
              ),
            ),
        ]),
      ),
    );
  }

  Widget _bar(Color c, {double h = 8, double? w, double r = 4}) => Container(height: h, width: w, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(r)));

  Widget _stage(Pal p, Color c, String kind) {
    final frame = p.ink.withValues(alpha: .2), shape = p.ink.withValues(alpha: .12);
    final mono = TextStyle(fontFamily: 'monospace', fontSize: 11, height: 1.7, color: p.mut);
    Widget term(List<List<String>> lines) => Container(
          width: 210,
          height: 154,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: p.card, border: Border.all(color: frame), borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final l in lines) Text.rich(TextSpan(style: mono, children: [if (l[0].isNotEmpty) TextSpan(text: l[0], style: TextStyle(color: c)), TextSpan(text: l[1])])),
          ]),
        );
    switch (kind) {
      case 'web':
        return Container(
          width: 200,
          height: 158,
          decoration: BoxDecoration(color: p.card, border: Border.all(color: frame), borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: frame))),
              child: Row(children: [for (var i = 0; i < 3; i++) Container(width: 7, height: 7, margin: const EdgeInsets.only(right: 4), decoration: BoxDecoration(color: p.mut, shape: BoxShape.circle))]),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _bar(p.ink.withValues(alpha: .3), h: 10, w: 80),
                const SizedBox(height: 6),
                Row(children: [Expanded(child: _bar(c, h: 36, r: 7)), const SizedBox(width: 6), Expanded(child: _bar(shape, h: 36, r: 7)), const SizedBox(width: 6), Expanded(child: _bar(shape, h: 36, r: 7))]),
                const SizedBox(height: 6),
                _bar(shape),
              ]),
            ),
          ]),
        );
      case 'server':
        return term([
          [r'$ ', 'python app.py'],
          ['', 'Сервер запущен :8000'],
          ['GET ', '/api/list 200'],
          ['POST ', '/api/add 201'],
        ]);
      case 'code':
        return term([
          ['</> ', 'код'],
          ['  fn ', 'main()'],
          ['', '    return 0'],
          ['', '}'],
        ]);
      default:
        return Container(
          width: 96,
          height: 162,
          padding: const EdgeInsets.fromLTRB(5, 7, 5, 0),
          decoration: BoxDecoration(color: p.card, border: Border.all(color: frame, width: 3), borderRadius: BorderRadius.circular(16)),
          child: Stack(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _bar(p.ink.withValues(alpha: .3), h: 9, w: 50),
              const SizedBox(height: 6),
              _bar(c, h: 22, r: 7),
              const SizedBox(height: 6),
              _bar(shape),
              const SizedBox(height: 6),
              _bar(shape, w: 64),
            ]),
            Positioned(
              left: 0,
              right: 0,
              bottom: 38,
              child: Container(
                height: 14,
                decoration: BoxDecoration(color: shape, borderRadius: BorderRadius.circular(7)),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                  for (final k in [c, p.mut, p.mut]) Container(width: 5, height: 5, decoration: BoxDecoration(color: k, shape: BoxShape.circle)),
                ]),
              ),
            ),
          ]),
        );
    }
  }

  // ---------- меню «⋯» ----------
  Future<void> _menu(BuildContext c, GhRepo r, GlobalKey key) async {
    final p = dp(c);
    final box = key.currentContext!.findRenderObject() as RenderBox;
    final o = box.localToGlobal(Offset.zero);
    final sz = MediaQuery.sizeOf(c);
    PopupMenuItem<String> it(String v, IconData ic, String t, {bool red = false}) => PopupMenuItem(
          value: v,
          height: 40,
          child: Row(children: [Icon(ic, size: 16, color: red ? p.bad : p.ink), const SizedBox(width: 10), Text(t, style: TextStyle(fontSize: 14, color: red ? p.bad : p.ink))]),
        );
    final v = await showMenu<String>(
      context: c,
      position: RelativeRect.fromLTRB(o.dx + box.size.width - 250, o.dy + box.size.height + 6, sz.width - o.dx - box.size.width, 0),
      constraints: const BoxConstraints.tightFor(width: 250),
      color: p.card2,
      items: [
        it('gh', Icons.open_in_new_rounded, 'Открыть на GitHub'),
        if (!r.self) ...[
          it('ren', Icons.edit_outlined, 'Переименовать'),
          it('vis', r.priv ? Icons.public : Icons.lock_outline, r.priv ? 'Сделать открытым' : 'Сделать закрытым'),
          const PopupMenuDivider(),
          it('del', Icons.delete_outline_rounded, 'Удалить репозиторий', red: true),
        ],
      ],
    );
    if (!c.mounted) return;
    if (v == 'gh') g.openUrl(r.url);
    if (v == 'ren') _renDlg(c, r);
    if (v == 'vis') _visDlg(c, r, r.priv);
    if (v == 'del') _delDlg(c, r);
  }

  // ---------- шторка проекта ----------
  Widget _sheet(BuildContext c, GhRepo r) {
    final p = dp(c);
    final d = det;
    final old = d?.old ?? r.old;
    final more = GlobalKey();
    Widget ib(IconData ic, String tip, VoidCallback on, {Key? key}) => Tooltip(
          message: tip,
          child: Material(
            key: key,
            color: p.card2,
            shape: CircleBorder(side: BorderSide(color: p.line)),
            child: InkWell(customBorder: const CircleBorder(), onTap: on, child: SizedBox(width: 36, height: 36, child: Icon(ic, size: 16, color: p.ink))),
          ),
        );
    Widget sec(String h, List<Widget> kids) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(h, style: TextStyle(fontSize: 13, color: p.mut, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          for (var i = 0; i < kids.length; i++) ...[if (i > 0) const SizedBox(height: 10), kids[i]],
        ]);
    Widget box(List<Widget> rows) => Container(
          decoration: BoxDecoration(color: p.bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: p.line)),
          child: Column(children: [for (var i = 0; i < rows.length; i++) Container(decoration: BoxDecoration(border: i > 0 ? Border(top: BorderSide(color: p.line)) : null), child: rows[i])]),
        );
    Widget li(List<Widget> kids) => Padding(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11), child: Row(children: kids));
    Widget dot(bool isOld) => Container(width: 7, height: 7, decoration: BoxDecoration(color: isOld ? p.run : p.ok, shape: BoxShape.circle));
    Widget m(String t) => Text(t, style: TextStyle(fontSize: 12.5, color: p.mut));
    Widget meta(IconData ic, String t) => Row(mainAxisSize: MainAxisSize.min, children: [Icon(ic, size: 14, color: p.mut), const SizedBox(width: 5), Text(t, style: TextStyle(fontSize: 13, color: p.mut))]);

    final rule = ruleCtl;
    return Column(children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
        child: Row(children: [
          Expanded(child: Text(r.name, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: p.ink))),
          const SizedBox(width: 10),
          ib(Icons.open_in_new_rounded, 'Открыть на GitHub', () => g.openUrl(r.url)),
          const SizedBox(width: 10),
          ib(Icons.more_horiz, 'Ещё', () => _menu(c, r, more), key: more),
          const SizedBox(width: 10),
          ib(Icons.close_rounded, 'Закрыть', closeSheet),
        ]),
      ),
      Expanded(
        child: ListView(padding: const EdgeInsets.all(18), children: [
          Wrap(spacing: 14, runSpacing: 6, children: [
            meta(Icons.code_rounded, 'github.com/${g.user?.login}/${r.id}'),
            if (r.plat.isNotEmpty) meta(Icons.inventory_2_outlined, r.plat),
            meta(Icons.schedule_rounded, ghAgo(r.when)),
          ]),
          const SizedBox(height: 20),
          sec('Кто видит', [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: p.line)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  for (final (priv, ic, t) in [(true, Icons.lock_outline, 'Закрытый'), (false, Icons.public, 'Открытый')])
                    Material(
                      color: r.priv == priv ? p.accent : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(9),
                        onTap: r.priv == priv ? null : () => _visDlg(c, r, !priv),
                        child: Container(
                          height: 32,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Row(children: [
                            Icon(ic, size: 14, color: r.priv == priv ? p.onAccent : p.mut),
                            const SizedBox(width: 6),
                            Text(t, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: r.priv == priv ? p.onAccent : p.mut)),
                          ]),
                        ),
                      ),
                    ),
                ]),
              ),
            ),
            stNote(c, r.priv ? 'Только ты и те, кого ты пригласишь на GitHub.' : 'Код виден всем в интернете.'),
          ]),
          const SizedBox(height: 20),
          if (r.studio) ...[
            sec('Компоненты из Студии · ${r.uses.length}', [
              box([
                for (final u in r.uses)
                  li([
                    dot(old.contains(u)),
                    const SizedBox(width: 10),
                    Expanded(child: Text(cname(u), style: TextStyle(fontSize: 14, color: p.ink))),
                    if (old.contains(u)) ...[m('есть новее'), const SizedBox(width: 10), DPill('Обновить', sm: true, onTap: () => _update(c, r, [u]))] else m('свежий'),
                  ]),
                if (old.contains('tokens'))
                  li([
                    dot(true),
                    const SizedBox(width: 10),
                    Expanded(child: Text('Токены (цвета, размеры)', style: TextStyle(fontSize: 14, color: p.ink))),
                    m('есть новее'),
                    const SizedBox(width: 10),
                    DPill('Обновить', sm: true, onTap: () => _update(c, r, ['tokens'])),
                  ]),
                li([
                  DPill('+ Компонент', sm: true, onTap: () => _addcDlg(c, r)),
                  const Spacer(),
                  if (old.isNotEmpty) DPill('Обновить все · ${old.length}', sm: true, onTap: () => _update(c, r, null)),
                ]),
              ]),
              stNote(c, '«Обновить» кладёт свежий код из Студии в репозиторий проекта одним коммитом.'),
            ]),
            const SizedBox(height: 20),
            sec('Правила проекта · RULES.md', [
              if (detLoading)
                stNote(c, 'Читаю…')
              else if (d != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(color: p.bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: p.line)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if (d.rules.isEmpty) Text('Правил 0. Добавь первое: агент проекта прочитает его после правил Студии.', style: TextStyle(fontSize: 14, color: p.ink)),
                    for (var i = 0; i < d.rules.length; i++) Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('${i + 1}. ${d.rules[i]}', style: TextStyle(fontSize: 14, color: p.ink))),
                  ]),
                )
              else
                stErr(c, detErr),
              Row(children: [
                Expanded(child: StInput(ctl: rule, hint: 'Новое правило проекта', onSubmit: (_) => _addRule(c, r, rule.text))),
                const SizedBox(width: 8),
                DPill('Добавить', onTap: () => _addRule(c, r, rule.text)),
              ]),
            ]),
            const SizedBox(height: 20),
            sec('Последние изменения', [
              box(d == null
                  ? [li([m(detLoading ? 'Читаю…' : 'Изменений 0')])]
                  : d.commits.isEmpty
                      ? [li([m('Изменений 0')])]
                      : [
                          for (final cm in d.commits)
                            li([
                              Icon(Icons.commit_rounded, size: 15, color: p.mut),
                              const SizedBox(width: 10),
                              Expanded(child: Text(cm.msg, style: TextStyle(fontSize: 14, color: p.ink))),
                              m(ghAgo(cm.when)),
                            ]),
                        ]),
            ]),
          ] else
            sec('Не подключён к Студии', [
              stNote(c, 'Студия положит в репозиторий studio.json, AGENTS.md и RULES.md. Твои файлы не меняются.'),
              Align(
                alignment: Alignment.centerLeft,
                child: DPill('Подключить к Студии', acc: true, onTap: () async {
                  final e = await g.connect(id: r.id, branch: r.branch, plat: 'Flutter', uses: const []);
                  if (!c.mounted) return;
                  if (e != null) return toast(c, 'Не получилось: $e');
                  await reload();
                  openSheet(r.id);
                  if (c.mounted) toast(c, '«${r.id}» подключён к Студии');
                }),
              ),
            ]),
        ]),
      ),
    ]);
  }

  Future<void> _update(BuildContext c, GhRepo r, List<String>? groups) async {
    // сначала проверяем, не правили ли файлы в самом проекте: такие молча не затираем
    final (edited, e0) = await g.editedInProject(r.id, r.branch, groups);
    if (!c.mounted) return;
    if (e0 != null) return toast(c, 'Не получилось: $e0');
    var skip = <String>{};
    if (edited.isNotEmpty) {
      final pick = await deskDialog<String>(c, (dc, set) {
        final p = dp(dc);
        return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          dlgTitle(dc, 'Файлы правили в проекте'),
          dlgNote(dc, 'Этих файлов в проекте «${r.name}» нет ни в одной версии Студии: их меняли в самом проекте. «Обновить» заменит их файлами из Студии, и правки пропадут (останутся только в истории коммитов на GitHub).'),
          Container(
            constraints: const BoxConstraints(maxHeight: 180),
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: p.bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: p.line)),
            child: SingleChildScrollView(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (final f in edited) Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: Text(f, style: TextStyle(fontSize: 13, color: p.ink, fontFamily: 'Consolas'))),
              ]),
            ),
          ),
          Wrap(alignment: WrapAlignment.end, spacing: 8, runSpacing: 8, children: [
            DPill('Отмена', onTap: () => Navigator.pop(dc)),
            DPill('Заменить и их', onTap: () => Navigator.pop(dc, 'all')),
            DPill('Обновить, кроме них', acc: true, onTap: () => Navigator.pop(dc, 'rest')),
          ]),
        ]);
      });
      if (pick == null || !c.mounted) return;
      if (pick == 'rest') skip = edited.toSet();
    }
    final (n, e) = await g.update(r.id, r.branch, groups, skip: skip);
    if (!c.mounted) return;
    if (e != null) return toast(c, 'Не получилось: $e');
    await reload();
    openSheet(r.id);
    if (c.mounted) toast(c, n > 0 ? 'Обновлено файлов: $n${skip.isEmpty ? '' : ', изменённые в проекте не тронуты'}' : (skip.isEmpty ? 'Всё уже свежее' : 'Ничего не обновлено: изменённые в проекте не тронуты'));
  }

  Future<void> _addRule(BuildContext c, GhRepo r, String v) async {
    if (v.trim().isEmpty) return;
    final e = await g.addRule(r.id, v);
    if (!c.mounted) return;
    if (e != null) return toast(c, e);
    ruleCtl.clear();
    openSheet(r.id);
    toast(c, 'Правило добавлено');
  }

  // ---------- окна ----------
  Widget _opt(BuildContext c, String t, bool on, VoidCallback tap, {bool radio = false}) {
    final p = dp(c);
    return Material(
      color: Colors.transparent,
      shape: StadiumBorder(side: BorderSide(color: p.line)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: tap,
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(radio ? (on ? Icons.radio_button_checked : Icons.radio_button_off) : (on ? Icons.check_box : Icons.check_box_outline_blank), size: 17, color: on ? p.accent : p.mut),
            const SizedBox(width: 6),
            Text(t, style: TextStyle(fontSize: 14, color: p.ink)),
          ]),
        ),
      ),
    );
  }

  Widget _lbl(BuildContext c, String t) => Text(t, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: dp(c).mut));

  Widget _row(BuildContext c, List<Widget> kids) => Row(mainAxisAlignment: MainAxisAlignment.end, children: [for (var i = 0; i < kids.length; i++) ...[if (i > 0) const SizedBox(width: 8), kids[i]]]);

  Widget _col(List<Widget> kids) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [for (var i = 0; i < kids.length; i++) ...[if (i > 0) const SizedBox(height: 14), kids[i]]]);

  void _newDlg(BuildContext context) {
    var mode = 'new';
    var plat = ghPlatforms.first;
    final uses = <String>{'button', 'field', 'toggle'};
    var priv = true;
    String? ex;
    var err = '';
    var busy = false;
    final name = TextEditingController();
    deskDialog(context, (c, set) {
      final p = dp(c);
      final free = items.where((x) => !x.studio && !x.self).toList();
      ex ??= free.isNotEmpty ? free.first.id : null;
      final s = ghSlug(name.text), taken = items.any((r) => r.id == s);
      final sortedComps = comps.toList()..sort((a, b) => a.order.compareTo(b.order));
      Widget seg() => Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(999), border: Border.all(color: p.line)),
            child: Row(children: [
              for (final (id, t) in [('new', 'Новый репозиторий'), ('old', 'Уже есть на GitHub')])
                Expanded(
                  child: Material(
                    color: mode == id ? p.accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => set(() => mode = id),
                      child: Container(height: 32, alignment: Alignment.center, child: Text(t, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: mode == id ? p.onAccent : p.mut))),
                    ),
                  ),
                ),
            ]),
          );
      Widget plats() => Wrap(spacing: 8, runSpacing: 8, children: [for (final x in ghPlatforms) _opt(c, x, plat == x, () => set(() => plat = x), radio: true)]);
      Widget cps() => Wrap(spacing: 8, runSpacing: 8, children: [
            for (final x in sortedComps) _opt(c, x.title, uses.contains(x.id), () => set(() => uses.contains(x.id) ? uses.remove(x.id) : uses.add(x.id))),
          ]);
      Widget vis(bool v, IconData ic, String t, String sub) => Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => set(() => priv = v),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(14), border: Border.all(color: priv == v ? p.ink : p.line, width: priv == v ? 2 : 1)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [Icon(ic, size: 14, color: p.ink), const SizedBox(width: 7), Text(t, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink))]),
                  const SizedBox(height: 3),
                  Text(sub, style: TextStyle(fontSize: 12, color: p.mut)),
                ]),
              ),
            ),
          );
      Future<void> go() async {
        if (mode == 'old') {
          if (ex == null) return;
          set(() => busy = true);
          final r0 = find(ex);
          final e = await g.connect(id: ex!, branch: r0?.branch ?? '', plat: plat, uses: uses.toList());
          if (!c.mounted) return;
          if (e != null) {
            set(() {
              err = e;
              busy = false;
            });
            return;
          }
          Navigator.pop(c);
          await reload();
          if (context.mounted) toast(context, '«$ex» подключён к Студии');
          return;
        }
        if (s.isEmpty || taken) return;
        Navigator.pop(c);
        _createFlow(context, name.text.trim(), plat, uses.toList(), priv);
      }

      return _col([
        dlgTitle(c, 'Новый проект'),
        seg(),
        if (mode == 'old') ...[
          _lbl(c, 'Какой репозиторий подключить'),
          if (free.isEmpty)
            stNote(c, 'Подключать нечего: все твои репозитории уже проекты Студии. Репозиториев: 0.')
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 210),
              child: SingleChildScrollView(
                child: Column(children: [
                  for (final r in free)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => set(() => ex = r.id),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 44),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(12), border: Border.all(color: ex == r.id ? p.ink : p.line)),
                          child: Row(children: [
                            Expanded(child: Text(r.id, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink))),
                            Text('${r.priv ? 'закрытый' : 'открытый'} · ${ghAgo(r.when)}', style: TextStyle(fontSize: 12.5, color: p.mut)),
                          ]),
                        ),
                      ),
                    ),
                ]),
              ),
            ),
          _lbl(c, 'Платформа'),
          plats(),
          _lbl(c, 'Что взять из Студии'),
          cps(),
          stNote(c, 'Студия добавит в репозиторий studio.json, AGENTS.md и RULES.md. Твои файлы не меняются.'),
        ] else ...[
          _lbl(c, 'Название'),
          StInput(ctl: name, hint: 'Например, Искра', autofocus: true, h: 44, onChanged: (_) => set(() {})),
          Text.rich(
            TextSpan(children: [
              const TextSpan(text: 'Репозиторий: '),
              TextSpan(text: 'github.com/${g.user?.login}/${s.isEmpty ? '…' : s}', style: TextStyle(fontWeight: FontWeight.w700, color: p.ink)),
              if (taken) TextSpan(text: ' · такой уже есть', style: TextStyle(color: p.bad)),
            ]),
            style: TextStyle(fontSize: 13, color: p.mut),
          ),
          _lbl(c, 'Платформа'),
          plats(),
          _lbl(c, 'Что взять из Студии'),
          cps(),
          _lbl(c, 'Кто видит'),
          Row(children: [vis(true, Icons.lock_outline, 'Закрытый', 'Только ты. Можно открыть позже.'), const SizedBox(width: 8), vis(false, Icons.public, 'Открытый', 'Код виден всем в интернете.')]),
          stNote(c, 'В репозиторий сразу лягут токены, выбранные компоненты, AGENTS.md и RULES.md.'),
        ],
        stErr(c, err),
        _row(c, [
          DPill('Отмена', onTap: () => Navigator.pop(c)),
          DPill(mode == 'old' ? 'Подключить' : 'Создать', acc: true, onTap: busy || (mode == 'old' ? ex == null : s.isEmpty || taken) ? null : go),
        ]),
      ]);
    }, width: 560);
  }

  void _createFlow(BuildContext context, String name, String plat, List<String> uses, bool priv) {
    const names = ['Создаю репозиторий на GitHub', 'Кладу токены и компоненты', 'Пишу AGENTS.md и RULES.md', 'Отправляю первый коммит'];
    var k = 0;
    String err = '';
    var started = false;
    final id = ghSlug(name);
    deskDialog(context, (c, set) {
      if (!started) {
        started = true;
        g.create(name: name, plat: plat, uses: uses, priv: priv, onStep: (i) => c.mounted ? set(() => k = i) : null).then((e) async {
          if (!c.mounted) return;
          if (e != null) return set(() => err = e);
          Navigator.pop(c);
          q.clear();
          await reload();
          if (context.mounted) toast(context, 'Проект «$name» создан');
        });
      }
      return _col([
        dlgTitle(c, 'Создаю «$name»'),
        stNote(c, 'github.com/${g.user?.login}/$id · ${priv ? 'закрытый' : 'открытый'}'),
        StSteps(names, k, err: err.isNotEmpty),
        if (err.isNotEmpty) ...[stErr(c, err), _row(c, [DPill('Закрыть', onTap: () => Navigator.pop(c))])],
      ]);
    }, width: 560);
  }

  void _visDlg(BuildContext context, GhRepo r, bool toPub) {
    var err = '';
    deskDialog(context, (c, set) => _col([
          dlgTitle(c, toPub ? 'Сделать открытым?' : 'Сделать закрытым?'),
          toPub ? stWarn(c, 'Код «${r.name}» и вся история изменений станут видны всем в интернете. Проверь, что в нём нет паролей и ключей.') : stNote(c, 'Код увидишь только ты и те, кого ты пригласишь.'),
          stErr(c, err),
          _row(c, [
            DPill('Отмена', onTap: () => Navigator.pop(c)),
            DPill(toPub ? 'Открыть' : 'Закрыть', acc: true, onTap: () async {
              final e = await g.setPrivate(r.id, !toPub);
              if (!c.mounted) return;
              if (e != null) return set(() => err = e);
              Navigator.pop(c);
              await reload();
              if (context.mounted) toast(context, toPub ? 'Репозиторий открыт' : 'Репозиторий закрыт');
            }),
          ]),
        ]));
  }

  void _renDlg(BuildContext context, GhRepo r) {
    final ctl = TextEditingController(text: r.name)..selection = TextSelection(baseOffset: 0, extentOffset: r.name.length);
    var err = '';
    deskDialog(context, (c, set) {
      Future<void> save() async {
        if (ctl.text.trim().isEmpty) return;
        final (nid, e) = await g.rename(r.id, ctl.text);
        if (!c.mounted) return;
        if (e != null) return set(() => err = e);
        Navigator.pop(c);
        final was = open;
        await reload();
        if (was != null && nid != null) openSheet(nid);
        if (context.mounted) toast(context, 'Переименовано');
      }

      return _col([
        dlgTitle(c, 'Переименовать'),
        _lbl(c, 'Название'),
        StInput(ctl: ctl, autofocus: true, h: 44, onSubmit: (_) => save()),
        stNote(c, 'Адрес на GitHub тоже поменяется. Старый адрес GitHub будет перенаправлять на новый.'),
        stErr(c, err),
        _row(c, [DPill('Отмена', onTap: () => Navigator.pop(c)), DPill('Сохранить', acc: true, onTap: save)]),
      ]);
    });
  }

  void _delDlg(BuildContext context, GhRepo r) {
    final ctl = TextEditingController();
    var err = '';
    deskDialog(context, (c, set) {
      final p = dp(c);
      final ok = ctl.text.trim() == r.id;
      return _col([
        dlgTitle(c, 'Удалить «${r.name}»?'),
        stWarn(c, 'Репозиторий удалится с GitHub вместе с кодом и историей. Вернуть его нельзя.', bad: true),
        Text.rich(TextSpan(children: [const TextSpan(text: 'Чтобы подтвердить, введи '), TextSpan(text: r.id, style: TextStyle(fontWeight: FontWeight.w700, color: p.ink))]),
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.mut)),
        StInput(ctl: ctl, autofocus: true, h: 44, onChanged: (_) => set(() {})),
        stErr(c, err),
        _row(c, [
          DPill('Отмена', onTap: () => Navigator.pop(c)),
          Opacity(
            opacity: ok ? 1 : .5,
            child: Material(
              color: p.bad,
              shape: const StadiumBorder(),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: !ok
                    ? null
                    : () async {
                        final e = await g.remove(r.id, ctl.text);
                        if (!c.mounted) return;
                        if (e != null) return set(() => err = e);
                        Navigator.pop(c);
                        closeSheet();
                        await reload();
                        if (context.mounted) toast(context, 'Репозиторий удалён');
                      },
                child: const SizedBox(height: 40, child: Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Center(child: Text('Удалить', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black))))),
              ),
            ),
          ),
        ]),
      ]);
    });
  }

  void _addcDlg(BuildContext context, GhRepo r) {
    final rest = comps.where((x) => !r.uses.contains(x.id)).toList();
    final pick = <String>{};
    var err = '';
    deskDialog(context, (c, set) => _col([
          dlgTitle(c, 'Добавить компоненты'),
          if (rest.isEmpty)
            stNote(c, 'Все компоненты Студии уже в проекте. Добавлять нечего: 0.')
          else
            Wrap(spacing: 8, runSpacing: 8, children: [for (final x in rest) _opt(c, x.title, pick.contains(x.id), () => set(() => pick.contains(x.id) ? pick.remove(x.id) : pick.add(x.id)))]),
          stErr(c, err),
          _row(c, [
            DPill('Отмена', onTap: () => Navigator.pop(c)),
            DPill('Добавить', acc: true, onTap: rest.isEmpty
                ? null
                : () async {
                    if (pick.isEmpty) return;
                    final e = await g.setUses(r.id, r.branch, [...r.uses, ...pick]);
                    if (!c.mounted) return;
                    if (e != null) return set(() => err = e);
                    Navigator.pop(c);
                    await reload();
                    openSheet(r.id);
                    if (context.mounted) toast(context, 'Компоненты добавлены');
                  }),
          ]),
        ]));
  }
}

/// Пунктирная рамка .empty
class _Dashed extends CustomPainter {
  _Dashed(this.color, this.r);
  final Color color;
  final double r;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(r)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 7) {
        canvas.drawPath(m.extractPath(d, d + 3.5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Dashed o) => o.color != color;
}
