import 'package:flutter/material.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'services/progress_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(MathQuestApp(progress: ProgressManager(prefs)));
}
