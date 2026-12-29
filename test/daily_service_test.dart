import 'package:flutter_test/flutter_test.dart';
import 'package:math_quest/data/quiz_questions.dart';
import 'package:math_quest/services/daily_service.dart';
import 'package:math_quest/services/progress_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('نفس التاريخ يعطي نفس السؤال حتماً', () {
    final service = DailyService();
    final a = DateTime(2026, 3, 14, 8);
    final b = DateTime(2026, 3, 14, 21);
    expect(service.getTodayChallenge(a).id,
        service.getTodayChallenge(b).id);
    expect(
      service.getTodayChallenge(a).id,
      quizBank[DailyService.dayOfYear(a) % quizBank.length].id,
    );
  });

  test('علامة الإكمال تُحفظ وتُصفَّر في يوم جديد', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final manager = ProgressManager(prefs);
    final service = DailyService(progress: manager);
    final day1 = DateTime(2026, 5, 1, 10);
    final day2 = DateTime(2026, 5, 2, 10);

    expect(service.isCompletedToday(day1), isFalse);
    service.markCompleted(day1);
    expect(service.isCompletedToday(day1), isTrue);
    expect(service.isCompletedToday(day2), isFalse);

    // خدمة جديدة تقرأ من التخزين نفسه ترى الإكمال.
    final reloaded = DailyService(progress: ProgressManager(prefs));
    expect(reloaded.isCompletedToday(day1), isTrue);
    expect(reloaded.isCompletedToday(day2), isFalse);

    reloaded.markCompleted(day2);
    expect(reloaded.isCompletedToday(day1), isTrue);
    expect(reloaded.isCompletedToday(day2), isTrue);
  });

  test('مفتاح اليوم والعدّاد حتى نهاية اليوم', () {
    expect(DailyService.dateKey(DateTime(2026, 1, 5)), '2026-01-05');
    expect(
      DailyService.timeUntilNextDay(DateTime(2026, 1, 5, 23, 0, 0)),
      const Duration(hours: 1),
    );
  });
}
