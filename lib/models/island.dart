/// نموذج جزيرة في خريطة الجزر.
/// يكمّل نموذج [Island] الخاص بالدروس في `models/lesson.dart` دون تعديله.
class Island {
  const Island({
    required this.id,
    required this.title,
    required this.level,
    required this.unlocked,
  });

  final String id;
  final String title;
  final int level;
  final bool unlocked;

  Island copyWith({bool? unlocked}) => Island(
        id: id,
        title: title,
        level: level,
        unlocked: unlocked ?? this.unlocked,
      );

  /// الجزيرة الأولى مفتوحة، والجزيرة التجريبية مفتوحة،
  /// والبقية تُفتح بعد إتمام كل دروس الجزيرة السابقة.
  static bool isUnlocked({
    required bool isFirst,
    required bool preview,
    required bool previousComplete,
  }) =>
      isFirst || preview || previousComplete;
}
