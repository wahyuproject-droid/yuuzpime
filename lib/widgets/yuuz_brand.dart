import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class YuuzMark extends StatelessWidget {
  const YuuzMark({super.key, this.size = 40, this.tile = true});
  final double size;
  final bool tile;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: tile ? const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Colors.white, Color(0xFFD9D9D9)]) : null,
        borderRadius: BorderRadius.circular(size * .25),
        border: tile ? Border.all(color: Colors.white) : null,
      ),
      child: CustomPaint(painter: _MarkPainter(tile ? const Color(0xFF111111) : Colors.white)),
    ),
  );
}
class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    final p = Paint()..color = color..style = PaintingStyle.fill;
    canvas.drawPath(Path()..moveTo(17,23)..lineTo(35,23)..lineTo(50,45)..lineTo(65,23)..lineTo(83,23)..lineTo(58,61)..lineTo(58,77)..lineTo(42,77)..lineTo(42,61)..close(),p);
    canvas.restore();
  }
  @override
  bool shouldRepaint(_MarkPainter oldDelegate) => oldDelegate.color != color;
}
class YuuzWordmark extends StatelessWidget {
  const YuuzWordmark({super.key});
  @override
  Widget build(BuildContext context) => const Row(children: [
    YuuzMark(size: 38), SizedBox(width: 10),
    Flexible(child: Text('YuuZPime', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -1.25, color: Colors.white))),
  ]);
}
class YuuzIntro extends StatefulWidget {
  const YuuzIntro({super.key, required this.child});
  final Widget child;
  @override
  State<YuuzIntro> createState() => _YuuzIntroState();
}
class _YuuzIntroState extends State<YuuzIntro> with SingleTickerProviderStateMixin {
  late final AnimationController _motion;
  bool _visible = true;
  @override
  void initState() {
    super.initState();
    _motion = AnimationController(vsync: this, duration: const Duration(milliseconds: 1550));
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }
  Future<void> _start() async {
    var enabled = true;
    try {
      enabled = (await SharedPreferences.getInstance().timeout(const Duration(milliseconds: 400))).getBool('yuuz_intro') ?? true;
    } catch (_) {}
    if (!mounted) return;
    if (!enabled || MediaQuery.disableAnimationsOf(context)) {
      setState(() => _visible = false);
      return;
    }
    try { await _motion.forward().orCancel; } on TickerCanceled { return; }
    if (mounted) setState(() => _visible = false);
  }
  @override
  void dispose() { _motion.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return Stack(fit: StackFit.expand, children: [
      widget.child,
      if (_visible) Positioned.fill(child: AnimatedBuilder(animation: _motion, builder: (context, _) {
        final t = _motion.value;
        final entrance = Curves.easeOutCubic.transform((t / .44).clamp(0.0, 1.0).toDouble());
        final title = Curves.easeOutCubic.transform(((t - .15) / .37).clamp(0.0, 1.0).toDouble());
        final exit = 1 - Curves.easeInOut.transform(((t - .78) / .22).clamp(0.0, 1.0).toDouble());
        return Opacity(opacity: exit, child: Material(color: const Color(0xFF0B0B0B), child: Center(child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.scale(scale: .78 + .22 * entrance, child: Opacity(opacity: entrance, child: Container(
              width: 128, height: 128, alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white12), gradient: const RadialGradient(colors: [Color(0xFF303030), Color(0xFF0B0B0B)])),
              child: const YuuzMark(size: 88),
            ))),
            const SizedBox(height: 22),
            Transform.translate(offset: Offset(0, 14 * (1 - title)), child: Opacity(opacity: title, child: const Column(children: [
              Text('YuuZPime', style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: -1.8)),
              SizedBox(height: 7),
              Text('YUUZ STUDIO', style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 4)),
            ]))),
            const SizedBox(height: 28),
            SizedBox(width: 96, child: ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: t, minHeight: 2, backgroundColor: Colors.white12, color: Colors.white70))),
          ],
        ))));
      })),
    ]);
  }
}
