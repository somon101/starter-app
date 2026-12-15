// Студия для ПК: общие детали страниц как в старой версии — шапка страницы, кнопки-пилюли,
// «?», «Обновление · N», окна обновлений и настроек.
import 'package:flutter/material.dart';
import 'package:file_selector/file_selector.dart';
import '../gen/tokens.dart';
import '../ui.dart';
import 'repo.dart';

const monoFont = TextStyle(fontFamily: 'Consolas', fontFamilyFallback: ['Menlo', 'monospace']);

Pal dp(BuildContext c) => pal(c);

/// Кнопка-пилюля: .pill / .pill.acc / .pill.sm / .pill.bad
class DPill extends StatelessWidget {
  const DPill(this.text, {super.key, this.icon, this.onTap, this.acc = false, this.sm = false, this.bad = false, this.dot});
  final String text;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool acc, sm, bad;
  final Color? dot;
  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    final fg = acc ? p.onAccent : bad ? p.bad : p.ink;
    return Opacity(
      opacity: onTap == null ? .5 : 1,
      child: Material(
        color: acc ? p.accent : p.card,
        shape: StadiumBorder(side: BorderSide(color: acc ? Colors.transparent : p.line)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          hoverColor: acc ? Colors.black12 : p.card2,
          child: Container(
            height: sm ? 32 : 40,
            padding: EdgeInsets.symmetric(horizontal: sm ? 12 : 16),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (dot != null) ...[Container(width: 8, height: 8, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)), const SizedBox(width: 8)],
              if (icon != null) ...[Icon(icon, size: sm ? 16 : 18, color: fg), SizedBox(width: sm ? 6 : 8)],
              Text(text, style: TextStyle(fontSize: sm ? 13 : 14, fontWeight: FontWeight.w600, color: fg)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Круглая кнопка-иконка: .icb / .icb.big
class DIcb extends StatelessWidget {
  const DIcb(this.icon, {super.key, this.onTap, this.big = false, this.tip, this.on = false});
  final IconData icon;
  final VoidCallback? onTap;
  final bool big, on;
  final String? tip;
  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    final s = big ? 40.0 : 32.0;
    final b = Material(
      color: p.card2,
      shape: CircleBorder(side: BorderSide(color: p.line)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: s, height: s, child: Icon(icon, size: big ? 18 : 16, color: on ? p.ink : p.mut)),
      ),
    );
    return tip == null ? b : Tooltip(message: tip!, child: b);
  }
}

/// Статус макета: em.st
const stName = {'run': 'Обсуждаем', 'ok': 'Одобрен', 'bad': 'Отклонён'};
Color stColor(Pal p, String s) => s == 'ok' ? p.ok : s == 'bad' ? p.bad : p.run;

class StTag extends StatelessWidget {
  const StTag(this.status, {super.key});
  final String status;
  @override
  Widget build(BuildContext context) {
    final c = stColor(dp(context), status);
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c.withValues(alpha: .16), borderRadius: BorderRadius.circular(999)),
      child: Text(stName[status] ?? status, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c)),
    );
  }
}

/// Тег «новое»: .tag
class NewTag extends StatelessWidget {
  const NewTag({super.key});
  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: p.ok.withValues(alpha: .18), borderRadius: BorderRadius.circular(999)),
      child: Text('новое', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: p.ok)),
    );
  }
}

