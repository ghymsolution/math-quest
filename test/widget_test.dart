import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_quest/app/app.dart';

void main() {
  testWidgets('التنقل ودعم RTL', (tester) async {
    await tester.pumpWidget(const MathQuestApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));

    expect(
      Directionality.of(tester.element(find.text('ابدأ'))),
      TextDirection.rtl,
    );

    await tester.ensureVisible(find.text('ابدأ'));
    await tester.pump();
    await tester.tap(find.text('ابدأ'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('السنة السادسة من التعليم الأساسي'), findsOneWidget);
  });
}
