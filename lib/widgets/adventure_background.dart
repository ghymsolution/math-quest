import 'package:flutter/material.dart';

import '../core/theme.dart';

/// سماء وبحر وجزر عائمة خلف محتوى الشاشات.
class AdventureBackground extends StatelessWidget {
  const AdventureBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ScenePainter(),
      child: SizedBox.expand(child: child),
    );
  }
}

class _ScenePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.lagoon, AppColors.sand],
        ).createShader(Offset.zero & size),
    );
    _island(canvas, Offset(w * .12, h * .12), w * .14);
    _island(canvas, Offset(w * .9, h * .24), w * .1);

    final sea = Path()
      ..moveTo(0, h * .9)
      ..quadraticBezierTo(w * .25, h * .86, w * .5, h * .9)
      ..quadraticBezierTo(w * .75, h * .94, w, h * .9)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(sea, Paint()..color = AppColors.sea);
  }

  void _island(Canvas canvas, Offset c, double r) {
    final rock = Path()
      ..moveTo(c.dx - r, c.dy)
      ..lineTo(c.dx, c.dy + r)
      ..lineTo(c.dx + r, c.dy)
      ..close();
    canvas.drawPath(rock, Paint()..color = const Color(0xFF9C6B43));
    canvas.drawOval(
      Rect.fromCenter(center: c, width: r * 2, height: r * .6),
      Paint()..color = const Color(0xFF4C9A5B),
    );
  }

  @override
  bool shouldRepaint(_ScenePainter old) => false;
}
