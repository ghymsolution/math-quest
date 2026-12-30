import 'package:flutter_test/flutter_test.dart';
import 'package:math_quest/data/island_map.dart';
import 'package:math_quest/data/islands.dart';
import 'package:math_quest/data/quiz_questions.dart';
import 'package:math_quest/models/lesson.dart';
import 'package:math_quest/services/progress_manager.dart';

void main() {
  test('كل الجزر تُفتح بالتدرّج', () {
    final p = ProgressManager().active;
    for (var i = 0; i < islands.length; i++) {
      expect(isIslandOpen(i, p), isTrue, reason: islands[i].id);
      for (final l in islands[i].lessons) {
        p.stars[l.id] = 1;
      }
    }
  });

  test('معرّفات الأسئلة فريدة والأجوبة ضمن الخيارات', () {
    final all = [
      for (final i in islands)
        for (final l in i.lessons) ...l.questions,
    ];
    expect({for (final q in all) q.id}.length, all.length);
    for (final q in all) {
      if (q.type == QType.choice) expect(q.options, contains(q.answer));
    }
    for (final q in quizBank) {
      expect(q.correctIndex, inInclusiveRange(0, q.options.length - 1));
    }
  });
}
