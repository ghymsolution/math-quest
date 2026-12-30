import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';
import '../../data/quiz_questions.dart';
import '../../models/quiz_question.dart';
import '../../services/progress_manager.dart';
import '../../widgets/adventure_background.dart';
import '../../widgets/companion.dart';
import '../../widgets/quest_button.dart';
import 'quiz_engine.dart';

/// شاشة الاختبار السريع: تعرض سؤالاً واحداً مع شريط التقدّم،
/// ثم النتيجة وتحفظها محلياً عبر [ProgressManager].
class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.questions,
    this.title = 'اختبار سريع',
    this.progressLessonId = 'quiz',
    this.saveProgress = true,
    this.onAnswered,
  });

  final List<QuizQuestion> questions;
  final String title;
  final String progressLessonId;
  final bool saveProgress;

  /// يُستدعى فور الإجابة على سؤال، مع صحة الإجابة.
  final ValueChanged<bool>? onAnswered;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late QuizEngine _engine = QuizEngine(widget.questions);
  bool _saved = false;

  static TextDirection _direction(String text) =>
      text.startsWith(RegExp(r'\d')) ? TextDirection.ltr : TextDirection.rtl;

  void _answer(int index) {
    if (ProgressScope.maybeOf(context)?.active.haptics ?? false) {
      HapticFeedback.lightImpact();
    }
    var correct = false;
    setState(() => correct = _engine.answer(index));
    widget.onAnswered?.call(correct);
  }

  void _next() {
    setState(() => _engine.next());
    if (!_engine.isFinished || _saved) return;
    _saved = true;
    if (widget.saveProgress) {
      ProgressScope.of(context).recordLesson(
        island: 'quiz',
        lesson: widget.progressLessonId,
        score: _engine.score,
        stars: _engine.stars,
      );
    }
  }

  void _restart() => setState(() {
        _engine = QuizEngine(widget.questions);
        _saved = false;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: AdventureBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: _engine.isFinished ? _summary() : _question(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _bubble(String text, {IconData? icon}) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, color: AppColors.sea),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ],
          ),
        ),
      );

  List<Widget> _question() {
    final q = _engine.current;
    final answered = _engine.isAnswered;
    final correct = answered && _engine.selectedAnswer == q.correctIndex;
    return [
      LinearProgressIndicator(
        value: widget.questions.isEmpty
            ? 1
            : _engine.currentIndex / widget.questions.length,
        color: AppColors.treasure,
        minHeight: 10,
      ),
      const SizedBox(height: 12),
      Text('السؤال ${_engine.currentIndex + 1} من ${widget.questions.length}'),
      const SizedBox(height: 12),
      Companion(
        size: 80,
        mood: !answered
            ? Mood.happy
            : correct
                ? Mood.cheer
                : Mood.think,
      ),
      _bubble(q.prompt),
      const SizedBox(height: 8),
      for (final (i, option) in q.options.indexed) _option(i, option),
      if (answered) ...[
        const SizedBox(height: 12),
        _bubble(
          correct ? 'أحسنت! إجابة صحيحة.' : 'ليست الإجابة الصحيحة.',
          icon: correct ? Icons.check_circle : Icons.info_outline,
        ),
        if (q.explanation != null) _bubble('الشرح: ${q.explanation}'),
        QuestButton(
          label: _engine.currentIndex + 1 == widget.questions.length
              ? 'عرض النتيجة'
              : 'التالي',
          icon: Icons.arrow_forward,
          primary: true,
          onPressed: _next,
        ),
      ],
    ];
  }

  Widget _option(int index, String text) {
    final answered = _engine.isAnswered;
    Color? background;
    if (answered) {
      if (index == _engine.current.correctIndex) {
        background = Colors.green.shade100;
      } else if (index == _engine.selectedAnswer) {
        background = Colors.red.shade100;
      }
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.tonal(
          onPressed: answered ? null : () => _answer(index),
          style: FilledButton.styleFrom(
            backgroundColor: background,
            minimumSize: const Size.fromHeight(60),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Text(
            text,
            textDirection: _direction(text),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  List<Widget> _summary() => [
        Companion(
          mood: _engine.stars > 0 ? Mood.cheer : Mood.think,
          size: 110,
        ),
        const SizedBox(height: 12),
        _bubble(
          _engine.stars > 0
              ? 'أحسنت! أنهيت الاختبار.'
              : 'حاول مرة أخرى لتحسن نتيجتك!',
        ),
        _bubble(
          'النتيجة: ${_engine.score} من ${widget.questions.length}\n'
          'النجوم: ${_engine.stars} من 3',
        ),
        const SizedBox(height: 12),
        QuestButton(
          label: 'إعادة الاختبار',
          icon: Icons.replay,
          onPressed: _restart,
        ),
        QuestButton(
          label: 'رجوع',
          icon: Icons.home,
          primary: true,
          onPressed: () => Navigator.of(context).pop(_engine.score),
        ),
      ];
}

/// اختبار سريع بثلاثة أسئلة عشوائية، تتجدّد عند كل دخول.
class QuickQuizScreen extends StatefulWidget {
  const QuickQuizScreen({super.key});

  @override
  State<QuickQuizScreen> createState() => _QuickQuizScreenState();
}

class _QuickQuizScreenState extends State<QuickQuizScreen> {
  late final List<QuizQuestion> _questions =
      ([...quizBank]..shuffle()).take(3).toList();

  @override
  Widget build(BuildContext context) => QuizScreen(questions: _questions);
}