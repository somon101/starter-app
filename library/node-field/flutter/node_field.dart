// Поле узлов: блоки на точечном поле, связи между портами, «+ Блок» вверху справа.
// Название блока пишете сами, внутри «Просто блок» или «Код». Нажатие на блок с кодом открывает плавающее окно-терминал:
// правка кода, номера строк, запуск. Связь тянется от порта к порту в обе стороны, нажатие на линию убирает её,
// блоки двигаются за шапку, двойное нажатие — переименовать, добавить или убрать код, удалить.
// Во Flutter нет JavaScript: «Запуск» понимает строки log(...) и return с числами, текстом, + - * / и input.
// Нужны tokens.dart, icons.dart, sounds.dart, button.dart, field.dart.
import 'dart:math' as math;
import 'dart:ui' show ImageFilter, PathMetric;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'tokens.dart';
import 'icons.dart';
import 'sounds.dart';
import 'button.dart';
import 'field.dart';

const _sw = 600.0, _sh = 440.0, _nw = 204.0;
const _mono = TextStyle(fontFamily: 'monospace', fontFamilyFallback: ['SFMono-Regular', 'Consolas', 'Menlo']);

class _Row {
  _Row(this.inKey, this.inLabel, [this.outKey, this.outLabel]);
  final String? inKey;
  final String inLabel;
  final String? outKey, outLabel;
}

class _Node {
  _Node(this.id, this.x, this.y, this.t, this.ic, this.rows, {this.code, this.z = 1});
  final String id;
  double x, y;
  String t, ic;
  final List<_Row> rows;
  String? code;
  int z;
  double get h => 1 + 41 + 13 + rows.length * 22 + (code != null ? 31 : 0) + 17 + 1;
  Rect get rect => Rect.fromLTWH(x, y, _nw, h);
  double portY(int i) => y + 1 + 41 + 13 + i * 22 + 11;
}

class _Link {
  _Link(this.from, this.to);
  final String from, to; // «блок.порт»
}

List<_Node> _start() => [
      _Node('actor', 356, 32, 'Исполнитель', SIcons.user, [_Row('knowledge', 'Знания'), _Row('memory', 'Память', 'actions', 'Действия'), _Row('tools', 'Инструменты', 'messages', 'Сообщения')], z: 5),
      _Node('tool', 256, 110, 'Инструмент', SIcons.wrench, [_Row('in', 'Вход', 'output', 'Выход')], z: 2),
      _Node('knowledge', 20, 187, 'Знания', SIcons.bookOpen, [_Row('in', 'Вход', 'output', 'Выход')], z: 3),
      _Node('memory', 336, 283, 'Память', SIcons.brain, [_Row('in', 'Вход', 'output', 'Выход')], z: 4),
    ];

class NodeField extends StatefulWidget {
  const NodeField({super.key});
  @override
  State<NodeField> createState() => _NodeFieldState();
}

class _Out {
  _Out(this.k, this.t);
  final String k, t; // c — команда, ok, er, mu, '' — обычный вывод
}

class _NodeFieldState extends State<NodeField> {
  List<_Node> n = _start();
  List<_Link> l = [_Link('knowledge.output', 'actor.tools')];
  int zTop = 10, cnt = 0;
  String? sel, tw; // выделенный блок, блок в терминале
  Set<String> runN = {}, errN = {};
  Set<int> runL = {};
  List<_Out> out = [];
  Offset? twPos;
  final code = TextEditingController();
  final codeScroll = ScrollController();
  // перетаскивание
  _Node? drag;
  Offset dragD = Offset.zero, down = Offset.zero;
  bool moved = false;
  ({String ref, bool out, Offset a})? lk;
  Offset? lkTo;
  String? tgt;
  String? lastTapId;
  DateTime lastTap = DateTime(0);
  double scale = 1;

  @override
  void dispose() {
    code.dispose();
    codeScroll.dispose();
    super.dispose();
  }

  _Node? node(String id) => n.where((e) => e.id == id).firstOrNull;
  String nm(String id) => node(id)?.t ?? id;

