class StudentProfile {
  StudentProfile({required this.id, required this.name, this.avatar = '🦊'});

  final String id;
  String name;
  String avatar;
  String? lastIsland, lastLesson, lastActive, equipped;
  Map<String, int> stars = {}, bestScore = {};
  int xp = 0, coins = 0, streak = 0;
  Set<String> weakQuestions = {}, cosmetics = {}, dailyCompleted = {};
  bool sound = true, haptics = true, reduceMotion = false;
  double fontScale = 1;

  int get totalStars => stars.values.fold(0, (a, b) => a + b);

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
        'sound': sound,
        'haptics': haptics,
        'reduceMotion': reduceMotion,
        'fontScale': fontScale,
      };

  factory StudentProfile.fromJson(Map<String, dynamic> j) =>
      StudentProfile(id: j['id'], name: j['name'], avatar: j['avatar'])
        ..lastIsland = j['lastIsland']
        ..lastLesson = j['lastLesson']
        ..lastActive = j['lastActive']
        ..equipped = j['equipped']
        ..stars = Map<String, int>.from(j['stars'])
        ..bestScore = Map<String, int>.from(j['bestScore'])
        ..xp = j['xp']
        ..coins = j['coins']
        ..streak = j['streak']
        ..weakQuestions = Set<String>.from(j['weak'])
        ..cosmetics = Set<String>.from(j['cosmetics'] ?? [])
        ..dailyCompleted = Set<String>.from(j['dailyCompleted'] ?? [])
        ..sound = j['sound']
        ..haptics = j['haptics']
        ..reduceMotion = j['reduceMotion']
        ..fontScale = (j['fontScale'] as num).toDouble();
}
