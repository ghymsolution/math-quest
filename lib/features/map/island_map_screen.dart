import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/island_map.dart';
import '../../data/islands.dart' as world;
import '../../models/island.dart';
import '../../models/lesson.dart' as lesson_model;
import '../../models/student_profile.dart';
import '../../screens/lesson_screen.dart';
import '../../services/progress_manager.dart';
import '../../widgets/adventure_background.dart';

/// خريطة الجزر: تعرض مستويات الجزر مع تعطيل الجزر المقفلة،
/// والضغط على جزيرة مفتوحة يفتح درسها مباشرة.
class IslandMapScreen extends StatelessWidget {
  const IslandMapScreen({super.key, this.focusIsland});

  final String? focusIsland;

  /// أول درس غير منجز في الجزيرة، أو أول درس إن كانت كلها منجزة.
  static lesson_model.Lesson? lessonToOpen(
    String islandId,
    StudentProfile profile,
  ) {
    for (final island in world.islands) {
      if (island.id != islandId || island.lessons.isEmpty) continue;
      for (final lesson in island.lessons) {
        if ((profile.stars[lesson.id] ?? 0) == 0) return lesson;
      }
      return island.lessons.first;
    }
    return null;
  }

  static void openIsland(
    BuildContext context,
    Island island,
    StudentProfile profile,
  ) {
    if (!island.unlocked) return;
    final lesson = lessonToOpen(island.id, profile);
    if (lesson == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LessonScreen(island: island.id, lesson: lesson),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ProgressScope.of(context).active;
    final mapIslands = islandsFor(profile);

    return Scaffold(
      appBar: AppBar(title: const Text('خريطة الجزر')),
      body: AdventureBackground(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: mapIslands.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) {
              return const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  'اضغط على جزيرة مفتوحة للدخول إلى درسها',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              );
            }
            final island = mapIslands[i - 1];
            final focused = island.id == focusIsland;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                color: focused
                    ? const Color(0x55FFB627)
                    : island.unlocked
                        ? Colors.white
                        : Colors.blueGrey.shade100,
                child: ListTile(
                  enabled: island.unlocked,
                  leading: CircleAvatar(
                    backgroundColor: island.unlocked
                        ? AppColors.sea
                        : Colors.blueGrey,
                    child: Text(
                      '${island.level}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(island.title),
                  subtitle: Text(
                    island.unlocked
                        ? 'جزيرة مفتوحة'
                        : 'مغلقة — أكمل الجزيرة السابقة أولاً',
                  ),
                  trailing: Icon(
                    island.unlocked ? Icons.sailing : Icons.lock,
                    color: AppColors.sea,
                  ),
                  onTap: island.unlocked
                      ? () => openIsland(context, island, profile)
                      : null,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