  Offset? anchor(String ref, bool isOut) {
    final parts = ref.split('.');
    final nd = node(parts[0]);
    if (nd == null) return null;
    for (var i = 0; i < nd.rows.length; i++) {
      final r = nd.rows[i];
      if ((isOut ? r.outKey : r.inKey) == parts[1]) return Offset(isOut ? nd.x + _nw : nd.x, nd.portY(i));
    }
    return null;
  }

  String portLabel(String ref, bool isOut) {
    final parts = ref.split('.');
    final nd = node(parts[0]);
    for (final r in nd?.rows ?? <_Row>[]) {
      if (isOut && r.outKey == parts[1]) return r.outLabel!;
      if (!isOut && r.inKey == parts[1]) return r.inLabel;
    }
    return parts[1];
  }

  // порт под точкой: левая половина строки — вход, правая — выход, плюс 11 точек за краем
  ({String ref, bool out})? portAt(Offset p) {
    for (final nd in [...n]..sort((a, b) => b.z.compareTo(a.z))) {
      if (p.dx < nd.x - 11 || p.dx > nd.x + _nw + 11) continue;
      for (var i = 0; i < nd.rows.length; i++) {
        if ((p.dy - nd.portY(i)).abs() > 11) continue;
        final r = nd.rows[i];
        final isOut = p.dx > nd.x + _nw / 2;
        final key = isOut ? r.outKey : r.inKey;
        if (key != null) return (ref: '${nd.id}.$key', out: isOut);
      }
      if (nd.rect.contains(p)) return null;
    }
    return null;
  }

  _Node? headAt(Offset p) {
    for (final nd in [...n]..sort((a, b) => b.z.compareTo(a.z))) {
      if (!nd.rect.contains(p)) continue;
      final dy = p.dy - nd.y;
      final pvTop = nd.h - 17 - 1 - 31;
      if (dy <= 42 || (nd.code != null && dy >= pvTop && dy <= pvTop + 31)) return nd;
      return null;
    }
    return null;
  }

  int? linkAt(Offset p) {
    for (var i = l.length - 1; i >= 0; i--) {
      final a = anchor(l[i].from, true), b = anchor(l[i].to, false);
      if (a == null || b == null) continue;
      for (final PathMetric m in linkPath(a, b).computeMetrics()) {
        for (double d = 0; d < m.length; d += 4) {
          final t = m.getTangentForOffset(d);
          if (t != null && (t.position - p).distance < 8) return i;
        }
      }
    }
    return null;
  }

  void onDown(Offset p) {
    final pt = portAt(p);
    if (pt != null) {
      setState(() { lk = (ref: pt.ref, out: pt.out, a: anchor(pt.ref, pt.out)!); lkTo = p; });
      return;
    }
    final h = headAt(p);
    if (h != null) {
      setState(() { drag = h; dragD = p - Offset(h.x, h.y); down = p; moved = false; h.z = ++zTop; });
      return;
    }
    final li = linkAt(p);
    if (li != null) { setState(() => l.removeAt(li)); SSound.play('tick'); }
  }

  void onMove(Offset p) {
    if (drag != null) {
      if ((p - down).distance > 4) moved = true;
      setState(() { drag!.x = (p.dx - dragD.dx).clamp(0, _sw - _nw); drag!.y = (p.dy - dragD.dy).clamp(0, _sh - drag!.h); });
    } else if (lk != null) {
      final q = portAt(p);
      final ok = q != null && q.out != lk!.out && q.ref.split('.')[0] != lk!.ref.split('.')[0];
      setState(() { tgt = ok ? q.ref : null; lkTo = ok ? anchor(q.ref, q.out) : p; });
    }
  }

  void onUp() {
    if (drag != null) {
      final d = drag!;
      drag = null;
      if (!moved) tap(d.id);
      setState(() {});
    }
    if (lk != null) {
      if (tgt != null) {
        final from = lk!.out ? lk!.ref : tgt!, to = lk!.out ? tgt! : lk!.ref;
        if (!l.any((e) => e.from == from && e.to == to)) { l.add(_Link(from, to)); SSound.play('tick'); }
      }
      setState(() { lk = null; lkTo = null; tgt = null; });
    }
  }

