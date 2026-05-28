import 'package:flutter/material.dart';

import '../data/local/local_cache.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._cache) {
    final raw = _cache.readThemeMode();
    _mode = switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  final LocalCache _cache;
  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  Future<void> setMode(ThemeMode mode) async {
    _mode = mode;
    await _cache.writeThemeMode(mode.name);
    notifyListeners();
  }

  Future<void> toggle() async {
    final next = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setMode(next);
  }
}
