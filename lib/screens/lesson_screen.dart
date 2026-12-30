import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/island_map.dart';
import '../data/islands.dart';
import '../models/lesson.dart';
import '../models/student_profile.dart';
import '../services/lesson_engine.dart';
import '../services/progress_manager.dart';
import '../widgets/adventure_background.dart';
import '../widgets/companion.dart';
import '../widgets/quest_button.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({
    super.key,
    required this.island,
    required this.lesson,
  });

  final String island;
  final Lesson lesson;

  /// Less number of stars to advance to the next lesson.
  static const starsToAdvance = 1;

  /// Next lesson if the student earned required stars and the next lesson is open, otherwise null.
  static ({String island, Lesson lesson})? nextAfter(
    String islandId,
    String lessonId,
    int stars,
    StudentProfile profile,
  ) {
    if (stars < starsToAdvance) return null;
    var i = islands.indexWhere((x) => x.id == islandId);
    if (i < 0) return null;
    final j = islands[i].lessons.indexWhere((l) => l.id == lessonId);
    if (j < 0) return null;
    if (j + 1 < islands[i].lessons.length) {
      return (island: islandId, lesson: islands[i].lessons[j + 1]);
    }
    for (i++; i < islands.length; i++) {
      if (islands[i].lessons.isEmpty) continue;
      if (!isIslandOpen(i, profile)) return null;
      return (island: islands[i].id, lesson: islands[i].lessons.first);
    }
    return null;
  }

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late LessonSession _session = LessonSession(widget.lesson);
  Outcome? _outcome;
  String _input = '';
  final List<String> _order = [];
  int _xp = 0, _coins = 0;

  /// ترتيب خيارات كل سؤال اختيار، يُخلط مرة واحدة في كل محاولة.
  final Map<String, List<String>> _shuffled = {};

  List<String> _choices(Question q) => q.type == QType.choice
      ? _shuffled.putIfAbsent(q.id, () => [...q.options]..shuffle())
      : q.options;

  void _answer(String value) {
    if (ProgressScope.maybeOf(context)?.active.haptics ?? false) {
      HapticFeedback.lightImpact();
    }
    setState(() => _outcome = _session.submit(value));
  }

  void _clear() {
    _outcome = null;
    _input = '';
    _order.clear();
  }

  void _next() {
    setState(() {
      _session.next();
      _clear();
    });
    if (!_session.finished) return;
    final manager = ProgressScope.of(context);
    final xp = manager.active.xp, coins = manager.active.coins;
    manager.recordLesson(
      island: widget.island,
      lesson: widget.lesson.id,
      score: _session.points,
      stars: _session.stars,
      missed: _session.missed,
      solved: _session.solved,
    );
    setState(() {
      _xp = manager.active.xp - xp;
      _coins = manager.active.coins - coins;
    });
  }

  void _openNext(String island, Lesson lesson) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => LessonScreen(island: island, lesson: lesson),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.lesson.title)),
      body: AdventureBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            key: ValueKey(_session.index),
            padding: const EdgeInsets.all(20),
            child: Column(
              children: _session.finished ? _summary() : _question(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _bubble(String text) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20),
          ),
        ),
      );

  List<Widget> _question() {
    final q = _session.current;
    final answered = _outcome == Outcome.correct || _outcome == Outcome.wrong;
    return [
      LinearProgressIndicator(
        value: _session.index / widget.lesson.questions.length,
        minHeight: 10,
      ),
      Companion(
        size: 80,
        mood: switch (_outcome) {
          Outcome.correct => Mood.cheer,
          Outcome.hint => Mood.think,
          _ => Mood.happy,
        },
      ),
      _bubble(q.prompt),
      if (_outcome == Outcome.hint) _bubble('تلميح: ${q.hint}\nحاول مرة أخرى!'),
      if (answered) ...[
        _bubble(
          _outcome == Outcome.correct
              ? 'أحسنت! إجابة صحيحة.'
              : 'لا بأس، نتعلم معاً. تصحيح مشروح:',
        ),
        for (final (i, step) in q.steps.indexed) _bubble('${i + 1}) $step'),
        QuestButton(
          label: 'التالي',
          icon: Icons.arrow_forward,
          primary: true,
          onPressed: _next,
        ),
      ] else _inputs(q),
    ];
  }

  Widget _option(String text, VoidCallback? onPressed) => Padding(
        padding: const EdgeInsets.all(4),
        child: FilledButton.tonal(
          onPressed: onPressed,
          style: FilledButton.styleFrom(minimumSize: const Size(96, 60)),
          child: Text(
            text,
            textDirection: text.startsWith(RegExp(r'\d'))
                ? TextDirection.ltr
                : TextDirection.rtl,
            style: const TextStyle(fontSize: 22),
          ),
        ),
      );

  Widget _inputs(Question q) => switch (q.type) {
        QType.choice || QType.trueFalse => _choiceInputs(q),
        QType.order => _orderInputs(q),
        QType.number => _numberInputs(),
      };

  Widget _choiceInputs(Question q) => Wrap(
        alignment: WrapAlignment.center,
        children: [
          for (final o in _choices(q)) _option(o, () => _answer(o)),
        ],
      );

  Widget _orderInputs(Question q) => Column(
        children: [
          const Text('اضغط على الأعداد بالترتيب'),
          Text(
            _order.join(' ; '),
            textDirection: TextDirection.ltr,
            style: const TextStyle(fontSize: 26),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              for (final o in q.options)
                _option(
                  o,
                  _order.contains(o)
                      ? null
                      : () => setState(() => _order.add(o)),
                ),
            ],
          ),
          TextButton(
            onPressed: () => setState(_order.clear),
            child: const Text('مسح'),
          ),
          QuestButton(
            label: 'تحقّق',
            icon: Icons.check,
            primary: true,
            onPressed: _order.length == q.options.length
                ? () {
                    final value = _order.join(' ; ');
                    _order.clear();
                    _answer(value);
                  }
                : null,
          ),
        ],
      );

  Widget _numberInputs() => Column(
        children: [
          Text(
            _input.isEmpty ? '؟' : _input,
            textDirection: TextDirection.ltr,
            style: const TextStyle(fontSize: 34),
          ),
          _keypad(),
          QuestButton(
            label: 'تحقّق',
            icon: Icons.check,
            primary: true,
            onPressed: _input.isEmpty
                ? null
                : () {
                    final value = _input;
                    _input = '';
                    _answer(value);
                  },
          ),
        ],
      );

  Widget _keypad() => Directionality(
        textDirection: TextDirection.ltr,
        child: Wrap(
          alignment: WrapAlignment.center,
          children: [
            for (final key in '123456789,0⌫'.split(''))
              FractionallySizedBox(
                widthFactor: 1 / 3,
                child: _option(
                  key,
                  () => setState(() {
                    if (key == '⌫') {
                      if (_input.isNotEmpty) {
                        _input = _input.substring(0, _input.length - 1);
                      }
                    } else if (_input.length < 10 &&
                        !(key == ',' && _input.contains(','))) {
                      _input += key;
                    }
                  }),
                ),
              ),
          ],
        ),
      );

  List<Widget> _summary() {
    final next = LessonScreen.nextAfter(
      widget.island,
      widget.lesson.id,
      _session.stars,
      ProgressScope.of(context).active,
    );
    return [
      Companion(mood: _session.stars > 0 ? Mood.cheer : Mood.think),
      _bubble(
        _session.stars > 0
            ? 'رائع! أتممت الدرس.'
            : 'اقتربت! أعد المحاولة لتربح النجوم.',
      ),
      _bubble('النتيجة: ${_session.points} من '
          '${2 * widget.lesson.questions.length}\n'
          'النجوم: ${_session.stars} من 3\n'
          'خبرة: +$_xp   دنانير اللعبة: +$_coins'),
      if (next != null)
        QuestButton(
          label: 'الدرس الموالي: ${next.lesson.title}',
          icon: Icons.arrow_forward,
          primary: true,
          onPressed: () => _openNext(next.island, next.lesson),
        ),
      QuestButton(
        label: 'إعادة الدرس',
        icon: Icons.replay,
        onPressed: () => setState(() {
          _session = LessonSession(widget.lesson);
          _shuffled.clear();
          _clear();
        }),
      ),
      QuestButton(
        label: 'العودة إلى الخريطة',
        icon: Icons.map,
        primary: next == null,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ];
  }
}