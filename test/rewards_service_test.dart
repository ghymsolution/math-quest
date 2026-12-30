import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_quest/data/shop_items.dart';
import 'package:math_quest/features/parent/parent_corner_screen.dart';
import 'package:math_quest/features/shop/shop_screen.dart';
import 'package:math_quest/services/progress_manager.dart';
import 'package:math_quest/services/rewards_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('إضافة النقاط وفتح صنف يخصم الثمن ويُحفظ محلياً', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final service = RewardsService(ProgressManager(prefs));

    service.addPoints(50);
    expect(service.points, 50);
    expect(service.isUnlocked('hat'), isFalse);
    expect(service.unlockItem('hat'), isTrue);
    expect(service.points, 50 - shopItems.first.cost);
    expect(service.isUnlocked('hat'), isTrue);

    final reloaded = RewardsService(ProgressManager(prefs));
    expect(reloaded.points, 20);
    expect(reloaded.isUnlocked('hat'), isTrue);
  });

  test('لا يمكن فتح صنف دون نقاط كافية أو مرتين', () {
    final service = RewardsService();
    expect(service.unlockItem('hat'), isFalse);
    expect(service.isUnlocked('hat'), isFalse);
    service.addPoints(30);
    expect(service.unlockItem('hat'), isTrue);
    expect(service.unlockItem('hat'), isFalse);
    expect(service.unlockItem('unknown'), isFalse);
    expect(service.points, 0);
  });

  testWidgets('المتجر يفتح الصنف عند توفر النقاط', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final manager = ProgressManager(prefs);
    manager.active.coins = 30;

    await tester.pumpWidget(
      ProgressScope(
        manager: manager,
        child: const MaterialApp(home: ShopScreen()),
      ),
    );

    await tester.tap(find.widgetWithText(FilledButton, 'فتح').first);
    await tester.pump();
    expect(find.text('مفتوح ✓'), findsOneWidget);
    expect(ProgressManager(prefs).active.coins, 0);
  });

  testWidgets('بوابة الرمز السري وتقرير الولي', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final manager = ProgressManager();
    manager.active.bestScore['quiz'] = 3;

    await tester.pumpWidget(
      ProgressScope(
        manager: manager,
        child: const MaterialApp(home: ParentCornerScreen()),
      ),
    );

    expect(find.textContaining('تقرير تقدّم'), findsNothing);
    await tester.enterText(find.byType(TextField), '0000');
    await tester.tap(find.text('دخول'));
    await tester.pump();
    expect(find.text('الرمز غير صحيح، حاول مجدداً'), findsOneWidget);
    expect(find.textContaining('تقرير تقدّم'), findsNothing);

    await tester.enterText(
      find.byType(TextField),
      ParentCornerScreen.defaultPin,
    );
    await tester.tap(find.text('دخول'));
    await tester.pump();
    expect(find.textContaining('تقرير متابعة التلميذ'), findsOneWidget);
    expect(find.text('سلسلة أيام المتابعة'), findsOneWidget);
    expect(find.text('الاختبار السريع'), findsOneWidget);
  });
}