  // нажатие на блок: с кодом — терминал, без кода — выделить; двойное — окно блока
  void tap(String id) {
    final now = DateTime.now();
    final dbl = lastTapId == id && now.difference(lastTap).inMilliseconds < 350;
    lastTapId = id;
    lastTap = now;
    final nd = node(id)!;
    if (dbl) { closeTw(); dialog(nd); return; }
    if (nd.code != null) { openTw(id); return; }
    SSound.play('tick');
    setState(() { tw = null; sel = sel == id ? null : id; });
  }

  void openTw(String id) {
    final nd = node(id)!;
    SSound.play('tick');
    setState(() {
      if (tw != id) { out = [_Out('mu', 'Ctrl+Enter или кнопка запуска. input — что пришло по связям, log() — вывод сюда')]; twPos = null; }
      tw = id; sel = id; code.text = nd.code ?? '';
    });
  }

  void closeTw() => setState(() { tw = null; sel = null; });

  void remove(String id) {
    setState(() { n.removeWhere((e) => e.id == id); l.removeWhere((e) => e.from.startsWith('$id.') || e.to.startsWith('$id.')); if (tw == id) tw = null; if (sel == id) sel = null; });
  }

  // запуск: сначала блоки слева по связям, их результат — во входы этого блока
  void run(String id) {
    final t0 = DateTime.now();
    final memo = <String, Object?>{}, used = <int>{};
    final o = <_Out>[_Out('c', 'запуск ${nm(id).toLowerCase()}')];
    setState(() { runN = {}; errN = {}; runL = {}; });
    Object? calc(String nid, List<String> stack) {
      if (memo.containsKey(nid)) return memo[nid];
      if (stack.contains(nid)) throw 'связи идут по кругу: ${[...stack, nid].map(nm).join(' → ')}';
      final nd = node(nid)!;
      final input = <String, Object?>{};
      for (var i = 0; i < l.length; i++) {
        if (!l[i].to.startsWith('$nid.')) continue;
        final v = calc(l[i].from.split('.')[0], [...stack, nid]);
        final key = portLabel(l[i].to, false).toLowerCase();
        used.add(i);
        input[key] = input.containsKey(key) ? [...(input[key] is List ? input[key] as List : [input[key]]), v] : v;
      }
      try {
        final r = _Mini(input, (s) => o.add(_Out('', (nid != id ? '${nm(nid)}: ' : '') + s))).exec(nd.code ?? '');
        runN.add(nid);
        return memo[nid] = r;
      } catch (e) {
        errN.add(nid);
        throw '${nm(nid)}: $e';
      }
    }
    try {
      final r = calc(id, []);
      runL = used;
      o.add(_Out('ok', '= ${_show(r)}'));
      o.add(_Out('mu', 'готово за ${math.max(1, DateTime.now().difference(t0).inMilliseconds)} мс'));
    } catch (e) {
      o.add(_Out('er', 'ошибка: $e'));
    }
    SSound.play('tick');
    setState(() => out = o);
    Future.delayed(const Duration(milliseconds: 1600), () { if (mounted) setState(() { runN = {}; runL = {}; }); });
  }

