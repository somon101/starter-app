// Общие детали интерфейса: цвета, шторки, сегменты, карточки компонентов, живые превью.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data.dart';
import 'gen/tokens.dart';
import 'gen/registry.dart' as reg;

Pal pal(BuildContext c) => Theme.of(c).extension<Pal>()!;

/// Широкое окно (ПК, планшет боком): компьютерная раскладка.
bool isWide(BuildContext c) => MediaQuery.sizeOf(c).width >= 900;

void toast(BuildContext c, String text) {
  final m = ScaffoldMessenger.of(c);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    content: Text(text, style: TextStyle(color: pal(c).onAccent, fontWeight: FontWeight.w600)),
    backgroundColor: pal(c).accent,
    behavior: SnackBarBehavior.floating,
    duration: const Duration(milliseconds: 1500),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  ));
}

void haptic() => HapticFeedback.selectionClick();

/// Шторка снизу с ручкой.
Future<T?> sheet<T>(BuildContext c, Widget Function(BuildContext) b, {bool full = false}) => showModalBottomSheet<T>(
      context: c,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: pal(c).card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * (full ? .92 : .82)),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Center(
                child: Container(
                    margin: const EdgeInsets.only(top: 8, bottom: 6),
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(color: pal(ctx).line, borderRadius: BorderRadius.circular(2)))),
            Flexible(child: b(ctx)),
          ]),
        ),
      ),
    );

class SheetTitle extends StatelessWidget {
  const SheetTitle(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 10), child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)));
}

class Label extends StatelessWidget {
  const Label(this.text, {super.key, this.pad = const EdgeInsets.fromLTRB(16, 14, 16, 8)});
  final String text;
  final EdgeInsets pad;
  @override
  Widget build(BuildContext context) => Padding(
      padding: pad,
      child: Text(text.toUpperCase(),
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: .7, color: pal(context).mut)));
}

/// Строка списка: значок в квадрате, заголовок, подпись, хвост.
class RowItem extends StatelessWidget {
  const RowItem({super.key, this.icon, this.lead, required this.title, this.sub, this.trail, this.onTap, this.onLong, this.color});
  final IconData? icon;
  final Widget? lead;
  final String title;
  final String? sub;
  final Widget? trail;
  final VoidCallback? onTap, onLong;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final p = pal(context);
    return InkWell(
      onTap: onTap,
      onLongPress: onLong,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(children: [
          lead ??
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, size: 19, color: color ?? p.mut),
              ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5, color: color ?? p.ink)),
              if (sub != null && sub!.isNotEmpty)
                Text(sub!, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: p.mut)),
            ]),
          ),
          if (trail != null) ...[const SizedBox(width: 8), trail!],
        ]),
      ),
    );
  }
}

/// Группа строк в карточке с разделителями.
class Group extends StatelessWidget {
  const Group(this.children, {super.key, this.margin = const EdgeInsets.symmetric(horizontal: 14)});
  final List<Widget> children;
  final EdgeInsets margin;
  @override
  Widget build(BuildContext context) {
    final p = pal(context);
    return Container(
      margin: margin,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: p.line)),
      child: Material(
        type: MaterialType.transparency,
        child: Column(children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) Divider(height: 1, thickness: 1, color: p.line), children[i]],
        ]),
      ),
    );
  }
}

/// Сегменты: HTML | Dart и т. п.
class Seg<T> extends StatelessWidget {
  const Seg({super.key, required this.items, required this.value, required this.onChanged});
  final Map<T, Widget> items;
  final T value;
  final ValueChanged<T> onChanged;
  @override
  Widget build(BuildContext context) {
    final p = pal(context);
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: p.line)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (final e in items.entries)
          GestureDetector(
            onTap: () {
              haptic();
              onChanged(e.key);
            },
            child: AnimatedContainer(
              duration: Motion.normal,
              height: 30,
              padding: const EdgeInsets.symmetric(horizontal: 11),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: e.key == value ? p.card2 : Colors.transparent, borderRadius: BorderRadius.circular(10)),
              child: DefaultTextStyle.merge(
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: e.key == value ? p.ink : p.mut),
                child: IconTheme.merge(data: IconThemeData(size: 17, color: e.key == value ? p.ink : p.mut), child: e.value),
              ),
            ),
          ),
      ]),
    );
  }
}

const statusName = {'ok': 'Одобрен', 'run': 'Обсуждаем', 'no': 'Отклонён'};
Color statusColor(Pal p, String s) => s == 'ok' ? p.ok : s == 'no' ? p.bad : p.run;

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});
  final String status;
  @override
  Widget build(BuildContext context) {
    final c = statusColor(pal(context), status);
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(color: c.withValues(alpha: .13), borderRadius: BorderRadius.circular(12)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 6, height: 6, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(statusName[status] ?? status, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: c)),
      ]),
    );
  }
}

