// Студия для ПК: раздел «Настройки» — GitHub и папка Студии. Как studio/ui/projects.js (renderSettings).
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../ui.dart';
import 'github.dart';
import 'kit.dart';
import 'repo.dart';

/// Карточка .stc
class StCard extends StatelessWidget {
  const StCard({super.key, this.title, required this.children, this.center = false});
  final String? title;
  final List<Widget> children;
  final bool center;
  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    final kids = [
      if (title != null) Text(title!, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: p.ink)),
      ...children,
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: p.line)),
      child: Column(
        crossAxisAlignment: center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [for (var i = 0; i < kids.length; i++) ...[if (i > 0) const SizedBox(height: 14), kids[i]]],
      ),
    );
  }
}

Widget stNote(BuildContext c, String t, {TextAlign? align}) => Text(t, textAlign: align, style: TextStyle(fontSize: 13, color: dp(c).mut, height: 1.45));
Widget stErr(BuildContext c, String t) => t.isEmpty ? const SizedBox.shrink() : Text(t, style: TextStyle(fontSize: 14, color: dp(c).bad));

/// .stkv: подпись и значение
Widget stKv(BuildContext c, String k, String v) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(k, style: TextStyle(fontSize: 13, color: dp(c).mut)),
      const SizedBox(height: 2),
      Text(v, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: dp(c).ink)),
    ]);

/// .stok: зелёная точка и текст
Widget stOk(BuildContext c, String t) => Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 7, height: 7, decoration: BoxDecoration(color: dp(c).ok, shape: BoxShape.circle)),
      const SizedBox(width: 6),
      Flexible(child: Text(t, style: TextStyle(fontSize: 13, color: dp(c).mut))),
    ]);

/// .pjwarn
Widget stWarn(BuildContext c, String t, {bool bad = false}) {
  final p = dp(c);
  final col = bad ? p.bad : p.run;
  return Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: col.withValues(alpha: .09), borderRadius: BorderRadius.circular(12), border: Border.all(color: col.withValues(alpha: .22))),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.warning_amber_rounded, size: 16, color: col),
      const SizedBox(width: 10),
      Expanded(child: Text(t, style: TextStyle(fontSize: 13.5, color: p.ink, height: 1.4))),
    ]),
  );
}

/// Поле .pjin
class StInput extends StatelessWidget {
  const StInput({super.key, required this.ctl, this.hint, this.onChanged, this.onSubmit, this.autofocus = false, this.h = 40});
  final TextEditingController ctl;
  final String? hint;
  final ValueChanged<String>? onChanged, onSubmit;
  final bool autofocus;
  final double h;
  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    OutlineInputBorder b(Color c) => OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c));
    return SizedBox(
      height: h,
      child: TextField(
        controller: ctl,
        autofocus: autofocus,
        onChanged: onChanged,
        onSubmitted: onSubmit,
        style: TextStyle(fontSize: 15, color: p.ink),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: p.mut),
          filled: true,
          fillColor: p.bg,
          contentPadding: const EdgeInsets.symmetric(horizontal: 13),
          border: b(p.line),
          enabledBorder: b(p.line),
          focusedBorder: b(p.ink.withValues(alpha: .25)),
        ),
      ),
    );
  }
}

/// Шаги со спиннером: .pjsteps
class StSteps extends StatelessWidget {
  const StSteps(this.names, this.k, {super.key, this.err = false});
  final List<String> names;
  final int k;
  final bool err;
  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < names.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: 20,
              height: 20,
              child: i < k
                  ? Container(decoration: BoxDecoration(color: p.ok, shape: BoxShape.circle), child: const Icon(Icons.check, size: 13, color: Colors.black))
                  : i == k && !err
                      ? CircularProgressIndicator(strokeWidth: 1.8, color: p.ink)
                      : Container(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: p.line, width: 1.8))),
            ),
            const SizedBox(width: 10),
            Text(names[i], style: TextStyle(fontSize: 14, color: i <= k ? p.ink : p.mut)),
          ]),
        ),
    ]);
  }
}

Widget ghAvatar(String login, {double size = 44}) => Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFD7B0FF), Color(0xFF8B5CFF)])),
      child: Text(login.isEmpty ? '?' : login[0].toUpperCase(), style: TextStyle(color: const Color(0xFF111111), fontWeight: FontWeight.w800, fontSize: size * .39)),
    );

