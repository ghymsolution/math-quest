import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../widgets/adventure_background.dart';
import '../widgets/quest_button.dart';

class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen(
      {super.key, required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: AdventureBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(Icons.construction, size: 72, color: AppColors.sea),
                const SizedBox(height: 16),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(height: 24),
                QuestButton(
                  label: 'رجوع',
                  icon: Icons.arrow_back,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
