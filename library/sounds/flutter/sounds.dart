// Звуки Студии: SSound.play('tick') — щелчок выбора, 'done' — успех, 'count' — счёт суммы.
// Звук рисуется в коде по тому же рецепту, что sounds.js, и играет через пакет audioplayers
// (в pubspec.yaml проекта: audioplayers: ^6.8.0). SSound.enabled = false — выключить все.
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'tokens.dart';
import 'icons.dart';

class _Part {
  const _Part.tone(this.t, this.f, this.f2, this.wave, this.a, this.peak, this.d) : noise = false, q = 0;
  const _Part.noise(this.t, this.d, this.peak, this.f, this.q) : noise = true, f2 = 0, wave = '', a = 0.004;
  final bool noise;
  final double t, f, f2, a, peak, d, q;
  final String wave;
  double get end => t + a + d;
}

class SSoundInfo {
  const SSoundInfo(this.name, this.when, this.parts);
  final String name, when;
  final List<_Part> parts;
}

List<_Part> _done() => [
      const _Part.tone(0, 115, 60, 'sine', 0.003, 0.6, 0.35),
      const _Part.noise(0, 0.05, 0.15, 900, 0.7),
      for (final b in const [[293.7, 0.16, 1.6], [440.0, 0.1, 1.4], [587.3, 0.12, 1.8], [740.0, 0.12, 2.0]]) ...[
        _Part.tone(0.01, b[0], 0, 'sine', 0.004, b[1], b[2]),
        _Part.tone(0.01, b[0] * 2.76, 0, 'sine', 0.002, b[1] * 0.25, b[2] * 0.35),
      ],
    ];

List<_Part> _count() {
  final p = <_Part>[];
  var t = 0.0;
  for (var i = 0; i < 14; i++) {
    p.add(_Part.tone(t, 1400.0 + i * 30, 0, 'sine', 0.001, 0.05, 0.02));
    t += (70 + i * 6) / 1000;
  }
  return p;
}

class SSound {
  static const sr = 44100;
  static bool enabled = true;
  static final Map<String, SSoundInfo> all = {
    'tick': const SSoundInfo('Щелчок выбора', 'Смена счёта, выбор из списка', [_Part.tone(0, 2900, 0, 'square', 0.001, 0.12, 0.018), _Part.noise(0, 0.012, 0.1, 4000, 2)]),
    'done': SSoundInfo('Успех', 'Платёж прошёл: глухой удар и колокольчик', _done()),
    'count': SSoundInfo('Счёт суммы', 'Тихие щелчки, пока сумма докручивается', _count()),
  };
  static final _wav = <String, Uint8List>{};

  static double _env(double x, double a, double peak, double d) => x < 0
      ? 0
      : x < a
          ? 0.0001 + (peak - 0.0001) * (x / a)
          : x < a + d
              ? peak * math.pow(0.0001 / peak, (x - a) / d)
              : 0;

  /// Отсчёты звука от -1 до 1, как sSoundRender в sounds.js.
  static Float64List render(String name) {
    final parts = all[name]!.parts;
    final len = parts.map((p) => p.end).reduce(math.max);
    final n = ((len + 0.02) * sr).ceil();
    final out = Float64List(n);
    var seed = 1;
    for (final p in parts) {
      final s0 = (p.t * sr).floor();
      if (!p.noise) {
        var ph = 0.0;
        for (var i = s0; i < n; i++) {
          final x = (i - s0) / sr;
          if (x > p.a + p.d) break;
          final fr = p.f2 != 0 ? p.f * math.pow(p.f2 / p.f, x / (p.a + p.d)) : p.f;
          ph += fr / sr;
          ph -= ph.floorToDouble();
          final w = p.wave == 'square' ? (ph < 0.5 ? 1.0 : -1.0) : p.wave == 'triangle' ? 1 - 4 * (ph - 0.5).abs() : math.sin(2 * math.pi * ph);
          out[i] += w * _env(x, p.a, p.peak, p.d);
        }
      } else {
        final w0 = 2 * math.pi * p.f / sr, al = math.sin(w0) / (2 * p.q), a0 = 1 + al;
        final b0 = al / a0, b2 = -al / a0, a1 = -2 * math.cos(w0) / a0, a2 = (1 - al) / a0;
        var x1 = 0.0, x2 = 0.0, y1 = 0.0, y2 = 0.0;
        for (var i = s0; i < n; i++) {
          final x = (i - s0) / sr;
          if (x > 0.004 + p.d) break;
          seed = (seed * 16807) % 2147483647;
          final v = seed / 1073741823.5 - 1, y = b0 * v + b2 * x2 - a1 * y1 - a2 * y2;
          x2 = x1;
          x1 = v;
          y2 = y1;
          y1 = y;
          out[i] += y * _env(x, 0.004, p.peak, p.d);
        }
      }
    }
    for (var i = 0; i < n; i++) {
      out[i] = out[i].clamp(-1.0, 1.0);
    }
    return out;
  }

