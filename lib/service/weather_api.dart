import 'package:http/http.dart' as http;
import 'package:demotodo/models/weather_model.dart';

class WeatherService {
  static const String _apiKey = 'a81031c933384ae299691247251405';
  static const String _baseUrl = 'http://api.weatherapi.com/v1/current.json';

  static Future<WeatherModel> fetchWeather(String location) async {
    final url = Uri.parse('$_baseUrl?key=$_apiKey&q=$location');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return weatherModelFromJson(response.body);
    } else {
      throw Exception('Failed to load weather data');
    }
  }
}
