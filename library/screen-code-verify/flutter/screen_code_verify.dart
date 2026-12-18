// Окно «Код подтверждения»: клетки кода (клавиатура по нажатию), «Создать код заново», «Продолжить» при 6 цифрах → «Готово».
// Нужны tokens.dart, icons.dart, sounds.dart. Логотип приложения заменён цветным значком Студии.
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'tokens.dart';
import 'icons.dart';
import 'sounds.dart';

class CodeVerifyScreen extends StatefulWidget {
  const CodeVerifyScreen({super.key, this.email = 'xchylerdrenth@gmail.com'});
  final String email;
  @override
  State<CodeVerifyScreen> createState() => _CodeVerifyScreenState();
}

class _CodeVerifyScreenState extends State<CodeVerifyScreen> with TickerProviderStateMixin {
  String d = '10348';
  bool busy = false, ok = false, open = true;
  double spin = 0;
  Timer? t;
  final ctrl = TextEditingController(text: '10348');
  final focus = FocusNode();
  late final AnimationController enter = AnimationController(vsync: this, duration: const Duration(milliseconds: 400))..forward();
  late final AnimationController blink = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat();

  @override
  void dispose() {
    t?.cancel();
    ctrl.dispose();
    focus.dispose();
    enter.dispose();
    blink.dispose();
    super.dispose();
  }

