import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLocaleController extends ChangeNotifier {
  static const _preferenceKey = 'app_language';

  final SharedPreferences _preferences;
  Locale? _locale;

  AppLocaleController._(this._preferences, this._locale);

  Locale? get locale => _locale;

  static Future<AppLocaleController> load() async {
    final preferences = await SharedPreferences.getInstance();
    final languageCode = preferences.getString(_preferenceKey);
    return AppLocaleController._(
      preferences,
      languageCode == null ? null : Locale(languageCode),
    );
  }

  Future<void> setLanguageCode(String? languageCode) async {
    final nextLocale =
        languageCode == null ? null : Locale(languageCode);

    if (_locale?.languageCode == nextLocale?.languageCode) {
      return;
    }

    _locale = nextLocale;
    notifyListeners();

    if (languageCode == null) {
      await _preferences.remove(_preferenceKey);
    } else {
      await _preferences.setString(_preferenceKey, languageCode);
    }
  }
}
