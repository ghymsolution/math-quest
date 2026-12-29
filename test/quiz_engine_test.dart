import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_quest/data/quiz_questions.dart';
import 'package:math_quest/features/quiz/quiz_engine.dart';
import 'package:math_quest/features/quiz/quiz_screen.dart';
import 'package:math_quest/services/progress_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('الإجابة الصحيحة تزيد النقطة', () {
    final engine = QuizEngine(sampleQuiz);
    expect(engine.score, 0);
    expect(engine.answer(sampleQuiz[0].correctIndex), isTrue);
    expect(engine.score, 1);
    expect(engine.selectedAnswer, sampleQuiz[0].correctIndex);
  });

  test('الإجابة الخاطئة لا تزيد النقطة', () {
    final engine = QuizEngine(sampleQuiz);
    final wrong = (sampleQuiz[0].correctIndex + 1) %
        sampleQuiz[0].options.length;
    expect(engine.answer(wrong), isFalse);
    expect(engine.score, 0);
  });

  test('لا يمكن الإجابة مرتين على السؤال نفسه', () {
    final engine = QuizEngine(sampleQuiz);
    final wrong = (sampleQuiz[0].correctIndex + 1) %
        sampleQuiz[0].options.length;
    expect(engine.answer(wrong), isFalse);
    expect(engine.answer(sampleQuiz[0].correctIndex), isFalse);
    expect(engine.score, 0);
    expect(engine.answers, {0: wrong});

    // لا يمكن تخطّي سؤال لم يُجب عنه.
    engine.next();
    expect(engine.currentIndex, 0);
  });

  test('ينتهي الاختبار بعد آخر سؤال', () {
    final engine = QuizEngine(sampleQuiz);
    for (final q in sampleQuiz) {
      expect(engine.isFinished, isFalse);
      expect(engine.answer(q.correctIndex), isTrue);
      engine.next();
    }
    expect(engine.isFinished, isTrue);
    expect(engine.currentIndex, sampleQuiz.length);
    expect(engine.score, sampleQuiz.length);
    expect(engine.answer(0), isFalse);
    expect(engine.stars, 3);
  });

  testWidgets('sampleQuiz يعمل من البداية للنهاية ويحفظ النتيجة بلا إنترنت',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final manager = ProgressManager(prefs);

    await tester.pumpWidget(
      ProgressScope(
        manager: manager,
        child: const MaterialApp(home: QuizScreen(questions: sampleQuiz)),
      ),
    );

    for (final q in sampleQuiz) {
      final option = find.text(q.options[q.correctIndex]);
      await tester.ensureVisible(option);
      await tester.pump();
      await tester.tap(option);
      await tester.pump();
      final nextLabel =
          q.id == sampleQuiz.last.id ? 'عرض النتيجة' : 'التالي';
      final next = find.text(nextLabel);
      await tester.ensureVisible(next);
      await tester.pump();
      await tester.tap(next);
      await tester.pump();
    }

    expect(find.textContaining('النتيجة: 3 من 3'), findsOneWidget);
    final reloaded = ProgressManager(prefs);
    expect(reloaded.active.bestScore['quiz'], 3);
    expect(reloaded.active.stars['quiz'], 3);
  });
}
