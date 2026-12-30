import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_quest/models/lesson.dart';
import 'package:math_quest/screens/lesson_screen.dart';
import 'package:math_quest/services/progress_manager.dart';

Future<void> _open(WidgetTester tester, Question question) =>
    tester.pumpWidget(
      ProgressScope(
        manager: ProgressManager(),
        child: MaterialApp(
          home: LessonScreen(
            island: 'numbers',
            lesson: Lesson('test', 'test', [question]),
          ),
        ),
      ),
    );

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
}

void main() {
  testWidgets('سؤال عدد: يمكن التحقّق من الإجابة', (tester) async {
    await _open(
      tester,
      const Question('n', QType.number, '3 + 4', '7', hint: 'h', steps: ['s']),
    );
    await _tap(tester, find.widgetWithText(FilledButton, '7'));
    await _tap(tester, find.text('تحقّق'));
    expect(find.text('أحسنت! إجابة صحيحة.'), findsOneWidget);
  });

  testWidgets('سؤال ترتيب: الأزرار تظهر والإجابة تُقبل', (tester) async {
    await _open(
      tester,
      const Question('o', QType.order, 'رتّب', '1 ; 2',
          hint: 'h', steps: ['s'], options: ['2', '1']),
    );
    await _tap(tester, find.widgetWithText(FilledButton, '1'));
    await _tap(tester, find.widgetWithText(FilledButton, '2'));
    await _tap(tester, find.text('تحقّق'));
    expect(find.text('أحسنت! إجابة صحيحة.'), findsOneWidget);
  });
}