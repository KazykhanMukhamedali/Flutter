import 'package:flutter/foundation.dart';

import '../../core/env.dart';

import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this.prefs,
    this.darkMode,
    this.cityFilter, {
    this.apiHost = Env.host,
  });
  String apiHost;
  Future<void> setApiHost(String value) async {
    await prefs.setString('apiHost:${Env.name}:${Env.host}', value);
    apiHost = value;
    notifyListeners();
  }

  final SharedPreferencesAsync prefs;
  bool darkMode;
  String cityFilter;

  Future<void> setDarkMode(bool value) async {
    darkMode = value;
    notifyListeners();
    await prefs.setBool('darkMode', value);
  }

  Future<void> setCityFilter(String value) async {
    cityFilter = value;
    notifyListeners();
    await prefs.setString('cityFilter', value);
  }
}