  /// WAV 16 бит, моно, 44,1 кГц.
  static Uint8List wav(String name) => _wav.putIfAbsent(name, () {
        final s = render(name), b = ByteData(44 + s.length * 2);
        void str(int o, String t) {
          for (var i = 0; i < t.length; i++) {
            b.setUint8(o + i, t.codeUnitAt(i));
          }
        }

        str(0, 'RIFF');
        b.setUint32(4, 36 + s.length * 2, Endian.little);
        str(8, 'WAVEfmt ');
        b.setUint32(16, 16, Endian.little);
        b.setUint16(20, 1, Endian.little);
        b.setUint16(22, 1, Endian.little);
        b.setUint32(24, sr, Endian.little);
        b.setUint32(28, sr * 2, Endian.little);
        b.setUint16(32, 2, Endian.little);
        b.setUint16(34, 16, Endian.little);
        str(36, 'data');
        b.setUint32(40, s.length * 2, Endian.little);
        for (var i = 0; i < s.length; i++) {
          b.setInt16(44 + i * 2, (s[i] * 32767).round(), Endian.little);
        }
        return b.buffer.asUint8List();
      });

  static Future<void> play(String name) async {
    if (!enabled || !all.containsKey(name)) return;
    try {
      final p = AudioPlayer();
      p.onPlayerComplete.first.then((_) => p.dispose());
      await p.play(BytesSource(wav(name), mimeType: 'audio/wav'));
    } catch (_) {
      // нет звука на устройстве — экран работает и без него
    }
  }
}

/// Карточка «Звуки»: список с кнопкой «послушать».
class SoundList extends StatefulWidget {
  const SoundList({super.key});
  @override
  State<SoundList> createState() => _SoundListState();
}

class _SoundListState extends State<SoundList> {
  String? on;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final ks = SSound.all.keys.toList();
    return Container(
      constraints: const BoxConstraints(maxWidth: 340),
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(Radii.card), border: Border.all(color: p.line)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < ks.length; i++) ...[
          if (i > 0) Divider(height: 1, thickness: 1, color: p.line),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(children: [
              Tooltip(
                message: 'Послушать',
                child: GestureDetector(
                  onTap: () {
                    final k = ks[i];
                    SSound.play(k);
                    setState(() => on = k);
                    Future.delayed(Duration(milliseconds: k == 'tick' ? 300 : 1400), () {
                      if (mounted && on == k) setState(() => on = null);
                    });
                  },
                  child: AnimatedContainer(
                    duration: Motion.fast,
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: on == ks[i] ? p.brandSoft : p.card, border: Border.all(color: on == ks[i] ? p.brand : p.line)),
                    child: SIcon(SIcons.play, size: 18, color: p.ink),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(SSound.all[ks[i]]!.name, style: TextStyle(color: p.ink, fontSize: 15, fontWeight: FontWeight.w700, height: 1.3)),
                  Text(SSound.all[ks[i]]!.when, style: TextStyle(color: p.mut, fontSize: 13, height: 1.35)),
                ]),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(6)),
                child: Text(ks[i], style: TextStyle(color: p.mut, fontSize: 12, fontFamily: 'monospace')),
              ),
            ]),
          ),
        ],
      ]),
    );
  }
}
