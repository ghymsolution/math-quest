import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../core/theme.dart';
import '../data/islands.dart';
import '../models/student_profile.dart';
import '../services/progress_manager.dart';
import '../widgets/adventure_background.dart';
import '../widgets/companion.dart';
import '../widgets/quest_button.dart';
import 'lesson_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _messages = [
    (Mood.happy, 'مرحباً! أنا فانوس، رفيقك في المغامرة.'),
    (Mood.think, 'هل أنت مستعد للتفكير معي؟'),
    (Mood.cheer, 'الخطأ يساعدنا على التعلم. هيا بنا!'),
  ];
  int _index = 0;

  /// يفتح آخر درس، أو الموالي إن أُنجز، وإلا خريطة العالم.
  void _resume(StudentProfile p) {
    for (final island in islands) {
      if (island.id != p.lastIsland) continue;
      for (final lesson in island.lessons) {
        if (lesson.id != p.lastLesson) continue;
        final next = LessonScreen.nextAfter(
          island.id,
          lesson.id,
          p.stars[lesson.id] ?? 0,
          p,
        );
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => LessonScreen(
              island: next?.island ?? island.id,
              lesson: next?.lesson ?? lesson,
            ),
          ),
        );
        return;
      }
    }
    Navigator.of(context).pushNamed(Routes.map);
  }

  @override
  Widget build(BuildContext context) {
    void open(String route) => Navigator.of(context).pushNamed(route);
    final hasProgress = ProgressScope.of(context).active.lastLesson != null;
    final (mood, message) = _messages[_index];

    return Scaffold(
      body: AdventureBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Text(
                  'Math Quest',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                    color: AppColors.sea,
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => setState(
                    () => _index = (_index + 1) % _messages.length,
                  ),
                  child: Column(
                    children: [
                      Companion(mood: mood),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          message,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                QuestButton(
                  label: 'ابدأ',
                  icon: Icons.sailing,
                  primary: true,
                  onPressed: () => open(Routes.levels),
                ),
                QuestButton(
                  label: 'اختبار سريع',
                  icon: Icons.quiz,
                  onPressed: () => open(Routes.quiz),
                ),
                QuestButton(
                  label: 'تحدي اليوم',
                  icon: Icons.calendar_today,
                  onPressed: () => open(Routes.daily),
                ),
                QuestButton(
                  label: 'وضع الكونكور',
                  icon: Icons.timer,
                  onPressed: () => open(Routes.concours),
                ),
                QuestButton(
                  label: 'المتجر',
                  icon: Icons.store,
                  onPressed: () => open(Routes.shop),
                ),
                QuestButton(
                  label: 'ركن الولي',
                  icon: Icons.family_restroom,
                  onPressed: () => open(Routes.parent),
                ),
                QuestButton(
                  label: 'متابعة المغامرة',
                  icon: Icons.bookmark,
                  onPressed: hasProgress
                      ? () => _resume(ProgressScope.of(context).active)
                      : null,
                ),
                if (!hasProgress) const Text('لا يوجد تقدم محفوظ بعد'),
                QuestButton(
                  label: 'ملف التلميذ',
                  icon: Icons.person,
                  onPressed: () => open(Routes.profile),
                ),
                QuestButton(
                  label: 'الإعدادات',
                  icon: Icons.settings,
                  onPressed: () => open(Routes.settings),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}