import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../services/progress_manager.dart';
import '../../widgets/adventure_background.dart';
import '../../widgets/quest_button.dart';

/// ركن الولي: بوابة برمز سري محلي بسيط، ثم تقرير عن تقدّم التلميذ.
class ParentCornerScreen extends StatefulWidget {
  const ParentCornerScreen({super.key, this.pin = defaultPin});

  /// الرمز الافتراضي للتحقق المحلي (بلا إنترنت ولا حسابات).
  static const String defaultPin = '1234';

  final String pin;

  @override
  State<ParentCornerScreen> createState() => _ParentCornerScreenState();
}

class _ParentCornerScreenState extends State<ParentCornerScreen> {
  final TextEditingController _pinController = TextEditingController();
  bool _authorized = false;
  bool _error = false;

  static String _scoreLabel(String key) => switch (key) {
        'quiz' => 'الاختبار السريع',
        'concours' => 'الكونكور',
        _ => key,
      };

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  void _checkPin() {
    if (_pinController.text == widget.pin) {
      setState(() {
        _authorized = true;
        _error = false;
      });
    } else {
      _pinController.clear();
      setState(() => _error = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ركن الولي')),
      body: AdventureBackground(
        child: _authorized
            ? _report()
            : SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.lock,
                                size: 64, color: AppColors.sea),
                            const SizedBox(height: 12),
                            const Text(
                              'للولي فقط: أدخل الرمز السري لعرض التقرير',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 18),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _pinController,
                              obscureText: true,
                              keyboardType: TextInputType.number,
                              maxLength: 4,
                              decoration: const InputDecoration(
                                labelText: 'الرمز',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            if (_error)
                              const Text(
                                'الرمز غير صحيح، حاول مجدداً',
                                style: TextStyle(color: Colors.red),
                              ),
                            QuestButton(
                              label: 'دخول',
                              icon: Icons.login,
                              primary: true,
                              onPressed: _checkPin,
                            ),
                            QuestButton(
                              label: 'رجوع',
                              icon: Icons.home,
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _report() {
    final manager = ProgressScope.of(context);
    return ListenableBuilder(
      listenable: manager,
      builder: (context, _) {
        final p = manager.active;
        final lessonsDone = p.stars.values.where((v) => v > 0).length;
        Widget stat(IconData icon, String title, String value) => Card(
              child: ListTile(
                leading: Icon(icon, color: AppColors.sea),
                title: Text(title),
                trailing: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'تقرير تقدّم ${p.name}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              stat(Icons.book, 'الدروس المنجزة', '$lessonsDone'),
              stat(Icons.star, 'مجموع النجوم', '${p.totalStars}'),
              stat(Icons.local_fire_department, 'أيام متتالية', '${p.streak}'),
              stat(Icons.calendar_today, 'تحديات اليوم المكتملة',
                  '${p.dailyCompleted.length}'),
              stat(Icons.paid, 'النقاط', '${p.coins}'),
              const SizedBox(height: 8),
              const Text(
                'نتائج الاختبارات',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              if (p.bestScore.isEmpty)
                const Card(child: ListTile(title: Text('لا توجد نتائج بعد')))
              else
                for (final entry in p.bestScore.entries)
                  stat(Icons.quiz, _scoreLabel(entry.key), '${entry.value}'),
              const SizedBox(height: 12),
              QuestButton(
                label: 'رجوع',
                icon: Icons.home,
                primary: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        );
      },
    );
  }
}
