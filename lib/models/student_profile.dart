class StudentProfile {
  StudentProfile({required this.id, required this.name, this.avatar = '🦊'});

  final String id;
  String name;
  String avatar;
  String? lastIsland, lastLesson, lastActive, equipped;
  Map<String, int> stars = {}, bestScore = {};
  int xp = 0, coins = 0, streak = 0;
  Set<String> weakQuestions = {}, cosmetics = {}, dailyCompleted = {}, dailyAttempted = {};
  bool sound = true, haptics = true, reduceMotion = false;
  double fontScale = 1;

  /// نجوم الدروس فقط (بلا الاختبار السريع والكونكور).
  int get totalStars => stars.entries
      .where((e) => e.key != 'quiz' && e.key != 'concours')
      .fold(0, (a, e) => a + e.value);

  static DateTime _day(DateTime t) => DateTime.utc(t.year, t.month, t.day);

  /// يسجّل نشاطاً في يوم [now] ويحدّث سلسلة الأيام.
  void touchStreak(DateTime now) {
    final today = _day(now);
    final last = DateTime.tryParse(lastActive ?? '');
    final gap = last == null ? null : today.difference(last).inDays;
    if (gap == null || gap > 1) {
      streak = 1;
    } else if (gap == 1) {
      streak++;
    }
    lastActive = today.toIso8601String();
  }

  /// السلسلة كما تُعرض: صفر إن انقطعت.
  int currentStreak(DateTime now) {
    final last = DateTime.tryParse(lastActive ?? '');
    if (last == null || _day(now).difference(last).inDays > 1) return 0;
    return streak;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'avatar': avatar,
        'lastIsland': lastIsland,
        'lastLesson': lastLesson,
        'lastActive': lastActive,
        'equipped': equipped,
        'stars': stars,
        'bestScore': bestScore,
        'xp': xp,
        'coins': coins,
        'streak': streak,
        'weak': weakQuestions.toList(),
        'cosmetics': cosmetics.toList(),
        'dailyCompleted': dailyCompleted.toList(),
        'dailyAttempted': dailyAttempted.toList(),
        'sound': sound,
        'haptics': haptics,
        'reduceMotion': reduceMotion,
        'fontScale': fontScale,
      };

  factory StudentProfile.fromJson(Map<String, dynamic> j) {
    int intValue(String key, [int fallback = 0]) {
      final value = j[key];
      return value is num ? value.toInt() : fallback;
    }

    Map<String, int> intMap(String key) {
      final value = j[key];
      if (value is! Map) return {};
      return {
        for (final entry in value.entries)
          if (entry.key is String && entry.value is num)
            entry.key as String: (entry.value as num).toInt(),
      };
    }

    Set<String> stringSet(String key) {
      final value = j[key];
      if (value is! List) return {};
      return value.whereType<String>().toSet();
    }

    double fontScale = 1;
    final rawFontScale = j['fontScale'];
    if (rawFontScale is num) {
      fontScale = rawFontScale.toDouble().clamp(0.8, 1.6);
    }

    return StudentProfile(
      id: j['id'] is String ? j['id'] as String : '1',
      name: j['name'] is String ? j['name'] as String : 'تلميذ',
      avatar: j['avatar'] is String ? j['avatar'] as String : '🦊',
    )
      ..lastIsland =
          j['lastIsland'] is String ? j['lastIsland'] as String : null
      ..lastLesson =
          j['lastLesson'] is String ? j['lastLesson'] as String : null
      ..lastActive =
          j['lastActive'] is String ? j['lastActive'] as String : null
      ..equipped = j['equipped'] is String ? j['equipped'] as String : null
      ..stars = intMap('stars')
      ..bestScore = intMap('bestScore')
      ..xp = intValue('xp')
      ..coins = intValue('coins')
      ..streak = intValue('streak')
      ..weakQuestions = stringSet('weak')
      ..cosmetics = stringSet('cosmetics')
      ..dailyCompleted = stringSet('dailyCompleted')
      ..dailyAttempted = stringSet('dailyAttempted')
      ..sound = j['sound'] is bool ? j['sound'] as bool : true
      ..haptics = j['haptics'] is bool ? j['haptics'] as bool : true
      ..reduceMotion =
          j['reduceMotion'] is bool ? j['reduceMotion'] as bool : false
      ..fontScale = fontScale;
  }
}