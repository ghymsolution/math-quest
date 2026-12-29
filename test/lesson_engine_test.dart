import 'package:flutter_test/flutter_test.dart';
import 'package:math_quest/data/islands.dart';
import 'package:math_quest/models/lesson.dart';
import 'package:math_quest/services/lesson_engine.dart';

void main() {
  final lessons = [for (final i in islands) ...i.lessons];

  test('المحتوى سليم', () {
    final ids = <String>{};
    for (final q in lessons.expand((l) => l.questions)) {
      expect(ids.add(q.id), isTrue);
      expect(LessonSession.isCorrect(q, q.answer), isTrue, reason: q.id);
      if (q.type == QType.choice) expect(q.options, contains(q.answer));
      if (q.type == QType.order) {
        expect(q.answer.split(' ; ').toSet(), q.options.toSet());
      }
    }
  });

  test('التلميح يسبق احتساب الخطأ', () {
    final s = LessonSession(lessons.first);
    expect(s.submit('1'), Outcome.hint);
    expect(s.submit(s.current.answer), Outcome.correct);
    expect(s.points, 1);
    expect(s.missed, contains('a1'));
  });

  test('ثلاث نجوم عند إجابة كاملة', () {
    final s = LessonSession(lessons.first);
    while (!s.finished) {
      s.submit(s.current.answer);
      s.next();
    }
    expect(s.stars, 3);
  });
}
