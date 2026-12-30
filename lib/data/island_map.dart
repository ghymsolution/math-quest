import '../models/island.dart';
import '../models/student_profile.dart';
import 'islands.dart' as world;

/// يحوّل جزر Phase 2 إلى جزر الخريطة مع حساب حالة الفتح من تقدّم التلميذ.
/// القواعد مطابقة لقواعد خريطة العالم: لا تُفتح جزيرة بلا دروس،
/// والجزيرة التجريبية تُفتح مبكراً، وما بعدها يُفتح بإتمام الجزيرة السابقة.
/// الجزيرة تُفتح بإتمام آخر جزيرة قبلها فيها دروس (تُتجاوز الفارغة).
bool isIslandOpen(int i, StudentProfile profile) {
  final island = world.islands[i];
  if (island.lessons.isEmpty) return false;
  final before = world.islands.take(i).where((x) => x.lessons.isNotEmpty);
  return island.preview ||
      before.isEmpty ||
      before.last.lessons.every((l) => (profile.stars[l.id] ?? 0) > 0);
}

List<Island> islandsFor(StudentProfile profile) {
  final source = world.islands;
  return [
    for (var i = 0; i < source.length; i++)
      Island(
        id: source[i].id,
        title: source[i].title,
        level: i + 1,
        unlocked: isIslandOpen(i, profile),
      ),
  ];
}
