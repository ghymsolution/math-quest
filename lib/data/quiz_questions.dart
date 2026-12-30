import 'dart:math';

import '../models/quiz_question.dart';

/// بنك أسئلة محلي بالعربية (بلا أي اتصال بالشبكة).
/// يُستعمل للاختبار السريع وتحدي اليوم وامتحان الكونكور.
/// ترتيب الخيارات يُخلط مرة عند كل تشغيل للتطبيق.
final quizBank = <QuizQuestion>[
  for (final q in _rawBank) _shuffled(q, _random),
];

final _random = Random();

QuizQuestion _shuffled(QuizQuestion q, Random random) {
  final options = [...q.options]..shuffle(random);
  return QuizQuestion(
    id: q.id,
    prompt: q.prompt,
    options: options,
    correctIndex: options.indexOf(q.correctAnswer),
    explanation: q.explanation,
  );
}

const _rawBank = <QuizQuestion>[
  QuizQuestion(
    id: 'q1',
    prompt: 'احسب: \u206612,45 + 7,8\u2069',
    options: ['19,25', '20,25', '20,35'],
    correctIndex: 1,
    explanation: 'نكتب 7,80 ثم نجمع: \u206612,45 + 7,80 = 20,25\u2069',
  ),
  QuizQuestion(
    id: 'q2',
    prompt: 'كم مليماً في \u20662,350\u2069 ديناراً؟',
    options: ['235', '2350', '23500'],
    correctIndex: 1,
    explanation: 'نضرب في 1000: \u20662,350 × 1000 = 2350\u2069 مليم.',
  ),
  QuizQuestion(
    id: 'q3',
    prompt: 'ما هو أكبر عدد؟',
    options: ['7,09', '7,9', '7,19'],
    correctIndex: 1,
    explanation: '\u20667,9 = 7,90\u2069، وهو الأكبر.',
  ),
  QuizQuestion(
    id: 'q4',
    prompt: 'احسب: \u20663,5 × 10\u2069',
    options: ['0,35', '35', '350'],
    correctIndex: 1,
    explanation: 'عند الضرب في 10 ننقل الفاصلة رتبة إلى اليمين: 35.',
  ),
  QuizQuestion(
    id: 'q5',
    prompt: 'احسب: \u206684 ÷ 4\u2069',
    options: ['21', '24', '12'],
    correctIndex: 0,
    explanation:
        '\u206680 ÷ 4 = 20\u2069 و\u20664 ÷ 4 = 1\u2069، إذن الناتج 21.',
  ),
  QuizQuestion(
    id: 'q6',
    prompt: 'نصف العدد \u206618\u2069 هو:',
    options: ['8', '9', '36'],
    correctIndex: 1,
    explanation: 'الضرب في 0,5 يعطي النصف: \u206618 ÷ 2 = 9\u2069',
  ),
  QuizQuestion(
    id: 'q7',
    prompt: 'ما ناتج \u20661000 − 275\u2069؟',
    options: ['725', '735', '825'],
    correctIndex: 0,
    explanation: '\u20661000 − 200 = 800\u2069 ثم \u2066800 − 75 = 725\u2069',
  ),
  QuizQuestion(
    id: 'q8',
    prompt: 'محيط مربع طول ضلعه \u20666\u2069 سم هو:',
    options: ['12 سم', '24 سم', '36 سم'],
    correctIndex: 1,
    explanation: 'محيط المربع = 4 × الضلع = \u20664 × 6 = 24\u2069 سم.',
  ),
  QuizQuestion(
    id: 'q9',
    prompt: 'مساحة مستطيل طوله \u20668\u2069 سم وعرضه \u20663\u2069 سم هي:',
    options: ['11 سم²', '24 سم²', '22 سم²'],
    correctIndex: 1,
    explanation: 'المساحة = الطول × العرض = \u20668 × 3 = 24\u2069 سم².',
  ),
  QuizQuestion(
    id: 'q10',
    prompt: 'الكسر \u20661/2\u2069 يساوي بالعدد العشري:',
    options: ['0,2', '0,5', '0,25'],
    correctIndex: 1,
    explanation: 'نصف الواحد يساوي 5 أعشار، أي \u20660,5\u2069',
  ),
  QuizQuestion(
    id: 'q11',
    prompt:
        'ثمن القلم \u2066250\u2069 مليماً. كم ثمن \u20664\u2069 أقلام بالدينار؟',
    options: ['1,000', '0,750', '0,500'],
    correctIndex: 0,
    explanation: '\u20664 × 250 = 1000\u2069 مليم = \u20661,000\u2069 دينار.',
  ),
  QuizQuestion(
    id: 'q12',
    prompt: 'العدد الذي يلي \u20669999\u2069 مباشرة هو:',
    options: ['1000', '10000', '99910'],
    correctIndex: 1,
    explanation: '\u20669999 + 1 = 10000\u2069',
  ),
  QuizQuestion(
    id: 'q13',
    prompt: 'احسب الناتج: \u20663/4 + 1/4\u2069',
    options: ['1', '4/8', '2/4'],
    correctIndex: 0,
    explanation: 'نجمع البسطين لأن المقام موحّد: \u2066(3+1)/4 = 4/4 = 1\u2069',
  ),
  QuizQuestion(
    id: 'q14',
    prompt:
        'اشترى أحمد كتاباً بـ \u206612,500\u2069 ديناراً وكراساً بـ \u20663,200\u2069 ديناراً. دفع ورقة نقدية من فئة \u206620\u2069 ديناراً. كم يرجع له التاجر؟',
    options: ['3,300', '4,300', '4,500'],
    correctIndex: 1,
    explanation:
        'المجموع الكلي = \u206612,500 + 3,200 = 15,700\u2069 دينار. الباقي = \u206620 − 15,700 = 4,300\u2069 دينار.',
  ),
  QuizQuestion(
    id: 'q15',
    prompt:
        'مدة رحلة قطار انطلق على الساعة \u206608:15\u2069 ووصل على الساعة \u206611:45\u2069 هي:',
    options: ['ساعتان و30 دقيقة', '3 ساعات و30 دقيقة', '4 ساعات'],
    correctIndex: 1,
    explanation:
        'نطرح وقت الوصول من وقت الانطلاق: \u206611:45 − 08:15 = 3\u2069 ساعات و\u206630\u2069 دقيقة.',
  ),
];

/// اختبار تجريبي من ثلاثة أسئلة لتشغيل الحلقة الكاملة.
final sampleQuiz = quizBank.take(3).toList();