// ---------- подсказки «?» ----------
const deskHelp = {
  'chat': ('Чат', 'Пишите, что нужно: Студия сама поймёт, найти или создать.', ['Обычный текст ищет компоненты: они появляются над полем живыми карточками.', 'При наборе над полем выходят подходящие компоненты — нажмите, чтобы показать.', '«+» прикрепляет фото. «Создай…» или фото — пока показывает, как это сделает ИИ: его подключим позже.']),
  'lib': ('Компоненты', 'Все компоненты Студии живыми карточками. Сверху — категории.', ['Основа: цвета и размеры для всех компонентов.', 'Иконки — общий набор линейных иконок: поле 24×24, линия 1.8, цвет из темы. Нажмите иконку: размер, цвет, код SVG или Dart. «+ Иконка» — своя SVG, Студия приведёт её к общему виду.', 'Логотипы — полный вид, знак и иконка приложения для тёмной и светлой темы. «+ Логотип» — добавить свой. В проекты иконки и логотипы приходят сами.', 'Варианты переключаются прямо в карточке, «Код» — круглая иконка.', '«Открыть» ведёт на страницу компонента. «+ Новый компонент» — слева вверху.']),
  'prof': ('Профиль', 'Аккаунт и источник Студии.', ['Аккаунты переключаются в меню справа вверху.', 'Вход через GitHub: меню аккаунта → «Настройки».']),
  'colors': ('Цвета', 'Единый источник: tokens/tokens.json. Из него собираются colors.css (сайт) и colors.dart (Flutter).', ['«Используются»: под каждым цветом пример, где он стоит.', '«Доступные»: свободные цвета. «Взять» — написать, для чего, и цвет сразу попадёт в tokens.json.', 'Нажмите на тёмную или светлую половину: скопируется #цвет. На имя: имя для HTML или Dart.', 'Кнопка «Код» показывает весь файл.']),
  'sizes': ('Размеры', 'Скругления, отступы, текст и анимация из tokens/tokens.json. Собираются в sizes.css и sizes.dart.', ['Каждый размер показан на живом примере.', 'Нажмите на плитку: скопируется имя для HTML или Dart.', 'Кнопка «Код» показывает весь файл.']),
  'comp': ('Компонент', 'Каждая карточка — настоящий живой элемент: нажимайте, переключайте, вводите.', ['Код в карточке: Описание, HTML, CSS, JS и Dart с подсветкой и копированием.', 'HTML / Dart вверху: один и тот же компонент на сайте и во Flutter.', 'Изменить открывает компонент в редакторе, Открыть папку — его файлы.', 'Устарело: Dart-код изменился, новое Flutter-превью соберётся в GitHub за 2–3 минуты.']),
  'phone': ('Экран', 'Шаблон экрана показывается телефоном. Внутри всё работает как в настоящем приложении.', ['Нижнее меню переключает вкладки, задачи отмечаются и добавляются.', 'Код в карточке: HTML и Dart этого экрана.', 'HTML и Dart рисуют один и тот же экран.']),
  'projects': ('Проекты', 'Твои репозитории на GitHub, созданные из Студии. Студия видит их сама.', ['+ Проект создаёт новый репозиторий (по умолчанию закрытый) или подключает готовый.', 'Нажми на карточку: компоненты, правила проекта, последние изменения, закрыть или открыть репозиторий.', 'Жёлтая точка: в Студии есть более новые версии компонентов проекта.', 'Вход в GitHub: меню аккаунта → «Настройки».']),
  'settings': ('Настройки', 'Вход в GitHub и папка репозитория Студии.', ['GitHub: вход по коду без ключей, обновить список, выйти.', 'Папка Студии: откуда Студия берёт компоненты и обновления.']),
  'rules': ('Правила студии', 'Правила, которые обязан прочитать каждый агент перед работой со Студией и любым проектом.', ['Хранятся в AGENTS.md в корне Студии. Всё, что меняете здесь, сразу пишется туда.', 'Нажмите на правило: раскроется пояснение и подпункты. Изменить правит каждую деталь.', '+ Правило вверху: раздел, заголовок, пояснение, подпункты.', 'Чтобы агенты увидели правку, отправьте изменения в GitHub (кнопка в окне правила).']),
  'mockups': ('Макеты', 'Все макеты, которые агент делает в чате, сохраняются в репозиторий Студии и видны здесь живыми.', ['Каждый макет: mockups/имя/index.html и info.json.', 'Новый макет приходит как обычное «Обновление».', 'Нажмите на карточку: макет откроется целиком, его можно нажимать и смотреть как ПК, планшет или телефон.', 'Статус и заметка пишутся в info.json. Агент читает их перед правкой.']),
  'logo': ('Логотип', 'Три вида: полный, знак и иконка приложения, каждый для тёмной и светлой темы.', ['«Скачать» — все SVG (для тёмной и светлой темы) и PNG иконки приложения 1024…16 в выбранную папку.', 'В приложение: logos.dart или logos.js лежат рядом с токенами, в проекты приходят сами.', 'Код: SLogo(SLogos.имя) во Flutter или <i class="logo" data-logo="имя"> на сайте.']),
  'new': ('Новый компонент', 'Компонент сохраняется сразу в двух видах: HTML и Dart.', ['HTML-превью видно сразу.', 'Компилировать проверяет Dart в DartPad (нужен интернет), там нажмите Run.', 'Сохранить пишет папку library/имя и отправляет её в GitHub, там один раз соберётся Flutter-превью.']),
};

