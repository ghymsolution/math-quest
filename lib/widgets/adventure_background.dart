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
    
    // سماء زرقاء فاتحة نقية
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFD6F0FA),
    );

    // سحب ناعمة في الخلفية
    final cloudPaint = Paint()..color = Colors.white.withOpacity(0.6);
    canvas.drawCircle(Offset(w * 0.25, h * 0.12), w * 0.08, cloudPaint);
    canvas.drawCircle(Offset(w * 0.32, h * 0.10), w * 0.09, cloudPaint);
    canvas.drawCircle(Offset(w * 0.78, h * 0.22), w * 0.07, cloudPaint);

    // عناصر هندسية وأيقونات رياضيات خفيفة (تتم رسمها باللوحة أو يمكن الاكتفاء بالخلفية النظيفة مع تدرجات لطيفة)
  }

  @override
  bool shouldRepaint(_ScenePainter old) => false;
}
