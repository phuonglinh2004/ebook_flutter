import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  bool isDarkMode = false;
  double fontSize = 18;
  int lastPage = 0;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode = prefs.getBool('isDarkMode') ?? false;
    fontSize = prefs.getDouble('fontSize') ?? 18;
    lastPage = prefs.getInt('lastPage') ?? 0;
  }

  Future<void> save({bool? isDarkMode, double? fontSize, int? lastPage}) async {
    final prefs = await SharedPreferences.getInstance();
    if (isDarkMode != null) await prefs.setBool('isDarkMode', isDarkMode);
    if (fontSize != null) await prefs.setDouble('fontSize', fontSize);
    if (lastPage != null) await prefs.setInt('lastPage', lastPage);
  }
}
