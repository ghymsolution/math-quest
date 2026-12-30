import 'dart:math';

import '../data/shop_items.dart';
import 'progress_manager.dart';

/// يدير نقاط التلميذ وفتح أصناف المتجر عبر خدمة الحفظ الحالية
/// (الحقلان `coins` و`cosmetics` في [StudentProfile]).
class RewardsService {
  RewardsService([ProgressManager? progress])
      : _progress = progress ?? ProgressManager();

  final ProgressManager _progress;

  int get points => _progress.active.coins;

  void addPoints(int n) => _progress.update((p) {
        p.coins = max(0, p.coins + n);
      });

  bool isUnlocked(String id) => _progress.active.cosmetics.contains(id);

  /// يخصم ثمن الصنف ويفتحه، ويعيد false إن لم تتوفر نقاط كافية
  /// أو كان الصنف مجهولاً أو مفتوحاً من قبل.
  bool unlockItem(String id) {
    ShopItem? item;
    for (final candidate in shopItems) {
      if (candidate.id == id) {
        item = candidate;
        break;
      }
    }
    if (item == null) return false;
    final cost = item.cost;
    if (isUnlocked(id) || points < cost) return false;
    _progress.update((p) {
      p.coins -= cost;
      p.cosmetics.add(id);
    });
    return true;
  }
}
