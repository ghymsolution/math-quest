import 'package:flutter/material.dart';

import '../data/quiz_questions.dart';
import '../features/concours/concours_screen.dart';
import '../features/daily/daily_challenge_screen.dart';
import '../features/map/island_map_screen.dart';
import '../features/parent/parent_corner_screen.dart';
import '../features/quiz/quiz_screen.dart';
import '../features/shop/shop_screen.dart';
import '../screens/home_screen.dart';
import '../screens/levels_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/world_map_screen.dart';

class Routes {
  static const splash = '/';
  static const home = '/home';
  static const levels = '/levels';
  static const map = '/map';
  static const profile = '/profile';
  static const settings = '/settings';
  static const islandMap = '/island-map';
  static const quiz = '/quiz';
  static const daily = '/daily';
  static const concours = '/concours';
  static const shop = '/shop';
  static const parent = '/parent';

  static Map<String, WidgetBuilder> get table => {
        splash: (_) => const SplashScreen(),
        home: (_) => const HomeScreen(),
        levels: (_) => const LevelsScreen(),
        map: (_) => const WorldMapScreen(),
        profile: (_) => const ProfileScreen(),
        settings: (_) => const SettingsScreen(),
        islandMap: (_) => const IslandMapScreen(),
        quiz: (_) => QuizScreen(questions: sampleQuiz),
        daily: (_) => const DailyChallengeScreen(),
        concours: (_) => const ConcoursScreen(),
        shop: (_) => const ShopScreen(),
        parent: (_) => const ParentCornerScreen(),
      };
}