class DeskSettingsPage extends StatefulWidget {
  const DeskSettingsPage({super.key});
  @override
  State<DeskSettingsPage> createState() => _DeskSettingsPageState();
}

class _DeskSettingsPageState extends State<DeskSettingsPage> {
  String sec = 'gh';
  bool editClient = false;
  String clientErr = '', folderErr = '';
  bool busy = false;
  final client = TextEditingController();
  final url = TextEditingController(text: defaultRepoUrl);

  @override
  void initState() {
    super.initState();
    client.text = Gh.i.clientId;
  }

  @override
  Widget build(BuildContext context) {
    final g = Gh.i;
    return ListenableBuilder(
      listenable: Listenable.merge([g, Desk.i]),
      builder: (context, _) {
        if (g.connected && g.items == null && !g.loading && g.err.isEmpty) WidgetsBinding.instance.addPostFrameCallback((_) => g.load());
        return Column(children: [
          const DTop('Настройки', help: 'settings'),
          Expanded(
            child: LayoutBuilder(builder: (context, box) {
              final narrow = box.maxWidth < 820;
              final nav = _nav(context, narrow);
              final body = Column(children: sec == 'gh' ? _gh(context) : _folder(context));
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(32, 20, 32, 40),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: narrow
                        ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [nav, const SizedBox(height: 14), body])
                        : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 200, child: nav), const SizedBox(width: 26), Expanded(child: body)]),
                  ),
                ),
              );
            }),
          ),
        ]);
      },
    );
  }

  Widget _nav(BuildContext c, bool row) {
    final p = dp(c);
    Widget b(String id, IconData ic, String t, {bool dot = false}) {
      final on = sec == id;
      return Padding(
        padding: EdgeInsets.only(bottom: row ? 0 : 2, right: row ? 4 : 0),
        child: Material(
          color: on ? p.card2 : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          child: InkWell(
            borderRadius: BorderRadius.circular(11),
            hoverColor: p.card,
            onTap: () => setState(() => sec = id),
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(mainAxisSize: row ? MainAxisSize.min : MainAxisSize.max, children: [
                Icon(ic, size: 17, color: on ? p.ink : p.mut),
                const SizedBox(width: 9),
                Text(t, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: on ? p.ink : p.mut)),
                if (!row) const Spacer(),
                if (dot) ...[if (row) const SizedBox(width: 8), Container(width: 7, height: 7, decoration: BoxDecoration(color: p.ok, shape: BoxShape.circle))],
              ]),
            ),
          ),
        ),
      );
    }

    final items = [b('gh', Icons.code_rounded, 'GitHub', dot: Gh.i.connected), b('fo', Icons.folder_outlined, 'Папка Студии')];
    return row ? SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: items)) : Column(children: items);
  }

  Widget _gap(List<Widget> cards) => Column(children: [for (var i = 0; i < cards.length; i++) ...[if (i > 0) const SizedBox(height: 16), cards[i]]]);

  static const _perms = [
    (true, 'Читать твои репозитории, включая закрытые'),
    (true, 'Создавать репозитории и менять в них файлы'),
    (true, 'Переименовывать и делать закрытыми или открытыми'),
    (true, 'Удалять репозиторий, только после ввода названия'),
    (false, 'Другие твои данные на GitHub Студия не видит'),
  ];
  Widget _permsW(BuildContext c) {
    final p = dp(c);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final (yes, t) in _perms)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.only(top: 2), child: Icon(yes ? Icons.check_rounded : Icons.remove_rounded, size: 15, color: yes ? p.ok : p.mut)),
            const SizedBox(width: 10),
            Expanded(child: Text(t, style: TextStyle(fontSize: 14, color: yes ? p.ink : p.mut))),
          ]),
        ),
    ]);
  }

  List<Widget> _gh(BuildContext c) {
    final g = Gh.i, p = dp(c);
    final l = g.login;
    if (l != null && l.error.isEmpty) {
      return [
        StCard(title: 'GitHub', children: [
          Center(
            child: Column(children: [
              stNote(c, 'Мы открыли страницу GitHub в браузере. Введи там этот код:', align: TextAlign.center),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
                decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(16), border: Border.all(color: p.line)),
                child: SelectableText(l.code, style: monoFont.copyWith(fontSize: 34, fontWeight: FontWeight.w700, letterSpacing: 4, color: p.ink)),
              ),
              const SizedBox(height: 14),
              DPill('Скопировать код', onTap: () {
                Clipboard.setData(ClipboardData(text: l.code));
                toast(c, 'Код скопирован');
              }),
              const SizedBox(height: 14),
              DPill('Открыть страницу ещё раз', sm: true, onTap: () => g.openUrl(l.uri)),
              const SizedBox(height: 14),
              const StSteps(['Жду подтверждения на GitHub…'], 0),
              const SizedBox(height: 6),
              DPill('Отмена', onTap: g.cancelLogin),
            ]),
          ),
        ]),
      ];
    }
    if (g.connected) {
      final n = (g.items ?? []).length;
      return [
        _gap([
          StCard(title: 'GitHub', children: [
            Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 12, runSpacing: 12, children: [
              ghAvatar(g.user!.login),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 160),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(g.user!.login, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.ink)),
                  const SizedBox(height: 1),
                  stOk(c, 'Подключён${g.at != null ? ' · синхронизировано ${ghAgo(g.at!.toIso8601String())}' : ''}'),
                ]),
              ),
              DPill('Выйти', icon: Icons.logout_rounded, bad: true, onTap: () {
                g.logout();
                toast(c, 'Вы вышли из GitHub');
              }),
            ]),
            if (g.items != null)
              stKv(c, 'Найдено', 'Репозиториев: $n · подключено к Студии: ${g.mine.length}')
            else if (g.err.isNotEmpty)
              Wrap(spacing: 10, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [stErr(c, g.err), DPill('Повторить', sm: true, onTap: () => g.load(force: true))])
            else
              stNote(c, 'Читаю репозитории…'),
            if (g.memoryOnly) stNote(c, 'В этой системе нельзя надёжно хранить ключ, поэтому вход действует только до закрытия программы.'),
            stNote(c, 'Список проектов обновляется сам. «Выйти» убирает доступ из Студии, твои репозитории остаются на GitHub.'),
          ]),
          StCard(title: 'Что разрешено Студии', children: [_permsW(c), stNote(c, 'Отозвать доступ совсем можно в настройках GitHub.')]),
        ]),
      ];
    }
    if (!g.hasClient || editClient) {
      final owner = 'somon101';
      Widget li(int n, List<InlineSpan> t) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 20, child: Text('$n.', style: TextStyle(fontSize: 14, color: p.ink))),
              Expanded(child: Text.rich(TextSpan(children: t), style: TextStyle(fontSize: 14, color: p.ink, height: 1.4))),
            ]),
          );
      final bold = TextStyle(fontWeight: FontWeight.w700, color: p.ink);
      return [
        StCard(title: g.hasClient ? 'Client ID приложения GitHub' : 'Подключи приложение GitHub', children: [
          stNote(c, 'Один раз: зарегистрируй Студию у себя на GitHub. Это 2 минуты, ключей и паролей копировать не нужно.'),
          Column(children: [
            li(1, [
              const TextSpan(text: 'Открой '),
              WidgetSpan(
                child: InkWell(
                  onTap: () => g.openUrl('https://github.com/settings/applications/new'),
                  child: Text('github.com/settings/applications/new', style: TextStyle(fontSize: 14, color: p.ink, decoration: TextDecoration.underline, decorationColor: p.ink)),
                ),
              ),
              const TextSpan(text: '.'),
            ]),
            li(2, [const TextSpan(text: 'Название: Studio. Homepage URL и Callback URL: '), TextSpan(text: 'https://github.com/$owner/starter-app', style: bold), const TextSpan(text: '.')]),
            li(3, [const TextSpan(text: 'Поставь галочку '), TextSpan(text: 'Enable Device Flow', style: bold), const TextSpan(text: ' и нажми Register application.')]),
            li(4, [const TextSpan(text: 'Скопируй '), TextSpan(text: 'Client ID', style: bold), const TextSpan(text: ' (20 букв и цифр) и вставь сюда.')]),
          ]),
          Row(children: [
            Expanded(child: StInput(ctl: client, hint: 'Client ID', onSubmit: (_) => _saveClient())),
            if (editClient) ...[const SizedBox(width: 8), DPill('Отмена', onTap: () => setState(() => editClient = false))],
            const SizedBox(width: 8),
            DPill('Сохранить', acc: true, onTap: _saveClient),
          ]),
          stErr(c, clientErr),
        ]),
      ];
    }
    return [
      _gap([
        StCard(title: 'GitHub', children: [
          Center(
            child: Column(children: [
              stNote(c, 'Студия сама увидит твои репозитории и сможет создавать новые. Ключи создавать и копировать не нужно.', align: TextAlign.center),
              if (l != null && l.error.isNotEmpty) ...[const SizedBox(height: 14), stErr(c, l.error)],
              const SizedBox(height: 14),
              DPill('Войти через GitHub', icon: Icons.code_rounded, acc: true, onTap: busy
                  ? null
                  : () async {
                      setState(() => busy = true);
                      final e = await g.startLogin();
                      if (!mounted) return;
                      setState(() => busy = false);
                      if (e != null && c.mounted) toast(c, e);
                    }),
              const SizedBox(height: 14),
              Text.rich(
                TextSpan(children: [
                  TextSpan(text: 'Client ID: ${g.clientId} · '),
                  WidgetSpan(
                    child: InkWell(
                      onTap: () => setState(() {
                        editClient = true;
                        client.text = g.clientId;
                      }),
                      child: Text('изменить', style: TextStyle(fontSize: 13, color: p.mut, decoration: TextDecoration.underline, decorationColor: p.mut)),
                    ),
                  ),
                ]),
                style: TextStyle(fontSize: 13, color: p.mut),
              ),
            ]),
          ),
        ]),
        StCard(title: 'Что разрешишь Студии', children: [_permsW(c), stNote(c, 'Отозвать доступ можно в любой момент в настройках GitHub.')]),
      ]),
    ];
  }

  Future<void> _saveClient() async {
    final e = await Gh.i.setClient(client.text);
    setState(() {
      clientErr = e ?? '';
      if (e == null) editClient = false;
    });
  }

  Future<void> _runFolder(Future<String?> Function() f) async {
    setState(() {
      busy = true;
      folderErr = '';
    });
    final e = await f();
    if (!mounted) return;
    setState(() {
      busy = false;
      folderErr = e ?? '';
    });
  }

  List<Widget> _folder(BuildContext c) {
    final d = Desk.i;
    Future<String?> choose() async {
      final dir = await getDirectoryPath(confirmButtonText: 'Выбрать');
      if (dir == null) return null;
      return d.useFolder(dir);
    }

    final cards = <Widget>[
      StCard(title: 'Папка Студии', children: [
        if (d.repo) ...[
          stKv(c, 'Сейчас', d.root),
          if (d.git) ...[stKv(c, 'Ветка', d.branch), stOk(c, 'Подключена · обновления видны')] else stNote(c, 'В папке нет git: обновления и изменения агентов не видны. Скачайте репозиторий заново ниже.'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            DPill('Выбрать другую', icon: Icons.folder_outlined, onTap: busy ? null : () => _runFolder(choose)),
            DPill('Открыть папку', icon: Icons.open_in_new_rounded, onTap: () => d.openPath('')),
            DPill('Отключить папку', onTap: busy ? null : () => _runFolder(() async {
                  await d.resetFolder();
                  return null;
                })),
          ]),
        ] else ...[
          stKv(c, 'Сейчас', 'Копия внутри программы'),
          stWarn(c, 'Без папки репозитория нет обновлений и изменений агентов. Выбери уже скачанную папку или скачай заново.'),
          Wrap(spacing: 8, runSpacing: 8, children: [DPill('Выбрать папку', icon: Icons.folder_outlined, onTap: busy ? null : () => _runFolder(choose))]),
        ],
        stErr(c, folderErr),
      ]),
      // папка с git подключена: скачивать нечего, обновления приходят сами
      if (!d.git)
        StCard(title: 'Скачать репозиторий', children: [
          Row(children: [
            Expanded(child: StInput(ctl: url)),
            const SizedBox(width: 8),
            DPill(busy ? 'Скачиваю…' : 'Скачать', onTap: busy ? null : () => _runFolder(() => d.clone(url.text))),
          ]),
          stNote(c, 'Для закрытого репозитория git спросит вход в GitHub. Нужен установленный git. Старая папка не удаляется.'),
        ]),
    ];
    return [_gap(cards)];
  }
}
