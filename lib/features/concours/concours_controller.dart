import '../../models/quiz_question.dart';

/// متحكّم امتحان الكونكور الموقّت: عدّاد تنازلي، تنقّل حرّ بين الأسئلة،
/// وتسليم يحسب النتيجة والتقرير لكل سؤال.
class ConcoursController {
  ConcoursController(this.questions, Duration duration)
      : _durationSeconds = duration.inSeconds;

  final List<QuizQuestion> questions;
  final int _durationSeconds;
  int _remainingSeconds = 0;
  int _currentIndex = 0;
  bool _started = false;
  bool _submitted = false;
  int _score = 0;
  final Map<int, int> _answers = {};

  void start() {
    _remainingSeconds = _durationSeconds;
    _currentIndex = 0;
    _answers.clear();
    _score = 0;
    _started = true;
    _submitted = false;
  }

  /// ينقص العدّاد ثانية واحدة في كل استدعاء حتى الصفر.
  void tick() {
    if (!_started || _submitted || _remainingSeconds <= 0) return;
    _remainingSeconds--;
  }

  bool get isTimeUp => _started && _remainingSeconds <= 0;
  int get remainingSeconds => _remainingSeconds;
  bool get isStarted => _started;
  bool get isSubmitted => _submitted;
  int get currentIndex => _currentIndex;
  bool get hasPrevious => _currentIndex > 0;
  bool get hasNext => _currentIndex < questions.length - 1;

  QuizQuestion get current {
    if (questions.isEmpty) {
      throw StateError('لا توجد أسئلة في الكونكور.');
    }
    return questions[_currentIndex];
  }

  int? answerFor(int questionIndex) => _answers[questionIndex];
  int get answeredCount => _answers.length;
  int get maxScore => questions.length;

  void goTo(int index) {
    if (_submitted || isTimeUp || index < 0 || index >= questions.length) {
      return;
    }
    _currentIndex = index;
  }

  void next() => goTo(_currentIndex + 1);
  void previous() => goTo(_currentIndex - 1);

  void select(int optionIndex) {
    if (_submitted || isTimeUp) return;
    if (optionIndex < 0 || optionIndex >= current.options.length) return;
    _answers[_currentIndex] = optionIndex;
  }

  /// يسلّم الامتحان ويعيد النتيجة النهائية.
  int submit() {
    _submitted = true;
    _score = 0;
    for (var i = 0; i < questions.length; i++) {
      if (_answers[i] == questions[i].correctIndex) _score++;
    }
    return _score;
  }

  int get score {
    if (_submitted) return _score;
    var live = 0;
    for (final entry in _answers.entries) {
      if (entry.value == questions[entry.key].correctIndex) live++;
    }
    return live;
  }

  /// نتيجة كل سؤال بالترتيب (صحيحة / خاطئة / لم يُجب عنه).
  List<bool> get breakdown => [
        for (var i = 0; i < questions.length; i++)
          _answers[i] == questions[i].correctIndex,
      ];

  int get stars {
    final ratio = maxScore == 0 ? 0 : score / maxScore;
    if (ratio >= 0.9) return 3;
    if (ratio >= 0.7) return 2;
    return ratio >= 0.5 ? 1 : 0;
  }
}
