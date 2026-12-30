import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_quest/data/island_map.dart';
import 'package:math_quest/features/map/island_map_screen.dart';
import 'package:math_quest/models/island.dart';
import 'package:math_quest/screens/lesson_screen.dart';
import 'package:math_quest/screens/world_map_screen.dart';
import 'package:math_quest/services/progress_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('منطق فتح الجزر', () {
    expect(
      Island.isUnlocked(
        isFirst: true,
        preview: false,
        previousComplete: false,
      ),
      isTrue,
    );
    expect(
      Island.isUnlocked(
        isFirst: false,
        preview: true,
        previousComplete: false,
      ),
      isTrue,
    );
    expect(
      Island.isUnlocked(
        isFirst: false,
        preview: false,
        previousComplete: true,
      ),
      isTrue,
    );
    expect(
      Island.isUnlocked(
        isFirst: false,
        preview: false,
        previousComplete: false,
      ),
      isFalse,
    );

    SharedPreferences.setMockInitialValues({});
    final profile = ProgressManager().active;
    final map = islandsFor(profile);
    expect(map.first.id, 'numbers');
    expect(map.first.level, 1);
    expect(map.first.unlocked, isTrue);
    expect(map.firstWhere((i) => i.id == 'fractions').unlocked, isFalse);
    expect(map.firstWhere((i) => i.id == 'measures').unlocked, isFalse);
    expect(map.firstWhere((i) => i.id == 'geometry').unlocked, isFalse);
    expect(
      map.first.copyWith(unlocked: false).unlocked,
      isFalse,
    );
  });

  test('هدف التنقل عند فتح جزيرة هو أول درس غير منجز', () {
    final profile = ProgressManager().active;
    expect(
      IslandMapScreen.lessonToOpen('numbers', profile)?.id,
      'add-sub',
    );
    profile.stars['add-sub'] = 3;
    expect(
      IslandMapScreen.lessonToOpen('numbers', profile)?.id,
      'mul-div',
    );
    expect(
      IslandMapScreen.lessonToOpen('fractions', profile)?.id,
      'frac-compare',
    );
  });

  testWidgets('الجزيرة المقفلة لا تُفتح والمفتوحة تفتح درساً', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final manager = ProgressManager();
    await tester.pumpWidget(
      ProgressScope(
        manager: manager,
        child: const MaterialApp(home: IslandMapScreen()),
      ),
    );

    final locked = find.text('الكسور والنسب المئوية');
    await tester.ensureVisible(locked);
    await tester.pump();
    await tester.tap(locked);
    await tester.pump();
    expect(find.byType(LessonScreen), findsNothing);

    final open = find.text('الأعداد الطبيعية والعشرية');
    await tester.ensureVisible(open);
    await tester.pump();
    await tester.tap(open);
    await tester.pump();
    await tester.pump();
    expect(find.byType(LessonScreen), findsOneWidget);
    expect(find.text('الجمع والطرح'), findsWidgets);
  });

  testWidgets('خريطة العالم → خريطة الجزر → الدرس', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final manager = ProgressManager();
    await tester.pumpWidget(
      ProgressScope(
        manager: manager,
        child: const MaterialApp(home: WorldMapScreen()),
      ),
    );

    await tester.tap(find.text('الأعداد الطبيعية والعشرية'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(IslandMapScreen), findsOneWidget);

    await tester.tap(find.text('الأعداد الطبيعية والعشرية').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(LessonScreen), findsOneWidget);
  });
}