  // окно «Новый блок» / «Блок»: название пишете сами, вид — обычный или с кодом
  Future<void> dialog(_Node? e) async {
    final p = context.pal;
    final name = TextEditingController(text: e?.t ?? '');
    final cd = TextEditingController(text: e?.code ?? '');
    var kind = e?.code != null ? 'code' : 'plain';
    String? err;
    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Закрыть',
      barrierColor: Colors.black.withValues(alpha: .45),
      transitionDuration: const Duration(milliseconds: 200),
      transitionBuilder: (c, an, _, ch) => FadeTransition(opacity: an, child: SlideTransition(position: Tween(begin: const Offset(0, .02), end: Offset.zero).animate(an), child: ch)),
      pageBuilder: (c, a1, a2) => StatefulBuilder(builder: (c, ss) {
        void save() {
          final t = name.text.trim();
          if (t.isEmpty) { ss(() => err = 'Напишите название'); return; }
          final cv = kind == 'code' ? cd.text : null;
          setState(() {
            if (e != null) {
              e.t = t; e.code = cv;
              if (cv != null && e.ic == SIcons.cube) e.ic = SIcons.code;
              if (cv == null && e.ic == SIcons.code) e.ic = SIcons.cube;
            } else {
              const spots = [Offset(20, 30), Offset(20, 290), Offset(90, 350), Offset(150, 40), Offset(150, 300), Offset(170, 200)];
              cnt++;
              final sp = spots.where((s) => !n.any((q) => (q.x - s.dx).abs() < 150 && (q.y - s.dy).abs() < 90)).firstOrNull ?? Offset(20 + (cnt * 24) % 160, 30 + (cnt * 36) % 300);
              final id = 'b${DateTime.now().microsecondsSinceEpoch}';
              n.add(_Node(id, sp.dx, sp.dy, t, cv != null ? SIcons.code : SIcons.cube, [_Row('in', 'Вход', 'output', 'Выход')], code: cv, z: ++zTop));
              if (cv != null) Future.delayed(const Duration(milliseconds: 180), () => openTw(id));
            }
          });
          SSound.play('tick');
          Navigator.pop(c);
        }
        Widget segBtn(String v, String label) => GestureDetector(
              onTap: () { SSound.play('tick'); ss(() => kind = v); },
              child: Container(
                constraints: const BoxConstraints(minHeight: 38),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: kind == v ? p.accent : null, borderRadius: BorderRadius.circular(999)),
                child: Text(label, style: TextStyle(color: kind == v ? p.onAccent : p.mut, fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            );
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Material(
              color: p.card,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: BorderSide(color: p.line)),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(18),
                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(children: [
                      Expanded(child: Text(e != null ? 'Блок' : 'Новый блок', style: TextStyle(color: p.ink, fontSize: 20, fontWeight: FontWeight.w700))),
                      GestureDetector(onTap: () => Navigator.pop(c), child: Container(width: 34, height: 34, alignment: Alignment.center,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: p.card2, border: Border.all(color: p.line)), child: SIcon(SIcons.close, size: 16, color: p.mut))),
                    ]),
                    const SizedBox(height: 14),
                    Field('Название', hint: 'Например, Оплата', controller: name, error: err, onChanged: (_) { if (err != null) ss(() => err = null); }),
                    const SizedBox(height: 14),
                    Text('Что внутри', style: TextStyle(color: p.mut, fontSize: FontSize.small)),
                    const SizedBox(height: 6),
                    Align(alignment: Alignment.centerLeft, child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(999), border: Border.all(color: p.line)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [segBtn('plain', 'Просто блок'), segBtn('code', 'Код')]),
                    )),
                    const SizedBox(height: 14),
                    if (kind == 'code') ...[
                      Text('Код (нажмёте на блок — откроется в терминале)', style: TextStyle(color: p.mut, fontSize: FontSize.small)),
                      const SizedBox(height: 6),
                      TextField(controller: cd, minLines: 4, maxLines: 8, style: _mono.copyWith(color: p.ink, fontSize: 13),
                          decoration: InputDecoration(hintText: '// input — что пришло по связям\nreturn input.вход', hintStyle: _mono.copyWith(color: p.mut, fontSize: 13), filled: true, fillColor: p.card2,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.item), borderSide: BorderSide(color: p.line)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.item), borderSide: BorderSide(color: p.line)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.item), borderSide: BorderSide(color: p.accent)))),
                    ] else
                      Text('Блок без кода: только название и связи. Код можно добавить позже — дважды нажмите на блок.', style: TextStyle(color: p.mut, fontSize: 14)),
                    const SizedBox(height: 14),
                    Btn(e != null ? 'Сохранить' : 'Создать', wide: true, onTap: save),
                    if (e != null) ...[
                      const SizedBox(height: 8),
                      Btn('Удалить блок', wide: true, kind: BtnKind.danger, onTap: () { remove(e.id); SSound.play('tick'); Navigator.pop(c); }),
                    ],
                  ]),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget nodeW(_Node nd, Pal p) {
    final ring = errN.contains(nd.id) ? p.bad : runN.contains(nd.id) ? p.ok : sel == nd.id ? p.nodeLink : null;
    final hit = <String>{for (final e in l) ...[e.from, e.to]};
    final lab = TextStyle(color: p.nodePort, fontSize: 10.5, letterSpacing: .42, height: 1);
    Widget port(String? key, String label, bool isOut) {
      final ref = '${nd.id}.$key';
      final on = key != null && (hit.contains(ref) || tgt == ref);
      return SizedBox(height: 22, child: Stack(clipBehavior: Clip.none, children: [
        Align(alignment: isOut ? Alignment.centerRight : Alignment.centerLeft,
            child: Padding(padding: EdgeInsets.only(left: isOut ? 0 : 16, right: isOut ? 15 : 0), child: Text(label.toUpperCase(), style: lab, maxLines: 1, softWrap: false))),
        if (on) Positioned(top: 5, bottom: 5, left: isOut ? null : -1, right: isOut ? -1 : null, child: Container(width: 2, color: p.nodeLink)),
      ]));
    }
    String first(String c) => c.split('\n').map((e) => e.trim()).firstWhere((e) => e.isNotEmpty && !e.startsWith('//'), orElse: () => c.split('\n').first.trim());
    return Positioned(
      left: nd.x, top: nd.y, width: _nw,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            decoration: BoxDecoration(
              color: p.nodeInk.withValues(alpha: .085),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ring ?? p.nodeLine, width: ring != null ? 2 : 1),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(height: 1, color: p.nodeEdge.withValues(alpha: ring != null ? 0 : 1)),
              Container(
                height: 40,
                padding: const EdgeInsets.fromLTRB(16, 0, 15, 0),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.nodeLine))),
                child: Row(children: [
                  Expanded(child: Text(nd.t.toUpperCase(), maxLines: 1, overflow: TextOverflow.fade, softWrap: false, style: TextStyle(color: p.nodeInk, fontSize: 14, letterSpacing: 1.4, height: 1))),
                  SIcon(nd.ic, size: 16, color: p.nodeInk),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 13, bottom: 17),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (final r in nd.rows) Row(children: [Expanded(child: port(r.inKey, r.inLabel, false)), if (r.outKey != null) port(r.outKey, r.outLabel!, true)]),
                  if (nd.code != null)
                    Container(
                      height: 29, margin: const EdgeInsets.fromLTRB(16, 2, 16, 0), padding: const EdgeInsets.only(top: 8),
                      decoration: BoxDecoration(border: Border(top: BorderSide(color: p.nodeLine))),
                      child: Text(first(nd.code!).isEmpty ? '// пусто' : first(nd.code!), maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: _mono.copyWith(color: p.nodePort.withValues(alpha: .6), fontSize: 10.5, height: 1.5)),
                    ),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget term(Pal p, double w, bool dock) {
    final nd = node(tw!)!;
    final lines = code.text.split('\n').length;
    Widget hb(String ic, String tip, VoidCallback f, {Color? c}) => Tooltip(message: tip, child: GestureDetector(onTap: f, child: Container(
        width: 30, height: 30, margin: const EdgeInsets.only(left: 8), alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: p.nodeLine)), child: SIcon(ic, size: 14, color: c ?? p.nodePort))));
    final mono12 = _mono.copyWith(fontSize: 12, height: 1.65);
    const strut = StrutStyle(fontSize: 12, height: 1.65, forceStrutHeight: true);
    Color oc(String k) => switch (k) { 'c' => p.nodeInk, 'ok' => p.ok, 'er' => p.bad, 'mu' => p.nodePort.withValues(alpha: .55), _ => p.nodePort };
    final box = Container(
      width: dock ? null : w,
      decoration: BoxDecoration(color: p.nodePage, borderRadius: BorderRadius.circular(16), border: Border.all(color: p.nodeLine),
          boxShadow: dock ? null : [BoxShadow(color: Colors.black.withValues(alpha: .45), blurRadius: 50, offset: const Offset(0, 18))]),
      clipBehavior: Clip.antiAlias,
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        GestureDetector(
          onPanUpdate: dock ? null : (d) => setState(() => twPos = (twPos ?? Offset.zero) + d.delta),
          child: Container(
            height: 41, padding: const EdgeInsets.fromLTRB(14, 0, 8, 0),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.nodeLine))),
            child: Row(children: [
              SIcon(SIcons.terminal, size: 16, color: p.nodeInk),
              const SizedBox(width: 8),
              Expanded(child: Text('КОД · ${nd.t.toUpperCase()}', maxLines: 1, overflow: TextOverflow.fade, softWrap: false, style: TextStyle(color: p.nodeInk, fontSize: 13, letterSpacing: 1.3))),
              hb(SIcons.play, 'Запуск', () => run(nd.id)),
              hb(SIcons.trash, 'Удалить блок', () { SSound.play('tick'); remove(nd.id); }, c: p.bad),
              hb(SIcons.close, 'Закрыть', () { SSound.play('tick'); closeTw(); }),
            ]),
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72, maxHeight: 260),
          child: SingleChildScrollView(
            controller: codeScroll,
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
                  child: Text([for (var i = 1; i <= lines; i++) '$i'].join('\n'), textAlign: TextAlign.right, strutStyle: strut, style: mono12.copyWith(color: p.nodePort.withValues(alpha: .4)))),
              Expanded(child: CallbackShortcuts(
                bindings: {
                  const SingleActivator(LogicalKeyboardKey.enter, control: true): () => run(nd.id),
                  const SingleActivator(LogicalKeyboardKey.enter, meta: true): () => run(nd.id),
                },
                child: TextField(
                  controller: code, maxLines: null, strutStyle: strut, style: mono12.copyWith(color: p.nodeInk), cursorColor: p.nodeLink,
                  decoration: const InputDecoration(isCollapsed: true, border: InputBorder.none, contentPadding: EdgeInsets.fromLTRB(4, 10, 14, 10)),
                  onChanged: (v) => setState(() => nd.code = v),
                ),
              )),
            ]),
          ),
        ),
        Container(
          constraints: const BoxConstraints(minHeight: 64, maxHeight: 120),
          decoration: BoxDecoration(border: Border(top: BorderSide(color: p.nodeLine))),
          child: SingleChildScrollView(
            reverse: true,
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final o in out)
                Text.rich(TextSpan(children: [if (o.k == 'c') TextSpan(text: '› ', style: TextStyle(color: p.nodeLink)), TextSpan(text: o.t)]),
                    style: _mono.copyWith(color: oc(o.k), fontSize: 11.5, height: 1.6)),
            ]),
          ),
        ),
      ]),
    );
    return box;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return LayoutBuilder(builder: (c, bx) {
      final w = bx.maxWidth;
      scale = math.max(.5, math.min(1, w / _sw));
      final dock = w < 520;
      final sorted = [...n]..sort((a, b) => a.z.compareTo(b.z));
      Offset toStage(Offset g) => g; // Listener внутри FittedBox: точки уже в координатах поля
      final stage = SizedBox(
        width: _sw, height: _sh,
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (e) => onDown(toStage(e.localPosition)),
          onPointerMove: (e) => onMove(toStage(e.localPosition)),
          onPointerUp: (_) => onUp(),
          onPointerCancel: (_) => onUp(),
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: CustomPaint(painter: _Dots(p.nodeDot))),
            for (final nd in sorted) nodeW(nd, p),
            Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _Links(this, p)))),
          ]),
        ),
      );
      final field = Container(
        decoration: BoxDecoration(color: p.nodePage, borderRadius: BorderRadius.circular(20), border: Border.all(color: p.line)),
        clipBehavior: Clip.antiAlias,
        child: Stack(children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            child: SizedBox(
              width: math.max(w - 2, _sw * scale), height: _sh * scale,
              child: Align(alignment: Alignment.topCenter, child: SizedBox(width: _sw * scale, height: _sh * scale,
                  child: FittedBox(fit: BoxFit.fill, child: stage))),
            ),
          ),
          Positioned(
            top: 10, right: 10,
            child: GestureDetector(
              onTap: () { SSound.play('tick'); dialog(null); },
              child: ClipRRect(borderRadius: BorderRadius.circular(999), child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5), child: Container(
                height: 32, padding: const EdgeInsets.fromLTRB(10, 0, 12, 0),
                decoration: BoxDecoration(color: p.nodeInk.withValues(alpha: .085), borderRadius: BorderRadius.circular(999), border: Border.all(color: p.nodeLine)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [SIcon(SIcons.plus, size: 16, color: p.nodeInk), const SizedBox(width: 6),
                  Text('Блок', style: TextStyle(color: p.nodeInk, fontSize: 13, fontWeight: FontWeight.w500))]),
              ))),
            ),
          ),
          if (tw != null && !dock) Builder(builder: (_) {
            final nd = node(tw!)!;
            final ww = math.min(360.0, w - 20);
            final fw = w - 2, fh = _sh * scale;
            final off = (fw - _sw * scale) / 2;
            var x = off + (nd.x + _nw) * scale + 12, y = nd.y * scale;
            if (x + ww > fw - 10) x = off + nd.x * scale - ww - 12;
            if (x < 10) x = (fw - ww) / 2;
            final pos = Offset(x, y) + (twPos ?? Offset.zero);
            return Positioned(left: pos.dx.clamp(0, math.max(0, fw - ww)), top: pos.dy.clamp(10, math.max(10, fh - 120)), child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: fh - 20), child: term(p, ww, false)));
          }),
        ]),
      );
      return SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          field,
          if (tw != null && dock) Padding(padding: const EdgeInsets.only(top: 10), child: term(p, w, true)),
        ]),
      );
    });
  }
}

