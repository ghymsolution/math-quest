import '../data/quiz_questions.dart';
import '../models/quiz_question.dart';
import 'progress_manager.dart';

/// تحدٍّ يومي واحد يُختار بشكل حتمي من التاريخ، ويُحفظ محلياً بلا إنترنت.
class DailyService {
  DailyService({ProgressManager? progress, List<QuizQuestion>? questions})
      : _progress = progress ?? ProgressManager(),
        _questions = questions ?? quizBank;

  final ProgressManager _progress;
  final List<QuizQuestion> _questions;

  /// مفتاح اليوم محلياً بصيغة YYYY-MM-DD.
  static String dateKey(DateTime now) =>
      '${now.year.toString().padLeft(4, '0')}-'
      '${now.month.toString().padLeft(2, '0')}-'
      '${now.day.toString().padLeft(2, '0')}';

  static int dayOfYear(DateTime now) =>
      now.difference(DateTime(now.year)).inDays;

  static Duration timeUntilNextDay(DateTime now) =>
      DateTime(now.year, now.month, now.day + 1).difference(now);

  QuizQuestion getTodayChallenge(DateTime now) {
    if (_questions.isEmpty) {
      throw StateError('لا توجد أسئلة للتحدي اليومي.');
    }
    return _questions[dayOfYear(now) % _questions.length];
  }

  bool isCompletedToday(DateTime now) =>
      _progress.active.dailyCompleted.contains(dateKey(now));

  bool isAttemptedToday(DateTime now) =>
      _progress.active.dailyAttempted.contains(dateKey(now));

  void markAttempted(DateTime now) => _progress.update((p) {
        p.dailyAttempted.add(dateKey(now));
      });

  void markCompleted(DateTime now) => _progress.update((p) {
        p.dailyCompleted.add(dateKey(now));
        p.touchStreak(now);
      });
}