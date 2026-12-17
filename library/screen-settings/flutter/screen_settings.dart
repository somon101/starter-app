// Экран настроек: профиль, три группы строк со значками, тумблеры «Пауза уведомлений»
// и «Тёмная тема» (меняет тему экрана), «Выйти» с подтверждением, после выхода — ноль и подсказка.
import 'package:flutter/material.dart';
import 'tokens.dart';
import 'icons.dart';

enum SettingsStart { normal, logout, out }

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.start = SettingsStart.normal, this.onBack});
  final SettingsStart start;
  final VoidCallback? onBack;
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool pause = true;
  bool? dark; // null — как у приложения
  late bool sheet = widget.start == SettingsStart.logout, out = widget.start == SettingsStart.out;

  Widget _row(String icon, String title, {Widget? right}) {
    final p = context.pal;
    return Row2(title, leading: SIcon(icon, size: 20, color: p.mut), right: right ?? SIcon(SIcons.chevronRight, size: 18, color: p.mut), onTap: right == null ? () {} : null);
  }

  Widget _body(BuildContext context) {
    final p = context.pal;
    final isDark = dark ?? Theme.of(context).brightness == Brightness.dark;
    final Widget main = out
        ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const EmptyState(title: 'Вы вышли из аккаунта', hint: 'Войдите снова, чтобы увидеть настройки.'),
            const Spacer(),
            Btn('Войти', wide: true, onTap: () => setState(() => out = false)),
          ])
        : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(children: [
                Tooltip(
                  message: 'Назад',
                  child: GestureDetector(
                    onTap: widget.onBack,
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: p.card, border: Border.all(color: p.line)),
                      child: SIcon(SIcons.chevronLeft, size: 20, color: p.ink),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text('Настройки', textAlign: TextAlign.center, style: TextStyle(color: p.ink, fontSize: 17, fontWeight: FontWeight.w700))),
                const SizedBox(width: 48),
              ]),
            ),
            const SizedBox(height: Space.md),
            GestureDetector(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(Radii.card), border: Border.all(color: p.line)),
                child: Row(children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: p.card2, border: Border.all(color: p.line)),
                    child: Text('БР', style: TextStyle(color: p.ink, fontSize: 18, fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Будиарти Рамлан', style: TextStyle(color: p.ink, fontSize: 16, fontWeight: FontWeight.w700)),
                      Text('@budiarti12', style: TextStyle(color: p.mut, fontSize: FontSize.small)),
                    ]),
                  ),
                  const SizedBox(width: 12),
                  SIcon(SIcons.chevronRight, size: 18, color: p.mut),
                ]),
              ),
            ),
            const SizedBox(height: Space.md),
            Group([
              _row(SIcons.bell, 'Пауза уведомлений', right: Toggle(value: pause, onChanged: (v) => setState(() => pause = v))),
              _row(SIcons.settings, 'Общие настройки'),
            ]),
            const SizedBox(height: Space.md),
            Group([
              _row(SIcons.moon, 'Тёмная тема', right: Toggle(value: isDark, onChanged: (v) => setState(() => dark = v))),
              _row(SIcons.globe, 'Язык'),
              _row(SIcons.user, 'Контакты'),
            ]),
            const SizedBox(height: Space.md),
            Group([
              _row(SIcons.help, 'Вопросы и ответы'),
              _row(SIcons.file, 'Условия использования'),
              _row(SIcons.shield, 'Конфиденциальность'),
            ]),
            const SizedBox(height: Space.md),
            const Spacer(),
            Btn('Выйти', kind: BtnKind.danger, icon: SIcons.logout, wide: true, onTap: () => setState(() => sheet = true)),
          ]);
    return Container(
      color: p.bg,
      child: Stack(children: [
        Positioned.fill(
          child: LayoutBuilder(
            builder: (c, box) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(Space.lg, 40, Space.lg, Space.lg),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: (box.maxHeight - 56).clamp(0, double.infinity)),
                child: IntrinsicHeight(child: main),
              ),
            ),
          ),
        ),
        if (sheet && !out) ...[
          Positioned.fill(child: GestureDetector(onTap: () => setState(() => sheet = false), child: const ColoredBox(color: Color(0x88000000)))),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(Space.lg, 10, Space.lg, Space.xl),
              decoration: BoxDecoration(color: p.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Center(child: Container(width: 40, height: 5, decoration: BoxDecoration(color: p.off, borderRadius: BorderRadius.circular(9)))),
                const SizedBox(height: Space.md),
                Text('Выйти из аккаунта?', style: TextStyle(color: p.ink, fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: Space.md),
                Text('Данные на телефоне останутся, войти можно в любой момент.', style: TextStyle(color: p.mut, fontSize: 14)),
                const SizedBox(height: Space.md),
                Btn('Выйти', kind: BtnKind.danger, wide: true, onTap: () => setState(() {
                  sheet = false;
                  out = true;
                })),
                const SizedBox(height: Space.md),
                Btn('Отмена', kind: BtnKind.secondary, wide: true, onTap: () => setState(() => sheet = false)),
              ]),
            ),
          ),
        ],
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (dark == null) return _body(context);
    return Theme(data: studioTheme(dark! ? Brightness.dark : Brightness.light), child: Builder(builder: _body));
  }
}
