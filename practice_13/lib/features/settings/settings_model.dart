import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(this.prefs, this.darkMode, this.cityFilter);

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
