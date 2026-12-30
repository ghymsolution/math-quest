import '../../models/quiz_question.dart';

/// محرّك اختبار بسيط: سؤال واحد في كل مرة، وإجابة واحدة مسموحة لكل سؤال.
class QuizEngine {
  QuizEngine(this.questions);

  final List<QuizQuestion> questions;
  int _currentIndex = 0;
  int _score = 0;
  final Map<int, int> _answers = {};

  int get currentIndex => _currentIndex;

  QuizQuestion get current {
    if (isFinished) {
      throw StateError('الاختبار انتهى، لا يوجد سؤال حالي.');
    }
    return questions[_currentIndex];
  }

  /// الإجابة الصحيحة لكل سؤال تزيد النقطة واحدة.
  int get score => _score;

  bool get isFinished => _currentIndex >= questions.length;

  /// لا يمكن الإجابة مرتين على السؤال نفسه.
  bool get isAnswered => _answers.containsKey(_currentIndex);

  /// فهرس الخيار المختار للسؤال الحالي، إن وُجد.
  int? get selectedAnswer => _answers[_currentIndex];

  /// كل الإجابات المسجّلة: فهرس السؤال ← فهرس الخيار.
  Map<int, int> get answers => Map.unmodifiable(_answers);

  /// يسجّل إجابة واحدة ويعيد true إن كانت صحيحة.
  /// يعيد false دون تغيير النتيجة إذا أُجيب على السؤال من قبل أو كان الفهرس غير صالح.
  bool answer(int index) {
    if (isFinished || isAnswered) return false;
    if (index < 0 || index >= current.options.length) return false;
    _answers[_currentIndex] = index;
    final correct = current.isCorrect(index);
    if (correct) _score++;
    return correct;
  }

  /// ينتقل إلى السؤال التالي بعد الإجابة على الحالي فقط.
  void next() {
    if (isFinished || !isAnswered) return;
    _currentIndex++;
  }

  /// نتيجة كل سؤال بالترتيب (صحيحة / خاطئة).
  List<bool> get breakdown => [
        for (var i = 0; i < questions.length; i++)
          _answers[i] == questions[i].correctIndex,
      ];

  int get maxScore => questions.length;

  int get stars {
    final ratio = maxScore == 0 ? 0 : score / maxScore;
    if (ratio >= 0.9) return 3;
    if (ratio >= 0.7) return 2;
    return ratio >= 0.5 ? 1 : 0;
  }
}
