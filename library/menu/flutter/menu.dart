// Всплывающее меню ⋮. Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';

class MenuItem {
  const MenuItem(this.icon, this.label, this.onTap, {this.danger = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;
}

class MoreMenu extends StatefulWidget {
  const MoreMenu({super.key, required this.items});
  final List<MenuItem> items;

  @override
  State<MoreMenu> createState() => _MoreMenuState();
}

class _MoreMenuState extends State<MoreMenu> with SingleTickerProviderStateMixin {
  final _link = LayerLink();
  late final AnimationController _a = AnimationController(vsync: this, duration: Motion.normal);
  OverlayEntry? _entry;

  void _open() {
    if (_entry != null) return;
    final box = context.findRenderObject() as RenderBox;
    final below = box.localToGlobal(Offset.zero).dy + box.size.height + 200 < MediaQuery.of(context).size.height;
    _entry = OverlayEntry(
      builder: (ctx) => Stack(children: [
        Positioned.fill(child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: _close)),
        CompositedTransformFollower(
          link: _link,
          targetAnchor: below ? Alignment.bottomRight : Alignment.topRight,
          followerAnchor: below ? Alignment.topRight : Alignment.bottomRight,
          offset: Offset(0, below ? 6 : -6),
          child: FadeTransition(
            opacity: _a,
            child: ScaleTransition(
              alignment: below ? Alignment.topRight : Alignment.bottomRight,
              scale: Tween(begin: .86, end: 1.0).animate(CurvedAnimation(parent: _a, curve: Motion.curve)),
              child: _panel(),
            ),
          ),
        ),
      ]),
    );
    Overlay.of(context).insert(_entry!);
    _a.forward(from: 0);
  }

  Future<void> _close() async {
    if (_entry == null) return;
    await _a.reverse();
    _entry?.remove();
    _entry = null;
  }

  Widget _panel() {
    final p = context.pal;
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 210,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: p.card2,
          borderRadius: BorderRadius.circular(Radii.menu),
          border: Border.all(color: p.line),
          boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 24, offset: Offset(0, 8))],
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final it in widget.items)
            InkWell(
              borderRadius: BorderRadius.circular(Radii.item),
              onTap: () {
                _close();
                it.onTap();
              },
              child: SizedBox(
                height: 46,
                child: Row(children: [
                  const SizedBox(width: 6),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(color: p.card, shape: BoxShape.circle),
                    child: Icon(it.icon, size: 18, color: it.danger ? p.bad : p.ink),
                  ),
                  const SizedBox(width: 10),
                  Text(it.label,
                      style: TextStyle(color: it.danger ? p.bad : p.ink, fontSize: FontSize.body, fontWeight: FontWeight.w500)),
                ]),
              ),
            ),
        ]),
      ),
    );
  }

  @override
  void dispose() {
    _entry?.remove();
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return CompositedTransformTarget(
      link: _link,
      child: GestureDetector(
        onTap: _open,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(shape: BoxShape.circle, color: p.card2, border: Border.all(color: p.line)),
          child: Icon(Icons.more_vert_rounded, size: 20, color: p.ink),
        ),
      ),
    );
  }
}
