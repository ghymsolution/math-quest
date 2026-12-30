import 'package:flutter/material.dart';

import '../core/theme.dart';

/// زر كبير بحافة سفلية بارزة.
class QuestButton extends StatelessWidget {
  const QuestButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.primary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: onPressed,
          icon: Icon(icon),
          label: Text(label, textAlign: TextAlign.center),
          style: FilledButton.styleFrom(
            backgroundColor: isDisabled
                ? AppColors.disabledButton
                : (primary ? AppColors.treasure : AppColors.tealButton),
            foregroundColor: isDisabled
                ? AppColors.disabledText
                : (primary ? AppColors.ink : Colors.white),
            minimumSize: const Size.fromHeight(56),
            elevation: isDisabled ? 0 : 2,
            shadowColor: Colors.black26,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
