import 'package:shared_preferences/shared_preferences.dart';

/// Persists the rider session (auth token, phone and language choice) so a
/// re-opened app resumes where the Captain left off instead of asking for the
/// language, mobile number and OTP again.
class SessionStore {
  SessionStore._();

  static const String _tokenKey = 'rider_auth_token';
  static const String _phoneKey = 'rider_phone';
  static const String _languageKey = 'app_language_code';

  static SharedPreferences? _prefs;

  /// Loads persisted values. Safe to call more than once.
  static Future<void> init() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
    } catch (_) {
      _prefs = null;
    }
  }

  static String? get token => _prefs?.getString(_tokenKey);

  static String? get phone => _prefs?.getString(_phoneKey);

  static String? get languageCode => _prefs?.getString(_languageKey);

  static bool get hasSession {
    final saved = token;
    return saved != null && saved.isNotEmpty;
  }

  static bool get hasSelectedLanguage {
    final saved = languageCode;
    return saved != null && saved.isNotEmpty;
  }

  static void saveSession({required String token, required String phone}) {
    _prefs?.setString(_tokenKey, token);
    _prefs?.setString(_phoneKey, phone);
  }

  static void saveLanguage(String code) {
    _prefs?.setString(_languageKey, code);
  }

  /// Clears the login session but keeps the selected language.
  static void clearSession() {
    _prefs?.remove(_tokenKey);
    _prefs?.remove(_phoneKey);
  }
}
