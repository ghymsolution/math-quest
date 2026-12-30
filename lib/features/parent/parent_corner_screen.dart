import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../services/progress_manager.dart';
import '../../widgets/adventure_background.dart';
import '../../widgets/quest_button.dart';

/// ركن الولي: بوابة برمز سري محلي بسيط، ثم تقرير عن تقدّم التلميذ.
class ParentCornerScreen extends StatefulWidget {
  const ParentCornerScreen({super.key, this.pin});

  /// الرمز الافتراضي للتحقق المحلي (بلا إنترنت ولا حسابات).
  static const String defaultPin = '1234';

  /// إن لم يُمرَّر، يُستعمل الرمز المحفوظ على الجهاز.
  final String? pin;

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

  Future<void> _changePin() async {
    final manager = ProgressScope.of(context);
    var input = '';
    final pin = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: const Text('رمز سري جديد (4 أرقام)'),
        content: TextField(
          keyboardType: TextInputType.number,
          maxLength: 4,
          obscureText: true,
          onChanged: (v) => input = v,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, input),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    if (pin == null || !mounted) return;
    final valid = RegExp(r'^\d{4}$').hasMatch(pin) &&
        pin != ParentCornerScreen.defaultPin;
    if (valid) await manager.setParentPin(pin);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(valid
            ? 'تم حفظ الرمز الجديد'
            : 'أدخل 4 أرقام مختلفة عن الرمز الافتراضي'),
      ),
    );
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  void _checkPin() {
    final pin = widget.pin ??
        ProgressScope.maybeOf(context)?.parentPin ??
        ParentCornerScreen.defaultPin;
    if (_pinController.text == pin) {
      setState(() {
        _authorized = true;
        _error = false;
      });
      // الرمز الافتراضي يعرفه الجميع: نطلب تغييره.
      if (widget.pin == null && pin == ParentCornerScreen.defaultPin) {
        _changePin();
      }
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
        final lessonsDone = p.stars.entries
            .where((e) => e.value > 0 && e.key != 'quiz' && e.key != 'concours')
            .length;
        Widget stat(IconData icon, String title, String value) => Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            leading: Icon(icon, color: AppColors.tealButton),
            title: Text(title,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.tealButton,
              ),
            ),
          ),
        );

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'تقرير متابعة التلميذ: ${p.name}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'متابعة شاملة لدروس ونتائج واختبارات السنة السادسة أساسي',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              stat(Icons.book, 'الدروس المنجزة بنجاح', '$lessonsDone'),
              stat(Icons.star, 'مجموع النجوم المكتسبة', '${p.totalStars}'),
              stat(Icons.local_fire_department, 'سلسلة أيام المتابعة',
                  '${p.currentStreak(DateTime.now())} أيام'),
              stat(Icons.calendar_today, 'تحديات اليوم المكتملة',
                  '${p.dailyCompleted.length} أيام'),
              stat(Icons.paid, 'رصيد النقاط (العملات المعدنية)',
                  '${p.coins} نقطة'),
              const SizedBox(height: 12),
              const Text(
                'سجل نتائج الاختبارات والامتحانات',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              if (p.bestScore.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('لم يُجري التلميذ أي اختبار أو امتحان بعد.',
                        textAlign: TextAlign.center),
                  ),
                )
              else
                for (final entry in p.bestScore.entries)
                  stat(Icons.quiz, _scoreLabel(entry.key), '${entry.value}'),
              const SizedBox(height: 16),
              Card(
                color: AppColors.lagoon,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: const [
                      Text(
                        '💡 نصيحة للولي:',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'تشجيع التلميذ على إنجاز "تحدي اليوم" بانتظام يضمن له استيعاب المهارات الأساسية للرياضيات دون انقطاع.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              QuestButton(
                label: 'تغيير الرمز السري',
                icon: Icons.password,
                onPressed: _changePin,
              ),
              QuestButton(
                label: 'رجوع للرئيسية',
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
