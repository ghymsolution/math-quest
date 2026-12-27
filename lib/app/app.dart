import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/theme.dart';
import 'routes.dart';

class MathQuestApp extends StatelessWidget {
  const MathQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Math Quest',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      // اللغة العربية تفرض اتجاه RTL على كل الشاشات.
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routes: Routes.table,
    );
  }
}
