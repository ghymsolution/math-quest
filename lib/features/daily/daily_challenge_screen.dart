import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../features/quiz/quiz_screen.dart';
import '../../models/quiz_question.dart';
import '../../services/daily_service.dart';
import '../../services/progress_manager.dart';
import '../../services/rewards_service.dart';
import '../../widgets/adventure_background.dart';
import '../../widgets/companion.dart';
import '../../widgets/quest_button.dart';

/// شاشة تحدي اليوم: سؤال واحد ثابت لكل يوم، عدّاد حتى اليوم التالي،
/// وحالة «مكتمل» تمنع احتساب التحدي أكثر من مرة.
class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({super.key, this.daily, this.rewards});

  final DailyService? daily;
  final RewardsService? rewards;

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  Timer? _timer;
  DateTime _now = DateTime.now();
  DailyService? _daily;
  RewardsService? _rewards;

  static const int rewardPoints = 10;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final progress = ProgressScope.of(context);
    _daily ??= widget.daily ?? DailyService(progress: progress);
    _rewards ??= widget.rewards ?? RewardsService(progress);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  static String _format(Duration d) =>
      '${d.inHours.toString().padLeft(2, '0')}:'
      '${(d.inMinutes % 60).toString().padLeft(2, '0')}:'
      '${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  /// النقاط تُمنح للمحاولة الأولى فقط، وما بعدها للتدرّب.
  void _record(bool correct) {
    final daily = _daily!;
    final now = DateTime.now();
    if (daily.isAttemptedToday(now)) return;
    daily.markAttempted(now);
    if (correct && !daily.isCompletedToday(now)) {
      daily.markCompleted(now);
      _rewards!.addPoints(rewardPoints);
    }
  }

  Future<void> _play(QuizQuestion challenge) async {
    await Navigator.of(context).push<int>(
      MaterialPageRoute<int>(
        builder: (_) => QuizScreen(
          questions: [challenge],
          title: 'تحدي اليوم',
          saveProgress: false,
          onAnswered: _record,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final manager = ProgressScope.of(context);
    final daily = _daily ?? DailyService(progress: manager);
    final challenge = daily.getTodayChallenge(_now);
    final done = daily.isCompletedToday(_now);
    final tried = daily.isAttemptedToday(_now);
    final remaining = DailyService.timeUntilNextDay(_now);

    return Scaffold(
      appBar: AppBar(title: const Text('تحدي اليوم')),
      body: AdventureBackground(
        child: ListenableBuilder(
          listenable: manager,
          builder: (context, _) => SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Companion(mood: done ? Mood.cheer : Mood.think, size: 100),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            done
                                ? 'أحسنت! أتممت تحدي اليوم (+$rewardPoints نقطة)'
                                : 'سؤال اليوم',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            challenge.prompt,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 22),
                          ),
                          if (done && challenge.explanation != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              'الشرح: ${challenge.explanation}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    color: Colors.white,
                    child: ListTile(
                      leading: const Icon(Icons.hourglass_bottom,
                          color: AppColors.sea),
                      title: const Text('الوقت المتبقي حتى التحدي القادم'),
                      trailing: Text(
                        _format(remaining),
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (done)
                    const Text(
                      'لا يمكن إعادة التحدي قبل الغد',
                      textAlign: TextAlign.center,
                    )
                  else
                    QuestButton(
                      label: tried ? 'تدرّب (دون نقاط)' : 'ابدأ التحدي',
                      icon: Icons.play_arrow,
                      primary: true,
                      onPressed: () => _play(challenge),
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
    );
  }
}