String _show(Object? v) {
  if (v == null) return 'undefined';
  if (v is double && v == v.roundToDouble() && v.abs() < 1e15) return v.toInt().toString();
  if (v is String) return '"$v"';
  if (v is Map) return '{${v.entries.map((e) => '"${e.key}":${_show(e.value)}').join(',')}}';
  if (v is List) return '[${v.map(_show).join(',')}]';
  return '$v';
}

// упрощённый код блока: строки log(...) и return с числами, текстом, + - * / ( ) и input
class _Mini {
  _Mini(this.input, this.log);
  final Map<String, Object?> input;
  final void Function(String) log;
  late String s;
  int i = 0;

  Object? exec(String code) {
    for (var raw in code.split('\n')) {
      var line = raw.trim();
      if (line.isEmpty || line.startsWith('//')) continue;
      if (line.endsWith(';')) line = line.substring(0, line.length - 1).trim();
      if (line.startsWith('log(') && line.endsWith(')')) {
        final args = <Object?>[];
        _start(line.substring(4, line.length - 1));
        if (s.trim().isNotEmpty) {
          args.add(_expr());
          while (_peek() == ',') { i++; args.add(_expr()); }
          _end();
        }
        log(args.map((a) => a is String ? a : _show(a)).join(' '));
      } else if (line == 'return') {
        return null;
      } else if (line.startsWith('return ')) {
        _start(line.substring(7));
        final v = _expr();
        _end();
        return v;
      } else {
        throw 'во Flutter понятны только log(…) и return …';
      }
    }
    return null;
  }

