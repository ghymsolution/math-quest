import 'package:flutter/material.dart';

import '../services/progress_manager.dart';
import '../widgets/adventure_background.dart';
import '../widgets/parent_gate.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final manager = ProgressScope.of(context);
    final p = manager.active;
    Widget toggle(String title, bool value, void Function(bool) set) => Card(
          child: SwitchListTile(
            title: Text(title),
            value: value,
            onChanged: (v) => manager.update((_) => set(v)),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: AdventureBackground(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            toggle('الصوت', p.sound, (v) => p.sound = v),
            toggle('الاهتزاز', p.haptics, (v) => p.haptics = v),
            toggle('تقليل الحركة', p.reduceMotion, (v) => p.reduceMotion = v),
            const SizedBox(height: 12),
            const Text('حجم الخط'),
            SegmentedButton<double>(
              segments: const [
                ButtonSegment(value: 1, label: Text('عادي')),
                ButtonSegment(value: 1.15, label: Text('كبير')),
                ButtonSegment(value: 1.3, label: Text('أكبر')),
              ],
              selected: {p.fontScale},
              onSelectionChanged: (s) =>
                  manager.update((p) => p.fontScale = s.first),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              icon: const Icon(Icons.delete_outline),
              label: const Text('مسح تقدم هذا التلميذ'),
              onPressed: () async {
                if (await parentGate(context)) await manager.resetActive();
              },
            ),
          ],
        ),
      ),
    );
  }
}
