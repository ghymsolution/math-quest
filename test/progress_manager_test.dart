import 'package:flutter_test/flutter_test.dart';
import 'package:math_quest/services/progress_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('قراءة ملف قديم أو ناقص لا تجعل التطبيق ينهار', () async {
    SharedPreferences.setMockInitialValues({
      'math_quest_progress':
          '{"active":"1","profiles":[{"id":"1","name":"سلمى"}]}',
    });
    final prefs = await SharedPreferences.getInstance();

    final manager = ProgressManager(prefs);

    expect(manager.active.name, 'سلمى');
    expect(manager.active.avatar, '🦊');
    expect(manager.active.coins, 0);
    expect(manager.active.fontScale, 1);
  });

  test('يحفظ الملفات والتقدم والسلسلة', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final manager = ProgressManager(prefs);
    Future<void> play(int day, int stars) => manager.recordLesson(
          island: 'i1',
          lesson: 'l1',
          score: stars,
          stars: stars,
          now: DateTime(2027, 1, day),
        );

    await manager.addProfile('سلمى', '🐱');
    await play(1, 2);
    await play(2, 3);
    await play(2, 1);

    final p = ProgressManager(prefs).active;
    expect(p.name, 'سلمى');
    expect(p.streak, 2);
    expect(p.totalStars, 3);
    expect(p.xp, 30);

    await play(5, 1);
    expect(manager.active.streak, 1);
    await manager.switchTo('1');
    expect(manager.active.totalStars, 0);
  });
}