  void _start(String t) { s = t; i = 0; }
  void _ws() { while (i < s.length && s[i].trim().isEmpty) { i++; } }
  String _peek() { _ws(); return i < s.length ? s[i] : ''; }
  void _end() { if (_peek().isNotEmpty) throw 'непонятно: ${s.substring(i)}'; }

  Object? _expr() {
    var a = _term();
    while (_peek() == '+' || _peek() == '-') {
      final op = s[i++];
      final b = _term();
      if (op == '+') {
        a = (a is num && b is num) ? a + b : '${a is String ? a : _show(a)}${b is String ? b : _show(b)}';
      } else {
        a = _num(a) - _num(b);
      }
    }
    return a;
  }

  Object? _term() {
    var a = _unary();
    while (_peek() == '*' || _peek() == '/' || _peek() == '%') {
      final op = s[i++];
      final b = _num(_unary());
      a = op == '*' ? _num(a) * b : op == '/' ? _num(a) / b : _num(a) % b;
    }
    return a;
  }

  Object? _unary() {
    if (_peek() == '-') { i++; return -_num(_unary()); }
    return _atom();
  }

  Object? _atom() {
    final c = _peek();
    if (c == '(') { i++; final v = _expr(); if (_peek() != ')') throw 'нет «)»'; i++; return v; }
    if (c == "'" || c == '"' || c == '`') {
      final q = s[i++];
      final st = i;
      while (i < s.length && s[i] != q) { i++; }
      if (i >= s.length) throw 'нет закрывающей кавычки';
      return s.substring(st, i++);
    }
    final m = RegExp(r'\d+(\.\d+)?').matchAsPrefix(s, i);
    if (m != null) { i = m.end; return double.parse(m.group(0)!); }
    final id = RegExp(r'[A-Za-zА-Яа-яЁё_$][\wА-Яа-яЁё$]*').matchAsPrefix(s, i);
    if (id != null) {
      i = id.end;
      final name = id.group(0)!;
      if (name == 'true') return true;
      if (name == 'false') return false;
      if (name == 'null' || name == 'undefined') return null;
      if (name != 'input') throw 'неизвестно: $name';
      Object? v = input;
      while (true) {
        if (_peek() == '.') {
          i++;
          final k = RegExp(r'[\wА-Яа-яЁё$]+').matchAsPrefix(s, i);
          if (k == null) throw 'после точки нужно имя';
          i = k.end;
          v = v is Map ? v[k.group(0)!] : null;
        } else if (_peek() == '[') {
          i++;
          final k = _expr();
          if (_peek() != ']') throw 'нет «]»';
          i++;
          v = v is Map ? v['$k'] : v is List && k is num ? (k.toInt() < v.length ? v[k.toInt()] : null) : null;
        } else {
          break;
        }
      }
      return v;
    }
    throw 'непонятно: ${s.substring(i)}';
  }

