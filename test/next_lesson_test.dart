import 'package:flutter_test/flutter_test.dart';
import 'package:math_quest/screens/lesson_screen.dart';
import 'package:math_quest/services/progress_manager.dart';

void main() {
  test('الدرس الموالي حسب النجوم', () {
    final p = ProgressManager().active;

    expect(LessonScreen.nextAfter('numbers', 'add-sub', 0, p), isNull);
    expect(
      LessonScreen.nextAfter('numbers', 'add-sub', 1, p)?.lesson.id,
      'mul-div',
    );

    // آخر درس: لا ننتقل للجزيرة الموالية قبل إتمام الحالية.
    expect(LessonScreen.nextAfter('numbers', 'compare', 3, p), isNull);
    for (final id in ['add-sub', 'mul-div', 'compare']) {
      p.stars[id] = 1;
    }
    final next = LessonScreen.nextAfter('numbers', 'compare', 3, p);
    expect(next?.island, 'fractions');
    expect(next?.lesson.id, 'frac-compare');

    expect(LessonScreen.nextAfter('problems', 'proportion', 3, p), isNull);
  });
}