class Avatar extends StatelessWidget {
  const Avatar(this.name, {super.key, this.size = 30});
  final String name;
  final double size;
  @override
  Widget build(BuildContext context) {
    final cols = [
      [const Color(0xFFFDBA74), const Color(0xFFF97316)],
      [const Color(0xFF93C5FD), const Color(0xFF6366F1)],
      [const Color(0xFF86EFAC), const Color(0xFF10B981)],
      [const Color(0xFFF9A8D4), const Color(0xFFDB2777)],
    ][name.codeUnits.fold<int>(0, (a, b) => a + b) % 4];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: cols, begin: Alignment.topLeft, end: Alignment.bottomRight)),
      child: Text(name.isEmpty ? '?' : name[0].toUpperCase(), style: TextStyle(fontSize: size * .4, fontWeight: FontWeight.w700, color: Colors.white)),
    );
  }
}

/// Живое превью варианта компонента (нативный Flutter).
/// Рисуется на «холсте» постоянного размера и вписывается в место — так ничего не вылезает.
class Preview extends StatelessWidget {
  const Preview(this.comp, {super.key, this.variant = 0, this.interactive = true, this.light});
  final Comp comp;
  final int variant;
  final bool interactive;
  final bool? light;

  Size get canvas => comp.phone ? const Size(390, 844) : comp.wide ? const Size(760, 480) : Size(340, comp.height > 0 ? comp.height.clamp(200, 420) : 220);

  @override
  Widget build(BuildContext context) {
    final isLight = light ?? StoreScope.of(context).previewLight;
    final list = reg.variants[comp.id];
    final t = studioTheme(isLight ? Brightness.light : Brightness.dark);
    final p = t.extension<Pal>()!;
    Widget body;
    if (list == null || variant >= list.length) {
      body = Center(child: Text('Нет Dart-превью', style: TextStyle(color: p.mut)));
    } else {
      body = Builder(builder: list[variant]);
      if (!comp.phone) body = Center(child: Padding(padding: const EdgeInsets.all(16), child: body));
    }
    Widget w = Theme(
      data: t,
      child: DefaultTextStyle(
        style: TextStyle(fontFamily: 'Inter', color: p.ink, fontSize: 15),
        child: ColoredBox(color: p.bg, child: SizedBox.fromSize(size: canvas, child: Material(type: MaterialType.transparency, child: body))),
      ),
    );
    if (comp.phone) {
      w = Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(54), border: Border.all(color: const Color(0xFF26262B), width: 12)),
        child: ClipRRect(borderRadius: BorderRadius.circular(42), child: w),
      );
    }
    if (!interactive) w = IgnorePointer(child: w);
    return ColoredBox(color: p.bg, child: FittedBox(fit: BoxFit.contain, child: w));
  }
}

/// Карточка компонента: маленькое превью и подпись.
class CompCard extends StatelessWidget {
  const CompCard(this.comp, {super.key, required this.onTap, this.stage = 112, this.width});
  final Comp comp;
  final VoidCallback onTap;
  final double stage;
  final double? width;
  @override
  Widget build(BuildContext context) {
    final p = pal(context);
    return SizedBox(
      width: width,
      child: Material(
        color: p.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: p.line)),
        child: InkWell(
          onTap: onTap,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(height: comp.wide ? stage * 1.3 : stage, child: Preview(comp, interactive: false)),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 9),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(comp.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                Text(variantsWord(comp.variants.length), style: TextStyle(fontSize: 11.5, color: p.mut)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Сетка карточек в 2 колонки (широкие — на всю строку).
class CompGrid extends StatelessWidget {
  const CompGrid(this.comps, {super.key, required this.open, this.pad = const EdgeInsets.symmetric(horizontal: 14)});
  final List<Comp> comps;
  final void Function(Comp) open;
  final EdgeInsets pad;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: pad,
      child: LayoutBuilder(builder: (context, box) {
        final cols = box.maxWidth >= 600 ? (box.maxWidth / 250).floor() : 2;
        final w = (box.maxWidth - 10 * (cols - 1)) / cols;
        final big = cols > 2;
        return Wrap(spacing: big ? 14 : 10, runSpacing: big ? 14 : 10, children: [
          for (final c in comps)
            CompCard(c, width: c.wide ? (big ? w * 2 + 14 : box.maxWidth) : (big ? (box.maxWidth - 14 * (cols - 1)) / cols : w), stage: big ? 170 : 112, onTap: () => open(c)),
        ]);
      }),
    );
  }
}

/// Шрифт кода.
const mono = TextStyle(fontFamily: 'monospace', fontSize: 12, height: 1.55);
