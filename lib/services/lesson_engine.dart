import '../models/lesson.dart';

enum Outcome { correct, hint, wrong }

/// منطق الدرس: محاولة ثانية مع تلميح قبل احتساب الخطأ.
class LessonSession {
  LessonSession(this.lesson);

  final Lesson lesson;
  int index = 0;
  int points = 0;
  bool hinted = false;
  final Set<String> missed = {}, solved = {};

  Question get current => lesson.questions[index];
  bool get finished => index >= lesson.questions.length;

  static int? _thousandths(String text) {
    final value = double.tryParse(text.trim().replaceAll(',', '.'));
    return value == null || !value.isFinite ? null : (value * 1000).round();
  }

  static bool isCorrect(Question q, String input) {
    if (q.type != QType.number) return input == q.answer;
    final value = _thousandths(input);
    return value != null && value == _thousandths(q.answer);
  }

  Outcome submit(String input) {
    final q = current;
    if (isCorrect(q, input)) {
      points += hinted ? 1 : 2;
      if (!hinted) solved.add(q.id);
      return Outcome.correct;
    }
    missed.add(q.id);
    // في «صح / خطأ» لا معنى لمحاولة ثانية.
    if (!hinted && q.type != QType.trueFalse) {
      hinted = true;
      return Outcome.hint;
    }
    return Outcome.wrong;
  }

  void next() {
    index++;
    hinted = false;
  }

  int get stars {
    final ratio = points / (2 * lesson.questions.length);
    if (ratio >= 0.9) return 3;
    if (ratio >= 0.7) return 2;
    return ratio >= 0.5 ? 1 : 0;
  }
}
