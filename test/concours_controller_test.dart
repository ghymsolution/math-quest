import 'package:flutter_test/flutter_test.dart';
import 'package:math_quest/data/quiz_questions.dart';
import 'package:math_quest/features/concours/concours_controller.dart';

void main() {
  test('العدّاد ينقص حتى الصفر ثم ينتهي الوقت', () {
    final controller =
        ConcoursController(sampleQuiz, const Duration(seconds: 3));
    expect(controller.remainingSeconds, 0);
    expect(controller.isTimeUp, isFalse);

    controller.start();
    expect(controller.remainingSeconds, 3);
    expect(controller.isTimeUp, isFalse);

    controller.tick();
    expect(controller.remainingSeconds, 2);
    controller.tick();
    expect(controller.remainingSeconds, 1);
    expect(controller.isTimeUp, isFalse);
    controller.tick();
    expect(controller.remainingSeconds, 0);
    expect(controller.isTimeUp, isTrue);
    controller.tick();
    expect(controller.remainingSeconds, 0);
  });

  test('التسليم يحسب النتيجة والتقرير لكل سؤال', () {
    final controller =
        ConcoursController(sampleQuiz, const Duration(minutes: 2));
    controller.start();
    controller.select(sampleQuiz[0].correctIndex);
    controller.next();
    final wrong =
        (sampleQuiz[1].correctIndex + 1) % sampleQuiz[1].options.length;
    controller.select(wrong);
    // السؤال الثالث يُترك بلا إجابة.

    expect(controller.score, 1);
    final finalScore = controller.submit();
    expect(finalScore, 1);
    expect(controller.score, 1);
    expect(controller.breakdown, [isTrue, isFalse, isFalse]);
    expect(controller.answeredCount, 2);
    expect(controller.stars, 0);

    // لا تُقبل إجابات بعد التسليم.
    controller.select(sampleQuiz[2].correctIndex);
    expect(controller.submit(), 1);
  });

  test('التنقل بين الأسئلة قبل التسليم', () {
    final controller =
        ConcoursController(sampleQuiz, const Duration(minutes: 1));
    controller.start();
    expect(controller.currentIndex, 0);
    expect(controller.hasPrevious, isFalse);
    controller.next();
    expect(controller.currentIndex, 1);
    controller.next();
    expect(controller.hasNext, isFalse);
    controller.previous();
    expect(controller.currentIndex, 1);
    controller.goTo(2);
    expect(controller.currentIndex, 2);

    for (var i = 0; i < 60; i++) {
      controller.tick();
    }
    expect(controller.isTimeUp, isTrue);
    controller.goTo(0);
    expect(controller.currentIndex, 2);
  });
}
