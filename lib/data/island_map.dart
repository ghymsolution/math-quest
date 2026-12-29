import '../models/island.dart';
import '../models/student_profile.dart';
import 'islands.dart' as world;

/// يحوّل جزر Phase 2 إلى جزر الخريطة مع حساب حالة الفتح من تقدّم التلميذ.
/// القواعد مطابقة لقواعد خريطة العالم: لا تُفتح جزيرة بلا دروس،
/// والجزيرة التجريبية تُفتح مبكراً، وما بعدها يُفتح بإتمام الجزيرة السابقة.
List<Island> islandsFor(StudentProfile profile) {
  final source = world.islands;
  return [
    for (var i = 0; i < source.length; i++)
      Island(
        id: source[i].id,
        title: source[i].title,
        level: i + 1,
        unlocked: source[i].lessons.isNotEmpty &&
            Island.isUnlocked(
              isFirst: i == 0,
              preview: source[i].preview,
              previousComplete: i == 0
                  ? false
                  : source[i - 1].lessons.isNotEmpty &&
                      source[i - 1].lessons
                          .every((l) => (profile.stars[l.id] ?? 0) > 0),
            ),
      ),
  ];
}
