/// سؤال اختبار باختيار من متعدد، يُستعمل في الاختبار السريع
/// وتحدي اليوم ووضع الكونكور.
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    this.explanation,
  });

  final String id;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String? explanation;

  bool isCorrect(int index) => index == correctIndex;

  String get correctAnswer => options[correctIndex];
}
