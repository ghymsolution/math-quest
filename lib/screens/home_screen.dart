import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../core/theme.dart';
import '../widgets/quest_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void open(String route) => Navigator.of(context).pushNamed(route);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 36),
                decoration: const BoxDecoration(
                  color: AppColors.lagoon,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(120),
                    bottom: Radius.circular(24),
                  ),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.sailing, size: 72, color: AppColors.sea),
                    Text(
                      'Math Quest',
                      textDirection: TextDirection.ltr,
                      style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900),
                    ),
                    Text('مغامرة الرياضيات', style: TextStyle(fontSize: 20)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              QuestButton(
                label: 'ابدأ',
                icon: Icons.play_arrow,
                onPressed: () => open(Routes.levels),
              ),
              // يتفعّل عند إضافة حفظ التقدم.
              const QuestButton(
                label: 'متابعة المغامرة',
                icon: Icons.bookmark,
                onPressed: null,
              ),
              const Text('لا يوجد تقدم محفوظ بعد'),
              const SizedBox(height: 16),
              QuestButton(
                label: 'ملف التلميذ',
                icon: Icons.person,
                onPressed: () => open(Routes.profile),
              ),
              QuestButton(
                label: 'الإعدادات',
                icon: Icons.settings,
                onPressed: () => open(Routes.settings),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
