import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/islands.dart';
import '../features/map/island_map_screen.dart';
import '../models/student_profile.dart';
import '../services/progress_manager.dart';
import '../widgets/adventure_background.dart';
import 'lesson_screen.dart';

class WorldMapScreen extends StatelessWidget {
  const WorldMapScreen({super.key});

  static bool _done(StudentProfile p, String id) => (p.stars[id] ?? 0) > 0;

  @override
  Widget build(BuildContext context) {
    final p = ProgressScope.of(context).active;
    return Scaffold(
      appBar: AppBar(title: const Text('خريطة العالم')),
      body: AdventureBackground(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: islands.length,
          itemBuilder: (context, i) {
            final island = islands[i];
            final lessons = island.lessons;
            final previous = i == 0 ? null : islands[i - 1].lessons;
            final open = lessons.isNotEmpty &&
                (previous == null ||
                    island.preview ||
                    (previous.isNotEmpty &&
                        previous.every((l) => _done(p, l.id))));
            final done = lessons.where((l) => _done(p, l.id)).length;
            final total =
                lessons.fold(0, (sum, l) => sum + (p.stars[l.id] ?? 0));
            final stars = lessons.isEmpty ? 0 : total ~/ lessons.length;
            final status = lessons.isEmpty
                ? 'قريباً'
                : !open
                    ? 'مغلقة'
                    : done == lessons.length
                        ? 'مكتملة'
                        : 'مفتوحة';

            return Padding(
              padding: EdgeInsetsDirectional.only(
                start: i.isOdd ? 32 : 0,
                end: i.isOdd ? 0 : 32,
                bottom: 16,
              ),
              child: Card(
                color: open ? Colors.white : Colors.blueGrey.shade100,
                child: Column(
                  children: [
                    ListTile(
                      enabled: open,
                      leading: Icon(
                        open ? Icons.landscape : Icons.lock,
                        size: 40,
                        color: AppColors.sea,
                      ),
                      title: Text(island.title),
                      subtitle: Text('${island.subtitle}\n$status'),
                      trailing: open ? const Icon(Icons.chevron_left) : null,
                      onTap: open
                          ? () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => IslandMapScreen(
                                    focusIsland: island.id,
                                  ),
                                ),
                              )
                          : null,
                    ),
                    if (lessons.isNotEmpty && open) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: LinearProgressIndicator(
                          value: done / lessons.length,
                          color: AppColors.treasure,
                          minHeight: 8,
                        ),
                      ),
                      _Stars(stars),
                    ],
                    if (open)
                      for (var j = 0; j < lessons.length; j++)
                        ListTile(
                          minTileHeight: 60,
                          enabled: j == 0 || _done(p, lessons[j - 1].id),
                          title: Text(lessons[j].title),
                          trailing: _Stars(p.stars[lessons[j].id] ?? 0),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => LessonScreen(
                                island: island.id,
                                lesson: lessons[j],
                              ),
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars(this.count);

  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$count من 3 نجوم',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++)
              Icon(
                i < count ? Icons.star : Icons.star_border,
                color: AppColors.treasure,
              ),
          ],
        ),
      );
}
