import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  static final WeatherService instance = WeatherService._init();
  static const String _apiKey = '68a5a642a4b37576efcb6db4a958035f';
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  WeatherService._init();

  Future<Map<String, dynamic>?> getWeather(double lat, double lon) async {
    try {
      final url = Uri.parse('$_baseUrl/weather?lat=$lat&lon=$lon&appid=$_apiKey&units=metric&lang=fr');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> getForecast(double lat, double lon) async {
    try {
      final url = Uri.parse('$_baseUrl/forecast?lat=$lat&lon=$lon&appid=$_apiKey&units=metric&lang=fr');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  bool hasWeatherAlert(Map<String, dynamic> weather) {
    final main = weather['weather'] as List?;
    if (main == null || main.isEmpty) return false;
    final id = main[0]['id'] as int?;
    if (id == null) return false;
    // Thunderstorm (2xx), Drizzle (3xx), Extreme (9xx)
    return id >= 200 && id < 400 || id >= 900;
  }

  String? getWeatherAlertMessage(Map<String, dynamic> data) {
    if (!hasWeatherAlert(data)) return null;
    final weather = (data['weather'] as List).first;
    final description = weather['description'] as String? ?? 'Conditions météo dangereuses';
    return 'Alerte météo: $description';
  }
}
