enum QType { choice, number, trueFalse, order }

class Question {
  const Question(this.id, this.type, this.prompt, this.answer,
      {required this.hint, required this.steps, this.options = const []});

  final String id, prompt, answer, hint;
  final QType type;
  final List<String> steps, options;
}

class Lesson {
  const Lesson(this.id, this.title, this.questions);

  final String id, title;
  final List<Question> questions;
}

class Island {
  const Island(this.id, this.title, this.subtitle,
      {this.lessons = const [], this.preview = false});

  final String id, title, subtitle;
  final List<Lesson> lessons;

  /// جزيرة مفتوحة للتجربة حتى قبل إتمام ما قبلها.
  final bool preview;
}
