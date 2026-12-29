import 'dart:async';

import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../core/theme.dart';
import '../widgets/companion.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 1), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(Routes.home);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final mood in Mood.values) {
      precacheImage(AssetImage(Companion.assetFor(mood)), context);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.sea,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Companion(mood: Mood.cheer, size: 140),
            Text(
              'Math Quest',
              textDirection: TextDirection.ltr,
              style: TextStyle(
                color: AppColors.treasure,
                fontSize: 44,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
