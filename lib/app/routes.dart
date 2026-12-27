import 'package:flutter/material.dart';

import '../screens/coming_soon_screen.dart';
import '../screens/home_screen.dart';
import '../screens/levels_screen.dart';
import '../screens/splash_screen.dart';

class Routes {
  static const splash = '/';
  static const home = '/home';
  static const levels = '/levels';
  static const map = '/map';
  static const profile = '/profile';
  static const settings = '/settings';

  static Map<String, WidgetBuilder> get table => {
        splash: (_) => const SplashScreen(),
        home: (_) => const HomeScreen(),
        levels: (_) => const LevelsScreen(),
        map: (_) => const ComingSoonScreen(
              title: 'خريطة العالم',
              message: 'خريطة الجزر قيد الإنشاء، وستصل في المرحلة الثالثة.',
            ),
        profile: (_) => const ComingSoonScreen(
              title: 'ملف التلميذ',
              message: 'سيُفتح ملفك الشخصي في مرحلة قادمة.',
            ),
        settings: (_) => const ComingSoonScreen(
              title: 'الإعدادات',
              message: 'الإعدادات غير جاهزة بعد.',
            ),
      };
}
