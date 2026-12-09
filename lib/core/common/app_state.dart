import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppState extends ChangeNotifier {
  static const _keyOnboarding  = 'onboarding_done';
  static const _keyTheme       = 'theme_mode';
  static const _keyMergeCount  = 'merge_count_today';
  static const _keyMergeDate   = 'merge_date';
  static const _keyIsPro       = 'is_pro';

  bool _onboardingDone = false;
  ThemeMode _themeMode = ThemeMode.system;
  bool _isPro          = false;
  int _mergesToday     = 0;

  static const int freeMergesPerDay = 2;

  bool get onboardingDone => _onboardingDone;
  ThemeMode get themeMode => _themeMode;
  bool get isPro          => _isPro;
  int get mergesToday     => _mergesToday;
  bool get canMerge       => _isPro || _mergesToday < freeMergesPerDay;
  int get mergesRemaining => _isPro ? 999 : (freeMergesPerDay - _mergesToday).clamp(0, freeMergesPerDay);

  Future<void> init() async {
    final p = await SharedPreferences.getInstance();
    _onboardingDone = p.getBool(_keyOnboarding) ?? false;
    _isPro          = p.getBool(_keyIsPro) ?? false;
    _themeMode      = ThemeMode.values[p.getInt(_keyTheme) ?? 0];
    _resetDailyCountIfNeeded(p);
    notifyListeners();
  }

  void _resetDailyCountIfNeeded(SharedPreferences p) {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final saved = p.getString(_keyMergeDate) ?? '';
    if (saved != today) {
      _mergesToday = 0;
      p.setString(_keyMergeDate, today);
      p.setInt(_keyMergeCount, 0);
    } else {
      _mergesToday = p.getInt(_keyMergeCount) ?? 0;
    }
  }

  Future<void> recordMerge() async {
    _mergesToday++;
    final p = await SharedPreferences.getInstance();
    p.setInt(_keyMergeCount, _mergesToday);
    notifyListeners();
  }

  Future<void> setOnboardingDone() async {
    _onboardingDone = true;
    final p = await SharedPreferences.getInstance();
    p.setBool(_keyOnboarding, true);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final p = await SharedPreferences.getInstance();
    p.setInt(_keyTheme, mode.index);
    notifyListeners();
  }

  Future<void> grantPro({bool value = true}) async {
    _isPro = value;
    final p = await SharedPreferences.getInstance();
    p.setBool(_keyIsPro, value);
    notifyListeners();
  }
}
