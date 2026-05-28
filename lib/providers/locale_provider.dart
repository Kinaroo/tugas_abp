import 'package:flutter/material.dart';

import '../data/local/local_cache.dart';

class LocaleProvider extends ChangeNotifier {
  LocaleProvider(this._cache) {
    final code = _cache.readLocale();
    if (code != null) _locale = Locale(code);
  }

  final LocalCache _cache;
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    await _cache.writeLocale(locale.languageCode);
    notifyListeners();
  }

  Future<void> toggle() async {
    final next = _locale.languageCode == 'en'
        ? const Locale('id')
        : const Locale('en');
    await setLocale(next);
  }
}
