import 'dart:math';

import 'package:flutter/material.dart';

/// سؤال ضرب بسيط قبل العمليات الخاصة بالولي.
Future<bool> parentGate(BuildContext context) async {
  final a = 6 + Random().nextInt(4), b = 12 + Random().nextInt(8);
  var input = '';
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      scrollable: true,
      title: const Text('للولي فقط'),
      content: TextField(
        keyboardType: TextInputType.number,
        onChanged: (v) => input = v,
        decoration: InputDecoration(labelText: 'كم يساوي $a × $b ؟'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialog, int.tryParse(input) == a * b),
          child: const Text('تأكيد'),
        ),
      ],
    ),
  );
  return ok ?? false;
}
