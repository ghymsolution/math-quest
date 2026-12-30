import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/student_profile.dart';

/// يحفظ التقدم محلياً دون إنترنت. بدون [_prefs] يبقى في الذاكرة فقط.
class ProgressManager extends ChangeNotifier {
  ProgressManager([this._prefs]) {
    final raw = _prefs?.getString(_key);
    if (raw != null) {
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        profiles = [
          for (final p in data['profiles']) StudentProfile.fromJson(p),
        ];
        _activeId = data['active'];
      } catch (_) {
        // بيانات تالفة: نحتفظ بنسخة قبل البدء من جديد.
        _prefs?.setString('${_key}_backup', raw);
      }
    }
    if (profiles.isEmpty) profiles = [StudentProfile(id: '1', name: 'تلميذ')];
  }

  static const _key = 'math_quest_progress';
  final SharedPreferences? _prefs;
  List<StudentProfile> profiles = [];
  String _activeId = '1';

  static const _pinKey = 'math_quest_parent_pin';
  String? _pin;

  String get parentPin => _pin ?? _prefs?.getString(_pinKey) ?? '1234';

  Future<void> setParentPin(String pin) async {
    _pin = pin;
    await _prefs?.setString(_pinKey, pin);
  }

  StudentProfile get active => profiles.firstWhere(
        (p) => p.id == _activeId,
        orElse: () => profiles.first,
      );

  Future<void> _save() async {
    notifyListeners();
    await _prefs?.setString(
      _key,
      jsonEncode({
        'active': active.id,
        'profiles': [for (final p in profiles) p.toJson()],
      }),
    );
  }

  Future<void> addProfile(String name, String avatar) {
    final id = '${DateTime.now().microsecondsSinceEpoch}';
    profiles.add(StudentProfile(id: id, name: name, avatar: avatar));
    _activeId = id;
    return _save();
  }

  Future<void> switchTo(String id) {
    _activeId = id;
    return _save();
  }

  Future<void> update(void Function(StudentProfile p) change) {
    change(active);
    return _save();
  }

  Future<void> resetActive() {
    final old = active;
    profiles[profiles.indexOf(old)] =
        StudentProfile(id: old.id, name: old.name, avatar: old.avatar)
          ..sound = old.sound
          ..haptics = old.haptics
          ..reduceMotion = old.reduceMotion
          ..fontScale = old.fontScale;
    return _save();
  }

  Future<void> recordLesson({
    required String island,
    required String lesson,
    required int score,
    required int stars,
    Iterable<String> missed = const [],
    Iterable<String> solved = const [],
    DateTime? now,
  }) =>
      update((p) {
        final time = now ?? DateTime.now();
        final today = DateTime.utc(time.year, time.month, time.day);
        final last = DateTime.tryParse(p.lastActive ?? '');
        final gap = last == null ? null : today.difference(last).inDays;
        if (gap == null || gap > 1) {
          p.streak = 1;
        } else if (gap == 1) {
          p.streak++;
        }
        p.lastActive = today.toIso8601String();
        p.lastIsland = island;
        p.lastLesson = lesson;
        // النجوم والمكافآت تُحتسب للتحسّن فقط.
        final gained = max(0, stars.clamp(0, 3) - (p.stars[lesson] ?? 0));
        p.stars[lesson] = (p.stars[lesson] ?? 0) + gained;
        p.bestScore[lesson] = max(score, p.bestScore[lesson] ?? 0);
        p.xp += gained * 10;
        p.coins += gained * 5;
        p.weakQuestions
          ..addAll(missed)
          ..removeAll(solved);
      });
}

class ProgressScope extends InheritedNotifier<ProgressManager> {
  const ProgressScope({
    super.key,
    required ProgressManager manager,
    required super.child,
  }) : super(notifier: manager);

  static ProgressManager? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ProgressScope>()?.notifier;

  static ProgressManager of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ProgressScope>()!.notifier!;
}
