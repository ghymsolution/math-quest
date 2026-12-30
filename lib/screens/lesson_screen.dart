import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/lesson.dart';
import '../services/lesson_engine.dart';
import '../services/progress_manager.dart';
import '../widgets/adventure_background.dart';
import '../widgets/companion.dart';
import '../widgets/quest_button.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.island, required this.lesson});

  final String island;
  final Lesson lesson;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late LessonSession _session = LessonSession(widget.lesson);
  Outcome? _outcome;
  String _input = '';
  final List<String> _order = [];
  int _xp = 0, _coins = 0;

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
      ] else
        ..._inputs(q),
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

  List<Widget> _inputs(Question q) => switch (q.type) {
        QType.choice || QType.trueFalse => [
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                for (final o in q.options) _option(o, () => _answer(o)),
              ],
            ),
          ],
        QType.order => [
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
              onPressed: _order.length == q.options.length
                  ? () {
                      final value = _order.join(' ; ');
                      _order.clear();
                      _answer(value);
                    }
                  : null,
            ),
          ],
        QType.number => [
            Text(
              _input.isEmpty ? '؟' : _input,
              textDirection: TextDirection.ltr,
              style: const TextStyle(fontSize: 34),
            ),
            _keypad(),
            QuestButton(
              label: 'تحقّق',
              icon: Icons.check,
              onPressed: _input.isEmpty
                  ? null
                  : () {
                      final value = _input;
                      _input = '';
                      _answer(value);
                    },
            ),
          ],
      };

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

  List<Widget> _summary() => [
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
        QuestButton(
          label: 'إعادة الدرس',
          icon: Icons.replay,
          onPressed: () => setState(() {
            _session = LessonSession(widget.lesson);
            _clear();
          }),
        ),
        QuestButton(
          label: 'العودة إلى الخريطة',
          icon: Icons.map,
          primary: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ];
}
