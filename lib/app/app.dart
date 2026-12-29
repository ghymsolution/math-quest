import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/theme.dart';
import '../services/progress_manager.dart';
import 'routes.dart';

class MathQuestApp extends StatefulWidget {
  const MathQuestApp({super.key, this.progress});

  final ProgressManager? progress;

  @override
  State<MathQuestApp> createState() => _MathQuestAppState();
}

class _MathQuestAppState extends State<MathQuestApp> {
  late final ProgressManager _progress = widget.progress ?? ProgressManager();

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
      builder: (context, child) => ProgressScope(
        manager: _progress,
        child: ListenableBuilder(
          listenable: _progress,
          builder: (context, _) {
            final media = MediaQuery.of(context);
            final p = _progress.active;
            return MediaQuery(
              data: media.copyWith(
                disableAnimations: media.disableAnimations || p.reduceMotion,
                textScaler: TextScaler.linear(
                  media.textScaler.scale(1) * p.fontScale,
                ),
              ),
              child: child!,
            );
          },
        ),
      ),
    );
  }
}