  void _msg(String s) => ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(s), duration: const Duration(milliseconds: 1500)));

  void _changed(String v) {
    final n = v.replaceAll(RegExp(r'\D'), '');
    setState(() {
      d = n.length > 6 ? n.substring(0, 6) : n;
      ok = false;
    });
    if (d.isNotEmpty) SSound.play('tick');
  }

  void _regen() {
    SSound.play('tick');
    setState(() => spin += 1);
    t = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      ctrl.text = '';
      setState(() {
        d = '';
        ok = false;
      });
    });
  }

  void _go() {
    if (d.length < 6 || busy) return;
    SSound.play('tick');
    setState(() => busy = true);
    t = Timer(const Duration(milliseconds: 1100), () {
      if (!mounted) return;
      setState(() {
        busy = false;
        ok = true;
      });
    });
  }

  Widget _circ(Pal p, String icon, String tip, VoidCallback f) => Tooltip(
        message: tip,
        child: GestureDetector(
          onTap: f,
          child: Container(width: 30, height: 30, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: p.codeBox), child: SIcon(icon, size: 16, color: p.codeLink)),
        ),
      );

  Widget _box(Pal p, int i) {
    final has = i < d.length, cur = i == d.length;
    return Container(
      width: 39,
      height: 47,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: cur ? p.card : p.codeBox, borderRadius: BorderRadius.circular(12), border: cur ? Border.all(color: p.codeBlue, width: 2) : null),
      child: has
          ? Text(d[i], style: TextStyle(color: p.ink, fontSize: 22, fontWeight: FontWeight.w500, fontFeatures: const [FontFeature.tabularFigures()]))
          : cur && !busy
              ? AnimatedBuilder(animation: blink, builder: (c, w) => Opacity(opacity: blink.value < .5 ? 1 : 0, child: Container(width: 2, height: 24, color: p.ink)))
              : null,
    );
  }

  Widget _modal(Pal p) {
    final full = d.length == 6;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(32)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          _circ(p, SIcons.help, 'Справка', () {
            SSound.play('tick');
            _msg('Код действует 30 секунд');
          }),
          Expanded(child: Text('Код подтверждения', textAlign: TextAlign.center, style: TextStyle(color: p.ink, fontSize: 17, fontWeight: FontWeight.w700))),
          _circ(p, SIcons.close, 'Закрыть', () {
            SSound.play('tick');
            enter.reverse().then((_) {
              if (mounted) setState(() => open = false);
            });
          }),
        ]),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text.rich(
            TextSpan(text: 'Мы создали код для вашего приложения-аутентификатора с почтой: ', children: [TextSpan(text: widget.email, style: TextStyle(color: p.ink, fontWeight: FontWeight.w500))]),
            textAlign: TextAlign.center,
            style: TextStyle(color: p.codeSub, fontSize: 12.5, height: 1.35),
          ),
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () {
            SSound.play('tick');
            _msg('Открываем приложение…');
          },
          child: Container(
            height: 28,
            padding: const EdgeInsets.fromLTRB(5, 0, 10, 0),
            decoration: BoxDecoration(color: p.codeBox, borderRadius: BorderRadius.circular(Radii.pill)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              SIcon(SIconsColor.key, size: 18),
              const SizedBox(width: 10),
              Text('Открыть приложение', style: TextStyle(color: p.codeLink, fontSize: 13.5, fontWeight: FontWeight.w500)),
              const SizedBox(width: 6),
              SIcon(SIcons.external, size: 14, color: p.codeLink),
            ]),
          ),
        ),
        const SizedBox(height: 34),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            ctrl.value = TextEditingValue(text: d, selection: TextSelection.collapsed(offset: d.length));
            focus.requestFocus();
          },
          child: Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < 6; i++) Padding(padding: EdgeInsets.only(left: i == 0 ? 0 : 5), child: _box(p, i))]),
        ),
        SizedBox(
          width: 1,
          height: 1,
          child: Opacity(
            opacity: 0,
            child: TextField(controller: ctrl, focusNode: focus, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)], onChanged: _changed),
          ),
        ),
        const SizedBox(height: 19),
        GestureDetector(
          onTap: _regen,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            AnimatedRotation(turns: spin, duration: const Duration(milliseconds: 350), child: SIcon(SIcons.refresh, size: 14, color: p.codeBlue)),
            const SizedBox(width: 6),
            Text('Создать код заново', style: TextStyle(color: p.codeLink, fontSize: 14, fontWeight: FontWeight.w500)),
          ]),
        ),
        const SizedBox(height: 44),
        GestureDetector(
          onTap: full && !busy ? _go : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: 50,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: ok ? p.ok : full ? p.codeBlue : p.codeSoft, borderRadius: BorderRadius.circular(Radii.pill)),
            child: busy
                ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: p.card))
                : ok
                    ? Row(mainAxisSize: MainAxisSize.min, children: [SIcon(SIcons.check, size: 20, color: p.card), const SizedBox(width: 8), Text('Готово', style: TextStyle(color: p.card, fontSize: 18, fontWeight: FontWeight.w500))])
                    : Text('Продолжить', style: TextStyle(color: full ? p.card : p.codeBlue, fontSize: 18, fontWeight: FontWeight.w500)),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(
      backgroundColor: p.codePage,
      resizeToAvoidBottomInset: true,
      body: Stack(children: [
        if (open)
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: AnimatedBuilder(
                  animation: enter,
                  builder: (c, w) {
                    final v = Curves.easeOutCubic.transform(enter.value);
                    return Opacity(opacity: v.clamp(0.0, 1.0), child: Transform.translate(offset: Offset(0, (1 - v) * 420), child: w));
                  },
                  child: _modal(p),
                ),
              ),
            ),
          )
        else
          Align(
            alignment: const Alignment(0, -.1),
            child: GestureDetector(
              onTap: () {
                SSound.play('tick');
                ctrl.text = '10348';
                setState(() {
                  open = true;
                  d = '10348';
                  ok = false;
                });
                enter.forward(from: 0);
              },
              child: Container(height: 44, padding: const EdgeInsets.symmetric(horizontal: 22), alignment: Alignment.center, decoration: BoxDecoration(color: p.codeSoft, borderRadius: BorderRadius.circular(Radii.pill)), child: Text('Показать окно', style: TextStyle(color: p.codeBlue, fontSize: 16, fontWeight: FontWeight.w500))),
            ),
          ),
      ]),
    );
  }
}
