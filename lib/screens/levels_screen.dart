import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../data/grade_levels.dart';
import '../widgets/quest_button.dart';

class LevelsScreen extends StatelessWidget {
  const LevelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('اختر مستواك')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          for (final level in availableLevels)
            QuestButton(
              label: level.title,
              icon: Icons.school,
              onPressed: () => Navigator.of(context).pushNamed(Routes.map),
            ),
        ],
      ),
    );
  }
}