/// Общая шапка программы: путь открытого экрана слева и «Обновить» справа (правило «Шапка программы»).
class HeadSlot {
  const HeadSlot(this.crumbs, this.title, {this.onRefresh, this.refreshTip = 'Обновить', this.actions = const []});
  /// Круглые кнопки справа от названия
  final List<Widget> actions;
  final List<(String, VoidCallback)> crumbs;
  final String title;
  final Future<void> Function()? onRefresh;
  final String refreshTip;
}

class HeadNav {
  /// Что показать в шапке для раздела: номер вкладки → путь и своё «Обновить».
  static final slots = ValueNotifier<Map<int, HeadSlot>>({});
  static void set(int tab, HeadSlot? s) {
    final m = {...slots.value};
    if (s == null) {
      m.remove(tab);
    } else {
      m[tab] = s;
    }
    slots.value = m;
  }
}

/// Путь в шапке: «Проекты › FinTrack».
class HeadCrumbs extends StatelessWidget {
  const HeadCrumbs(this.slot, {super.key});
  final HeadSlot slot;
  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    return Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
      for (final (t, f) in slot.crumbs) ...[
        _Crumb(t, f),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: Text('›', style: TextStyle(fontSize: 14, color: p.mut.withValues(alpha: .5)))),
      ],
      Padding(padding: const EdgeInsets.symmetric(horizontal: 5), child: Text(slot.title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink))),
      for (final a in slot.actions) Padding(padding: const EdgeInsets.only(left: 6), child: a),
    ]);
  }
}

/// Шапка страницы: заголовок 28, действия, «?», «Обновление».
class DTop extends StatefulWidget {
  const DTop(this.title, {super.key, this.actions = const [], this.help, this.crumbs = const [], this.after = const []});
  final String title;
  final List<Widget> actions;
  /// Хлебные крошки над заголовком: «Компоненты › Основа ›»
  final List<(String, VoidCallback)> crumbs;
  /// После «?»: переключатели HTML/Dart и темы
  final List<Widget> after;
  final String? help;
  @override
  State<DTop> createState() => _DTopState();
}

class _DTopState extends State<DTop> {
  final _link = LayerLink();
  OverlayEntry? _help;

  void _toggleHelp() {
    if (_help != null) return _closeHelp();
    final h = deskHelp[widget.help];
    if (h == null) return;
    _help = OverlayEntry(builder: (c) {
      final p = dp(c);
      return Stack(children: [
        Positioned.fill(child: GestureDetector(behavior: HitTestBehavior.translucent, onTap: _closeHelp)),
        CompositedTransformFollower(
          link: _link,
          targetAnchor: Alignment.bottomRight,
          followerAnchor: Alignment.topRight,
          offset: const Offset(0, 8),
          child: Material(
            color: p.card,
            elevation: 16,
            shadowColor: Colors.black,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: BorderSide(color: p.line)),
            child: Container(
              width: 380,
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(h.$1, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.ink)),
                const SizedBox(height: 10),
                Text(h.$2, style: TextStyle(fontSize: 14, color: p.mut, height: 1.5)),
                const SizedBox(height: 10),
                for (final x in h.$3)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('•  ', style: TextStyle(color: p.mut)),
                      Expanded(child: Text(x, style: TextStyle(fontSize: 14, color: p.mut, height: 1.5))),
                    ]),
                  ),
              ]),
            ),
          ),
        ),
      ]);
    });
    Overlay.of(context).insert(_help!);
    setState(() {});
  }

  void _closeHelp() {
    _help?.remove();
    _help = null;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _help?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    final d = Desk.i;
    return ListenableBuilder(
      listenable: d,
      builder: (context, _) {
        final n = d.upd != null && d.upd!.ok ? d.upd!.changes.length : 0;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
          decoration: BoxDecoration(color: p.bg.withValues(alpha: .9), border: Border(bottom: BorderSide(color: p.line))),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                if (widget.crumbs.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Row(children: [
                      for (final (t, f) in widget.crumbs) ...[
                        _Crumb(t, f),
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: Text('›', style: TextStyle(fontSize: 14, color: p.mut.withValues(alpha: .5)))),
                      ],
                    ]),
                  ),
                Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 28, height: 1.1, fontWeight: FontWeight.w700, letterSpacing: -.56, color: p.ink)),
              ]),
            ),
            for (final a in widget.actions) ...[a, const SizedBox(width: 10)],
            if (widget.help != null) ...[
              CompositedTransformTarget(link: _link, child: DIcb(Icons.help_outline_rounded, big: true, tip: 'Подсказка', on: _help != null, onTap: _toggleHelp)),
              const SizedBox(width: 10),
            ],
            for (final a in widget.after) ...[a, const SizedBox(width: 10)],
            if (d.git && n > 0) DPill('Обновление · $n', acc: true, dot: p.run, onTap: () => updDialog(context)),
          ]),
        );
      },
    );
  }
}

