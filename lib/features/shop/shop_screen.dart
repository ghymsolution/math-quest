import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/shop_items.dart';
import '../../services/progress_manager.dart';
import '../../services/rewards_service.dart';
import '../../widgets/adventure_background.dart';

/// متجر محلي: فتح الأصناف بالنقاط المجمّعة من الدروس والاختبارات.
class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final manager = ProgressScope.of(context);
    final rewards = RewardsService(manager);

    return Scaffold(
      appBar: AppBar(title: const Text('المتجر')),
      body: AdventureBackground(
        child: ListenableBuilder(
          listenable: manager,
          builder: (context, _) => SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.paid, color: AppColors.treasure),
                    title: const Text('نقاطك'),
                    trailing: Text(
                      '${rewards.points}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                for (final item in shopItems)
                  Card(
                    child: ListTile(
                      leading: Text(
                        item.emoji,
                        style: const TextStyle(fontSize: 32),
                      ),
                      title: Text(item.title),
                      subtitle: Text('الثمن: ${item.cost} نقطة'),
                      trailing: rewards.isUnlocked(item.id)
                          ? const Text('مفتوح ✓')
                          : FilledButton(
                              onPressed: rewards.points >= item.cost
                                  ? () => rewards.unlockItem(item.id)
                                  : null,
                              child: const Text('فتح'),
                            ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