  double _num(Object? v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? double.nan;
    if (v is bool) return v ? 1 : 0;
    if (v == null) return double.nan;
    return double.nan;
  }
}

class _Dots extends CustomPainter {
  _Dots(this.c);
  final Color c;
  @override
  void paint(Canvas cv, Size s) {
    final pt = Paint()..color = c;
    for (double y = -3.5 + 2.5; y < s.height; y += 32.5) {
      for (double x = -1 + 2.5; x < s.width; x += 32.5) { cv.drawCircle(Offset(x, y), 1.1, pt); }
    }
  }
  @override
  bool shouldRepaint(_Dots o) => o.c != c;
}

// связь с прямыми углами и скруглением 14, как в веб-версии
Path linkPath(Offset a, Offset b) {
  const r0 = 14.0;
  List<Offset> pts;
  if (b.dx - a.dx >= 48) {
    final m = (a.dx + b.dx) / 2;
    pts = [a, Offset(m, a.dy), Offset(m, b.dy), b];
  } else {
    final ym = (a.dy - b.dy).abs() < 30 ? math.max(a.dy, b.dy) + 40 : (a.dy + b.dy) / 2;
    pts = [a, Offset(a.dx + 24, a.dy), Offset(a.dx + 24, ym), Offset(b.dx - 24, ym), Offset(b.dx - 24, b.dy), b];
  }
  final path = Path()..moveTo(pts[0].dx, pts[0].dy);
  for (var i = 1; i < pts.length - 1; i++) {
    final p = pts[i - 1], c = pts[i], n = pts[i + 1];
    final l1 = (c - p).distance, l2 = (n - c).distance;
    if (l1 == 0 || l2 == 0) continue;
    final r = math.min(r0, math.min(l1 / 2, l2 / 2));
    final aa = c - (c - p) / l1 * r, bb = c + (n - c) / l2 * r;
    path..lineTo(aa.dx, aa.dy)..quadraticBezierTo(c.dx, c.dy, bb.dx, bb.dy);
  }
  return path..lineTo(pts.last.dx, pts.last.dy);
}

class _Links extends CustomPainter {
  _Links(this.s, this.p);
  final _NodeFieldState s;
  final Pal p;
  @override
  void paint(Canvas c, Size size) {
    for (var i = 0; i < s.l.length; i++) {
      final a = s.anchor(s.l[i].from, true), b = s.anchor(s.l[i].to, false);
      if (a == null || b == null) continue;
      final pt = Paint()..color = s.runL.contains(i) ? p.ok : p.nodeLink..strokeWidth = 2..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
      c.drawPath(linkPath(a, b), pt);
      c.drawLine(a.translate(0, -5), a.translate(0, 5), pt);
      c.drawLine(b.translate(0, -5), b.translate(0, 5), pt);
    }
    final lk = s.lk, to = s.lkTo;
    if (lk != null && to != null) {
      final path = lk.out ? linkPath(lk.a, to) : linkPath(to, lk.a);
      final pt = Paint()..color = p.nodeLink..strokeWidth = 2..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
      for (final m in path.computeMetrics()) {
        for (double d = 0; d < m.length; d += 10) { c.drawPath(m.extractPath(d, math.min(d + 5, m.length)), pt); }
      }
    }
  }
  @override
  bool shouldRepaint(_Links o) => true;
}
