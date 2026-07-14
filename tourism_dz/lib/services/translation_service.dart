import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class TranslationService {
  static final TranslationService instance = TranslationService._init();
  static const String _apiKey = 'AIzaSyDRTqvdtyNcRWGZE29KLqJ8QU3CNmX-H34';

  String _currentLang = 'fr';
  final Map<String, Map<String, String>> _localCache = {};

  static const List<String> supportedLanguages = [
    'fr', 'ar', 'en', 'ber',  // French, Arabic, English, Tamazight
  ];

  static const Map<String, String> languageNames = {
    'fr': 'Français',
    'ar': 'العربية',
    'en': 'English',
    'ber': 'Tamazight',
  };

  TranslationService._init();

  String get currentLang => _currentLang;

  Future<void> setLanguage(String lang) async {
    _currentLang = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('preferred_language', lang);
  }

  Future<void> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLang = prefs.getString('preferred_language') ?? 'fr';
  }

  Future<String> translate(String text, {String? targetLang}) async {
    final target = targetLang ?? _currentLang;
    if (target == 'fr') return text;

    if (_localCache.containsKey(text) && _localCache[text]!.containsKey(target)) {
      return _localCache[text]![target]!;
    }

    try {
      final url = Uri.parse(
        'https://translation.googleapis.com/language/translate/v2'
        '?q=${Uri.encodeComponent(text)}'
        '&target=$target'
        '&source=fr'
        '&key=$_apiKey',
      );
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final translated = data['data']['translations'][0]['translatedText'] as String;
        _localCache.putIfAbsent(text, () => {})[target] = translated;
        return translated;
      }
    } catch (_) {}

    return text;
  }

  String translateStatic(String key) {
    return _translations[key]?[_currentLang] ?? key;
  }

  static const Map<String, Map<String, String>> _translations = {
    'Tourism Dz': {
      'fr': 'Tourism Dz',
      'ar': 'السياحة الجزائرية',
      'en': 'Tourism Dz',
      'ber': 'ⵜⵓⵔⵉⵣⵎ ⴷⵣ',
    },
    'Explorateur': {
      'fr': 'Explorateur',
      'ar': 'مستكشف',
      'en': 'Explorer',
      'ber': 'ⴰⵎⵙⴽⴰⵏ',
    },
    'Se connecter': {
      'fr': 'Se connecter',
      'ar': 'تسجيل الدخول',
      'en': 'Sign in',
      'ber': 'ⴽⵛⵎ',
    },
    'Créer un compte': {
      'fr': 'Créer un compte',
      'ar': 'إنشاء حساب',
      'en': 'Create account',
      'ber': 'ⵙⵏⴼⵍⵓⵍ ⴰⵎⵉⴹⴰⵏ',
    },
    'Accueil': {
      'fr': 'Accueil',
      'ar': 'الرئيسية',
      'en': 'Home',
      'ber': 'ⴰⵙⵏⵓⴱⴳ',
    },
    'Explorer': {
      'fr': 'Explorer',
      'ar': 'استكشاف',
      'en': 'Explore',
      'ber': 'ⵙⵏⵓⴼⵍⵓ',
    },
    'Guides': {
      'fr': 'Guides',
      'ar': 'مرشدون',
      'en': 'Guides',
      'ber': 'ⵉⵎⵓⵔⴰⵔ',
    },
    'Profil': {
      'fr': 'Profil',
      'ar': 'الملف الشخصي',
      'en': 'Profile',
      'ber': 'ⴰⴳⴷⵓⴷ',
    },
    'Déconnexion': {
      'fr': 'Déconnexion',
      'ar': 'تسجيل الخروج',
      'en': 'Logout',
      'ber': 'ⴼⴼⵖ',
    },
  };
}
