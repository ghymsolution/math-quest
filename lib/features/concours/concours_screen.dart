import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/quiz_questions.dart';
import '../../models/quiz_question.dart';
import '../../services/progress_manager.dart';
import '../../widgets/adventure_background.dart';
import '../../widgets/companion.dart';
import '../../widgets/quest_button.dart';
import 'concours_controller.dart';

/// شاشة امتحان الكونكور: مؤقّت، تنقّل بين الأسئلة، تسليم،
/// وتقرير تفصيلي لكل سؤال.
class ConcoursScreen extends StatefulWidget {
  const ConcoursScreen({
    super.key,
    this.questions,
    this.duration = const Duration(minutes: 5),
  });

  final List<QuizQuestion>? questions;
  final Duration duration;

  @override
  State<ConcoursScreen> createState() => _ConcoursScreenState();
}

class _ConcoursScreenState extends State<ConcoursScreen> {
  late final List<QuizQuestion> _questions = widget.questions ?? quizBank;
  late final ConcoursController _controller =
      ConcoursController(_questions, widget.duration);
  Timer? _timer;
  bool _saved = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  static String _format(Duration d) =>
      '${d.inMinutes.toString().padLeft(2, '0')}:'
      '${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  void _start() {
    _controller.start();
    _saved = false;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _controller.isSubmitted) return;
      _controller.tick();
      if (_controller.isTimeUp) {
        _finish();
        return;
      }
      setState(() {});
    });
    setState(() {});
  }

  void _finish() {
    _timer?.cancel();
    final score = _controller.submit();
    setState(() {});
    if (_saved) return;
    _saved = true;
    ProgressScope.of(context).recordLesson(
          island: 'concours',
          lesson: 'concours',
          score: score,
          stars: _controller.stars,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('وضع الكونكور')),
      body: AdventureBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: !_controller.isStarted
                ? _intro()
                : _controller.isSubmitted
                    ? _result()
                    : _exam(),
          ),
        ),
      ),
    );
  }

  Widget _intro() => Column(
        children: [
          const Companion(size: 110),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'امتحان موقّت من ${_questions.length} أسئلة خلال '
                '${widget.duration.inMinutes} دقائق.\n'
                'يمكنك التنقل بين الأسئلة ثم التسليم في أي وقت، '
                'وستظهر نتيجة كل سؤال بعد التسليم.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
          const SizedBox(height: 16),
          QuestButton(
            label: 'ابدأ الامتحان',
            icon: Icons.timer,
            primary: true,
            onPressed: _start,
          ),
          QuestButton(
            label: 'رجوع',
            icon: Icons.home,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      );

  Widget _exam() {
    final q = _controller.current;
    final selected = _controller.answerFor(_controller.currentIndex);
    return Column(
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.timer, color: AppColors.sea),
            title: const Text('الوقت المتبقي'),
            trailing: Text(
              _format(Duration(seconds: _controller.remainingSeconds)),
              textDirection: TextDirection.ltr,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.sea,
              ),
            ),
          ),
        ),
        LinearProgressIndicator(
          value: widget.duration.inSeconds == 0
              ? 0
              : _controller.remainingSeconds / widget.duration.inSeconds,
          color: AppColors.treasure,
          minHeight: 8,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _questions.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) => ChoiceChip(
              label: Text('${i + 1}'),
              selected: i == _controller.currentIndex,
              backgroundColor: _controller.answerFor(i) != null
                  ? AppColors.lagoon
                  : null,
              onSelected: (_) => setState(() => _controller.goTo(i)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'السؤال ${_controller.currentIndex + 1} من ${_questions.length} '
          '(${_controller.answeredCount} أُجيب عنه)',
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              q.prompt,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20),
            ),
          ),
        ),
        for (final (i, option) in q.options.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.tonal(
                onPressed: () => setState(() => _controller.select(i)),
                style: FilledButton.styleFrom(
                  backgroundColor: selected == i
                      ? const Color(0x80FFB627)
                      : null,
                  minimumSize: const Size.fromHeight(56),
                ),
                child: Text(
                  option,
                  textDirection: option.startsWith(RegExp(r'\d'))
                      ? TextDirection.ltr
                      : TextDirection.rtl,
                  style: const TextStyle(fontSize: 19),
                ),
              ),
            ),
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: QuestButton(
                label: 'السابق',
                icon: Icons.chevron_right,
                onPressed: _controller.hasPrevious
                    ? () => setState(_controller.previous)
                    : null,
              ),
            ),
            Expanded(
              child: QuestButton(
                label: 'التالي',
                icon: Icons.chevron_left,
                onPressed: _controller.hasNext
                    ? () => setState(_controller.next)
                    : null,
              ),
            ),
          ],
        ),
        QuestButton(
          label: 'تسليم الامتحان',
          icon: Icons.check,
          primary: true,
          onPressed: _finish,
        ),
      ],
    );
  }

  Widget _result() {
    final breakdown = _controller.breakdown;
    return Column(
      children: [
        Companion(
          mood: _controller.stars > 0 ? Mood.cheer : Mood.think,
          size: 100,
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'النتيجة: ${_controller.score} من ${_questions.length}\n'
              'النجوم: ${_controller.stars} من 3',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Align(
          alignment: Alignment.centerRight,
          child: Text(
            'التقرير التفصيلي',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        for (final (i, q) in _questions.indexed)
          Card(
            child: ListTile(
              leading: Icon(
                breakdown[i] ? Icons.check_circle : Icons.cancel,
                color: breakdown[i] ? Colors.green : Colors.red,
              ),
              title: Text('${i + 1}) ${q.prompt}'),
              subtitle: Text(
                'إجابتك: ${_answerText(i)}\nالصواب: ${q.correctAnswer}'
                '${q.explanation == null ? '' : '\nالشرح: ${q.explanation}'}',
              ),
            ),
          ),
        const SizedBox(height: 12),
        QuestButton(
          label: 'إعادة الامتحان',
          icon: Icons.replay,
          onPressed: _start,
        ),
        QuestButton(
          label: 'رجوع',
          icon: Icons.home,
          primary: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  String _answerText(int index) {
    final chosen = _controller.answerFor(index);
    return chosen == null ? 'لم تُجب' : _questions[index].options[chosen];
  }
}