class _Crumb extends StatefulWidget {
  const _Crumb(this.t, this.f);
  final String t;
  final VoidCallback f;
  @override
  State<_Crumb> createState() => _CrumbState();
}

class _CrumbState extends State<_Crumb> {
  bool h = false;
  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => h = true),
      onExit: (_) => setState(() => h = false),
      child: GestureDetector(
        onTap: widget.f,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          decoration: BoxDecoration(color: h ? p.card : Colors.transparent, borderRadius: BorderRadius.circular(7)),
          child: Text(widget.t, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: h ? p.ink : p.mut)),
        ),
      ),
    );
  }
}

/// Окно в стиле .dlg
Future<T?> deskDialog<T>(BuildContext context, Widget Function(BuildContext, StateSetter) body, {double width = 520}) {
  final p = dp(context);
  return showDialog<T>(
    context: context,
    barrierColor: Colors.black54,
    builder: (c) => Dialog(
      backgroundColor: p.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: BorderSide(color: p.line)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: Padding(padding: const EdgeInsets.all(22), child: StatefulBuilder(builder: body)),
      ),
    ),
  );
}

Widget dlgTitle(BuildContext c, String t) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(t, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: dp(c).ink)));
Widget dlgNote(BuildContext c, String t) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(t, style: TextStyle(fontSize: 13, color: dp(c).mut, height: 1.5)));
Widget dlgErr(BuildContext c, String t) => t.isEmpty ? const SizedBox() : Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(t, style: TextStyle(fontSize: 14, color: dp(c).bad)));

void updDialog(BuildContext context) {
  final d = Desk.i;
  final u = d.upd;
  String err = '';
  bool busy = false;
  deskDialog(context, (c, set) {
    final p = dp(c);
    if (u == null || !u.ok) {
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        dlgTitle(c, 'Обновления'),
        dlgErr(c, u?.error.isNotEmpty == true ? u!.error : 'Не удалось проверить.'),
        Align(alignment: Alignment.centerRight, child: DPill('Закрыть', onTap: () => Navigator.pop(c))),
      ]);
    }
    if (u.changes.isEmpty) {
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        dlgTitle(c, 'Обновлений нет'),
        dlgNote(c, 'Ветка ${d.branch} совпадает с GitHub.'),
        Align(alignment: Alignment.centerRight, child: DPill('Закрыть', onTap: () => Navigator.pop(c))),
      ]);
    }
    const kindName = {'new': 'новое', 'mod': 'изменено', 'del': 'удалено'};
    String nameOf(UGroup g) => g.key.startsWith('c:') ? (d.cat.byId(g.title)?.title ?? g.title) : g.key.startsWith('m:') ? (d.mockups.where((m) => m.id == g.title).firstOrNull?.title ?? g.title) : g.title;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      dlgTitle(c, 'Пришли изменения · ${u.behind} ${u.behind == 1 ? 'коммит' : 'коммитов'}'),
      for (final cm in u.commits.take(6))
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text.rich(TextSpan(children: [
            TextSpan(text: cm.msg, style: TextStyle(fontWeight: FontWeight.w600, color: p.ink)),
            TextSpan(text: ' · ${cm.who}, ${cm.when} · ${cm.hash}'),
          ]), style: TextStyle(fontSize: 13, color: p.mut)),
        ),
      const SizedBox(height: 8),
      Flexible(
        child: SingleChildScrollView(
          child: Column(children: [
            for (final g in u.changes)
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(14)),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: (g.kind == 'new' ? p.ok : g.kind == 'del' ? p.bad : p.run).withValues(alpha: .18),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(kindName[g.kind]!, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: g.kind == 'new' ? p.ok : g.kind == 'del' ? p.bad : p.run)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(nameOf(g), style: TextStyle(fontWeight: FontWeight.w600, color: p.ink)),
                      Text('${g.files.take(4).join(', ')}${g.files.length > 4 ? ' …' : ''}', style: TextStyle(fontSize: 12, color: p.mut)),
                    ]),
                  ),
                ]),
              ),
          ]),
        ),
      ),
      const SizedBox(height: 6),
      dlgNote(c, '«Принять» скачает эти изменения в папку Студии (git merge), и они сразу появятся здесь.'),
      dlgErr(c, err),
      Row(mainAxisAlignment: MainAxisAlignment.end, children: [
        DPill('Позже', onTap: () => Navigator.pop(c)),
        const SizedBox(width: 8),
        DPill('Принять', acc: true, icon: Icons.check_rounded, onTap: busy
            ? null
            : () async {
                set(() => busy = true);
                final e = await d.accept();
                if (!c.mounted) return;
                if (e == null) {
                  Navigator.pop(c);
                  toast(context, 'Изменения приняты');
                } else {
                  set(() {
                    busy = false;
                    err = e;
                  });
                }
              }),
      ]),
    ]);
  }, width: 560);
}

