import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';

enum Mood { happy, cheer, think }

/// المرافق «فانوس»: شخصية أصلية مرسومة بالكود، تطفو وتغيّر تعابيرها.
class Companion extends StatefulWidget {
  const Companion({super.key, this.mood = Mood.happy, this.size = 120});

  final Mood mood;
  final double size;

  @override
  State<Companion> createState() => _CompanionState();
}

class _CompanionState extends State<Companion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // احترام خيار تقليل الحركة في الهاتف.
    if (MediaQuery.disableAnimationsOf(context)) {
      _float.stop();
    } else if (!_float.isAnimating) {
      _float.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _float,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, -8 * _float.value),
        child: child,
      ),
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _FanousPainter(widget.mood),
      ),
    );
  }
}

class _FanousPainter extends CustomPainter {
  _FanousPainter(this.mood);

  final Mood mood;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    final fill = Paint()..color = AppColors.treasure;
    final dark = Paint()..color = AppColors.ink;
    final line = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    // الحلقة، الغطاء، الجسم، القاعدة.
    canvas.drawCircle(const Offset(50, 11), 8, line);
    canvas.drawRRect(RRect.fromLTRBR(30, 17, 70, 28, const Radius.circular(5)), dark);
    canvas.drawRRect(RRect.fromLTRBR(20, 26, 80, 86, const Radius.circular(28)), fill);
    canvas.drawRRect(RRect.fromLTRBR(32, 84, 68, 94, const Radius.circular(5)), dark);

    // العينان.
    final lookUp = mood == Mood.think ? -4.0 : 0.0;
    for (final x in [38.0, 62.0]) {
      canvas.drawCircle(Offset(x, 49), 8, Paint()..color = Colors.white);
      canvas.drawCircle(Offset(x, 50 + lookUp), 4, dark);
    }

    // الفم.
    if (mood == Mood.cheer) {
      canvas.drawArc(const Rect.fromLTRB(38, 56, 62, 78), 0, math.pi, true, dark);
    } else if (mood == Mood.happy) {
      canvas.drawArc(const Rect.fromLTRB(39, 56, 61, 72), 0.3, math.pi - 0.6, false, line);
    } else {
      canvas.drawLine(const Offset(43, 69), const Offset(57, 66), line);
    }
  }

  @override
  bool shouldRepaint(_FanousPainter old) => old.mood != mood;
}
