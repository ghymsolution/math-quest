import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_quest/app/app.dart';

void main() {
  testWidgets('التنقل ودعم RTL', (tester) async {
    await tester.pumpWidget(const MathQuestApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(
      Directionality.of(tester.element(find.text('ابدأ'))),
      TextDirection.rtl,
    );

    await tester.tap(find.text('ابدأ'));
    await tester.pumpAndSettle();
    expect(find.text('السنة السادسة من التعليم الأساسي'), findsOneWidget);
  });
}
