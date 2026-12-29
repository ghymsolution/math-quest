import 'package:flutter/material.dart';

enum Mood { happy, cheer, think }

/// المرافق «فانوس»: شخصية أصلية تطفو في الهواء.
class Companion extends StatefulWidget {
  const Companion({super.key, this.mood = Mood.happy, this.size = 120});

  final Mood mood;
  final double size;

  static String assetFor(Mood mood) => switch (mood) {
        Mood.happy => 'assets/images/fanous.png',
        Mood.think => 'assets/images/fanous_think.png',
        Mood.cheer => 'assets/images/fanous_cheer.png',
      };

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
      // تقفز الصورة قليلاً عند الفرح.
      child: AnimatedScale(
        scale: widget.mood == Mood.cheer ? 1.08 : 1,
        duration: const Duration(milliseconds: 250),
        child: AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 250),
          child: Image.asset(
            Companion.assetFor(widget.mood),
            key: ValueKey(widget.mood),
            gaplessPlayback: true,
            height: widget.size * 1.3,
            semanticLabel: 'فانوس',
          ),
        ),
      ),
    );
  }
}
