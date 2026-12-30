import 'package:flutter/material.dart';

import '../services/progress_manager.dart';
import '../widgets/adventure_background.dart';
import '../widgets/companion.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const _avatars = ['🦊', '🐱', '🦁', '🐼', '🐬'];

  Future<void> _edit(BuildContext context, {required bool isNew}) async {
    final manager = ProgressScope.of(context);
    var name = isNew ? '' : manager.active.name;
    var avatar = isNew ? _avatars.first : manager.active.avatar;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (dialog, setState) => AlertDialog(
          scrollable: true,
          title: Text(isNew ? 'تلميذ جديد' : 'تعديل الملف'),
          content: Column(
            children: [
              TextFormField(
                initialValue: name,
                maxLength: 20,
                onChanged: (v) => name = v,
                decoration: const InputDecoration(labelText: 'الاسم'),
              ),
              Wrap(
                spacing: 8,
                children: [
                  for (final a in _avatars)
                    ChoiceChip(
                      label: Text(a, style: const TextStyle(fontSize: 24)),
                      selected: a == avatar,
                      onSelected: (_) => setState(() => avatar = a),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
    if (saved != true || name.trim().isEmpty) return;
    if (isNew) {
      await manager.addProfile(name.trim(), avatar);
    } else {
      await manager.update((p) {
        p.name = name.trim();
        p.avatar = avatar;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final manager = ProgressScope.of(context);
    final p = manager.active;
    Widget stat(IconData icon, String title, String value) => Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: Text(value, style: const TextStyle(fontSize: 18)),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('ملف التلميذ')),
      body: AdventureBackground(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Center(child: Companion(mood: Mood.think, size: 90)),
            Wrap(
              spacing: 8,
              children: [
                for (final a in _avatars)
                  ChoiceChip(
                    label: Text(a, style: const TextStyle(fontSize: 24)),
                    selected: a == p.avatar,
                    onSelected: (_) => _edit(context, isNew: false),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            stat(Icons.remove, 'الدروس', p.totalStars.toString()),
            stat(Icons.quiz, 'الاختبارات السريعة', '${p.stars['quiz'] ?? 0}'),
            stat(Icons.timer, 'الكونكور', '${p.stars['concours'] ?? 0}'),
            stat(Icons.trending_up, 'السلسلة', p.currentStreak(DateTime.now()).toString()),
            stat(Icons.remove_circle, 'نقاط الخبرة', p.xp.toString()),
            stat(Icons.remove_circle, 'الدنانير', p.coins.toString()),
          ],
        ),
      ),
    );
  }
}