void deskSettings(BuildContext context) {
  final d = Desk.i;
  final url = TextEditingController(text: defaultRepoUrl);
  String err = '';
  bool busy = false;
  deskDialog(context, (c, set) {
    final p = dp(c);
    Future<void> run(Future<String?> Function() f) async {
      set(() {
        busy = true;
        err = '';
      });
      final e = await f();
      if (!c.mounted) return;
      set(() {
        busy = false;
        err = e ?? '';
      });
    }

    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      dlgTitle(c, 'Настройки'),
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text.rich(TextSpan(children: [
          const TextSpan(text: 'Сейчас: '),
          TextSpan(text: d.repo ? d.root : 'копия внутри программы (без обновлений)', style: TextStyle(fontWeight: FontWeight.w700, color: p.ink)),
          if (d.git) TextSpan(text: ' · ветка ${d.branch}'),
        ]), style: TextStyle(fontSize: 13, color: p.mut)),
      ),
      dlgNote(c, 'Чтобы видеть изменения агентов и принимать обновления, Студии нужна папка репозитория (git). Выберите уже скачанную папку или скачайте заново.'),
      Wrap(spacing: 8, runSpacing: 8, children: [
        DPill('Выбрать папку', icon: Icons.folder_outlined, onTap: busy
            ? null
            : () => run(() async {
                  final dir = await getDirectoryPath(confirmButtonText: 'Выбрать');
                  if (dir == null) return null;
                  return d.useFolder(dir);
                })),
        if (d.repo) DPill('Открыть текущую', icon: Icons.open_in_new_rounded, onTap: () => d.openPath('')),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(
          child: TextField(
            controller: url,
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: p.card2,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: p.line)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: p.line)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: p.mut)),
            ),
          ),
        ),
        const SizedBox(width: 8),
        DPill(busy ? 'Скачиваю…' : 'Скачать', onTap: busy ? null : () => run(() => d.clone(url.text))),
      ]),
      const SizedBox(height: 10),
      if (d.git) dlgNote(c, 'Папка уже подключена: скачивать не нужно, обновления приходят сами. «Скачать» только подтянет новое, ничего не удалит.'),
      dlgNote(c, 'Для закрытого репозитория git спросит вход в GitHub (на Windows: окно Git Credential Manager). Нужен установленный git.'),
      dlgErr(c, err),
      Row(mainAxisAlignment: MainAxisAlignment.end, children: [
        if (d.repo) ...[
          DPill('Отключить папку', onTap: () async {
            await d.resetFolder();
            set(() {});
          }),
          const SizedBox(width: 8),
        ],
        DPill('Готово', acc: true, onTap: () => Navigator.pop(c)),
      ]),
    ]);
  }, width: 560);
}

/// Поле ввода как .fl input/textarea
InputDecoration deskField(Pal p, {String? hint, double r = 15}) => InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: p.mut.withValues(alpha: .7)),
      isDense: true,
      filled: true,
      fillColor: p.card2,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(r), borderSide: BorderSide(color: p.line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(r), borderSide: BorderSide(color: p.line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(r), borderSide: BorderSide(color: p.mut)),
      disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(r), borderSide: BorderSide(color: p.line)),
    );
