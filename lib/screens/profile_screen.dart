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
              alignment: WrapAlignment.center,
              children: [
                for (final other in manager.profiles)
                  ChoiceChip(
                    label: Text('${other.avatar} ${other.name}'),
                    selected: other.id == p.id,
                    onSelected: (_) => manager.switchTo(other.id),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.add),
                  label: const Text('تلميذ جديد'),
                  onPressed: () => _edit(context, isNew: true),
                ),
              ],
            ),
            TextButton(
              onPressed: () => _edit(context, isNew: false),
              child: const Text('تعديل الاسم والصورة'),
            ),
            stat(Icons.star, 'النجوم', '${p.totalStars}'),
            stat(Icons.bolt, 'نقاط الخبرة', '${p.xp}'),
            stat(Icons.paid, 'الدنانير', '${p.coins}'),
            stat(Icons.local_fire_department, 'أيام متتالية', '${p.currentStreak(DateTime.now())}'),
            if (p.currentStreak(DateTime.now()) >= 3) stat(Icons.military_tech, 'وسام المثابرة', '✓'),
            if (p.totalStars >= 10)
              stat(Icons.emoji_events, 'وسام جامع النجوم', '✓'),
          ],
        ),
      ),
    );
  }
}