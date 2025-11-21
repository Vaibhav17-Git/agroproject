import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  // Use OpenWeatherMap API (Free tier)
  // Sign up at: https://openweathermap.org/api
  static const String _apiKey = 'YOUR_API_KEY_HERE'; // Replace with your API key
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  // Get weather by city name
  Future<WeatherData?> getWeatherByCity(String city) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/weather?q=$city&appid=$_apiKey&units=metric',
      );
      
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherData.fromJson(data);
      } else {
        print('Error fetching weather: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error: $e');
      return null;
    }
  }

  // Get weather by coordinates (latitude, longitude)
  Future<WeatherData?> getWeatherByCoordinates(double lat, double lon) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/weather?lat=$lat&lon=$lon&appid=$_apiKey&units=metric',
      );
      
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherData.fromJson(data);
      } else {
        print('Error fetching weather: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error: $e');
      return null;
    }
  }

  // Get 5-day weather forecast
  Future<List<ForecastData>?> getWeatherForecast(String city) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/forecast?q=$city&appid=$_apiKey&units=metric',
      );
      
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List<ForecastData> forecasts = [];
        
        for (var item in data['list']) {
          forecasts.add(ForecastData.fromJson(item));
        }
        
        return forecasts;
      } else {
        print('Error fetching forecast: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error: $e');
      return null;
    }
  }

  // Get farming advice based on weather
  String getFarmingAdvice(WeatherData weather) {
    if (weather.temperature > 35) {
      return 'Very hot day. Water crops in early morning or evening. Avoid midday irrigation.';
    } else if (weather.temperature < 10) {
      return 'Cold weather. Protect sensitive crops from frost. Consider covering plants.';
    } else if (weather.description.toLowerCase().contains('rain')) {
      return 'Rain expected. Postpone pesticide spraying. Good for water conservation.';
    } else if (weather.description.toLowerCase().contains('clear') || 
               weather.description.toLowerCase().contains('sun')) {
      return 'Clear sunny day. Good time for spraying pesticides and fertilizers.';
    } else if (weather.humidity > 80) {
      return 'High humidity. Watch for fungal diseases. Ensure good air circulation.';
    } else if (weather.windSpeed > 15) {
      return 'Windy conditions. Avoid spraying operations. Secure greenhouse structures.';
    } else {
      return 'Moderate weather. Good conditions for regular farming activities.';
    }
  }
}

// Weather Data Model
class WeatherData {
  final String cityName;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final String description;
  final String icon;
  final int pressure;
  final double tempMin;
  final double tempMax;

  WeatherData({
    required this.cityName,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.description,
    required this.icon,
    required this.pressure,
    required this.tempMin,
    required this.tempMax,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      cityName: json['name'] ?? '',
      temperature: (json['main']['temp'] as num).toDouble(),
      feelsLike: (json['main']['feels_like'] as num).toDouble(),
      humidity: json['main']['humidity'] as int,
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      description: json['weather'][0]['description'] ?? '',
      icon: json['weather'][0]['icon'] ?? '',
      pressure: json['main']['pressure'] as int,
      tempMin: (json['main']['temp_min'] as num).toDouble(),
      tempMax: (json['main']['temp_max'] as num).toDouble(),
    );
  }

  String getWeatherEmoji() {
    if (description.toLowerCase().contains('rain')) return '🌧️';
    if (description.toLowerCase().contains('cloud')) return '☁️';
    if (description.toLowerCase().contains('clear')) return '☀️';
    if (description.toLowerCase().contains('snow')) return '❄️';
    if (description.toLowerCase().contains('thunder')) return '⛈️';
    if (description.toLowerCase().contains('mist') || 
        description.toLowerCase().contains('fog')) {
      return '🌫️';
    }
    return '🌤️';
  }
}

// Forecast Data Model
class ForecastData {
  final DateTime dateTime;
  final double temperature;
  final String description;
  final String icon;
  final int humidity;
  final double windSpeed;

  ForecastData({
    required this.dateTime,
    required this.temperature,
    required this.description,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
  });

  factory ForecastData.fromJson(Map<String, dynamic> json) {
    return ForecastData(
      dateTime: DateTime.parse(json['dt_txt']),
      temperature: (json['main']['temp'] as num).toDouble(),
      description: json['weather'][0]['description'] ?? '',
      icon: json['weather'][0]['icon'] ?? '',
      humidity: json['main']['humidity'] as int,
      windSpeed: (json['wind']['speed'] as num).toDouble(),
    );
  }
}