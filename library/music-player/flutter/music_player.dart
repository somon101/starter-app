// Плеер: название, исполнитель, время, перемотка, пауза, назад, вперёд, перемешать, повтор. Нужен tokens.dart.
import 'dart:async';
import 'package:flutter/material.dart';
import 'tokens.dart';

class Track {
  const Track(this.title, this.artist, this.seconds);
  final String title, artist;
  final int seconds;
}

const demoTracks = [
  Track('Neon Rain', 'Рок · Velvet Horizon', 163),
  Track('Тихий вечер над рекой, который никак не хотел заканчиваться', 'Инди · Оркестр северного побережья', 215),
  Track('Glass City', 'Электроника · Nova', 198),
];

class MusicPlayer extends StatefulWidget {
  const MusicPlayer({
    super.key,
    this.tracks = demoTracks,
    this.index = 0,
    this.at = 0,
    this.playing = false,
    this.repeat = 0,
    this.shuffle = false,
    this.onQueue,
  });
  final List<Track> tracks;
  final int index, at;
  final bool playing, shuffle;
  final int repeat; // 0 — выкл, 1 — весь список, 2 — один трек
  final VoidCallback? onQueue;

  @override
  State<MusicPlayer> createState() => _MusicPlayerState();
}

class _MusicPlayerState extends State<MusicPlayer> {
  late int _k = widget.index;
  late double _t = widget.at.toDouble();
  late bool _on = widget.playing, _shuf = widget.shuffle;
  late int _rep = widget.repeat;
  bool _drag = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_on || _drag) return;
      setState(() {
        _t += 1;
        if (_t >= _tr.seconds) {
          if (_rep == 2) {
            _t = 0;
          } else {
            _next(1);
          }
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Track get _tr => widget.tracks[_k];
  void _next(int d) {
    _k = (_k + d + widget.tracks.length) % widget.tracks.length;
    _t = 0;
  }

  String _fmt(double s) => '${s ~/ 60}:${(s.floor() % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final light = Theme.of(context).brightness == Brightness.light;
    final frac = (_t / _tr.seconds).clamp(0.0, 1.0);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(34),
          border: Border.all(color: p.line),
          boxShadow: [BoxShadow(color: light ? p.ink.withValues(alpha: .12) : p.bg.withValues(alpha: .7), blurRadius: 40, offset: const Offset(0, 18))],
        ),
        child: LayoutBuilder(builder: (context, c) {
          final narrow = c.maxWidth <= 280;
          final rb = narrow ? 46.0 : 52.0;
          return Column(mainAxisSize: MainAxisSize.min, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(width: 36),
              const SizedBox(width: 6),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Column(children: [
                    Text(_tr.title, textAlign: TextAlign.center, style: TextStyle(fontSize: 19, height: 1.25, fontWeight: FontWeight.w600, color: p.ink)),
                    const SizedBox(height: 3),
                    Text(_tr.artist, textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, color: p.mut)),
                  ]),
                ),
              ),
              const SizedBox(width: 6),
              _Ib(Icons.queue_play_next, 'В очередь', false, widget.onQueue ?? () {}),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              Text(_fmt(_t), style: TextStyle(fontSize: 12.5, color: p.ink, fontFeatures: const [FontFeature.tabularFigures()])),
              const Spacer(),
              Text(_fmt(_tr.seconds.toDouble()), style: TextStyle(fontSize: 12.5, color: p.ink, fontFeatures: const [FontFeature.tabularFigures()])),
            ]),
            const SizedBox(height: 2),
            LayoutBuilder(builder: (context, c) {
              void seek(double x) => setState(() => _t = (x / c.maxWidth).clamp(0.0, 1.0) * _tr.seconds);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) => seek(d.localPosition.dx),
                onHorizontalDragStart: (d) => setState(() => _drag = true),
                onHorizontalDragUpdate: (d) => seek(d.localPosition.dx),
                onHorizontalDragEnd: (_) => setState(() => _drag = false),
                child: SizedBox(
                  height: 24,
                  child: Stack(clipBehavior: Clip.none, alignment: Alignment.centerLeft, children: [
                    Container(height: 4, decoration: BoxDecoration(color: p.ink.withValues(alpha: .10), borderRadius: BorderRadius.circular(9))),
                    Container(
                      height: 4,
                      width: c.maxWidth * frac,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(9),
                        gradient: LinearGradient(colors: [p.orange.withValues(alpha: 0), p.orange]),
                      ),
                    ),
                    Positioned(
                      left: c.maxWidth * frac - 8,
                      child: AnimatedScale(
                        scale: _drag ? 1.15 : 1,
                        duration: Motion.fast,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: p.orange,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: p.orange.withValues(alpha: .18), spreadRadius: 4)],
                          ),
                        ),
                      ),
                    ),
                  ]),
                ),
              );
            }),
            const SizedBox(height: 8),
            Row(children: [
              _Ib(Icons.shuffle, 'Перемешать', _shuf, () => setState(() => _shuf = !_shuf)),
              const Spacer(),
              _Rb(Icons.skip_previous_rounded, 'Назад', rb, rb, () => setState(() {
                    if (_t > 3) {
                      _t = 0;
                    } else {
                      _next(-1);
                    }
                  })),
              SizedBox(width: narrow ? 6 : 8),
              _Rb(_on ? Icons.pause_rounded : Icons.play_arrow_rounded, _on ? 'Пауза' : 'Играть', narrow ? 72 : 100, rb, () => setState(() => _on = !_on)),
              SizedBox(width: narrow ? 6 : 8),
              _Rb(Icons.skip_next_rounded, 'Вперёд', rb, rb, () => setState(() => _next(1))),
              const Spacer(),
              _Ib(_rep == 2 ? Icons.repeat_one : Icons.repeat, 'Повтор', _rep > 0, () => setState(() => _rep = (_rep + 1) % 3)),
            ]),
          ]);
        }),
      ),
    );
  }
}

class _Ib extends StatelessWidget {
  const _Ib(this.icon, this.tip, this.on, this.onTap);
  final IconData icon;
  final String tip;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return IconButton(
      onPressed: onTap,
      tooltip: tip,
      icon: Icon(icon, size: 20),
      color: on ? p.orange : p.mut,
      hoverColor: p.card2,
      constraints: const BoxConstraints.tightFor(width: 36, height: 36),
      padding: EdgeInsets.zero,
      style: const ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
    );
  }
}

class _Rb extends StatefulWidget {
  const _Rb(this.icon, this.tip, this.w, this.h, this.onTap);
  final IconData icon;
  final String tip;
  final double w, h;
  final VoidCallback onTap;

  @override
  State<_Rb> createState() => _RbState();
}

class _RbState extends State<_Rb> {
  bool _down = false, _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Semantics(
      button: true,
      label: widget.tip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _down = true),
          onTapCancel: () => setState(() => _down = false),
          onTapUp: (_) => setState(() => _down = false),
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _down ? .94 : 1,
            duration: Motion.fast,
            child: AnimatedContainer(
              duration: Motion.fast,
              width: widget.w,
              height: widget.h,
              decoration: BoxDecoration(color: _hover ? Color.lerp(p.card2, p.ink, .15) : p.card2, borderRadius: BorderRadius.circular(999)),
              child: Icon(widget.icon, size: 24, color: p.ink),
            ),
          ),
        ),
      ),
    );
  }
}
