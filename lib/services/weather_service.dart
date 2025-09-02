import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:disaster_alert_app/models/weather_data.dart';

class WeatherService {
  static const String _openWeatherMapApiKey = 'YOUR_API_KEY'; // Replace with actual API key
  static const String _openWeatherMapBaseUrl = 'https://api.openweathermap.org/data/2.5/weather';
  
  // Mock weather data for development/testing
  static final WeatherData _mockWeatherData = WeatherData(
    id: '1',
    latitude: 23.8103,
    longitude: 90.4125,
    location: 'Dhaka, Bangladesh',
    timestamp: DateTime.now(),
    temperature: 28.5,
    feelsLike: 32.0,
    humidity: 75,
    windSpeed: 15.2,
    windDirection: 'SE',
    pressure: 1013.25,
    visibility: 10.0,
    description: 'Partly cloudy with light rain',
    icon: '10d',
    precipitation: 2.5,
    uvIndex: 8.0,
  );

  Future<WeatherData> fetchWeatherData(double latitude, double longitude) async {
    try {
      // Try to fetch from OpenWeatherMap API first
      final weather = await _fetchFromOpenWeatherMap(latitude, longitude);
      if (weather != null) {
        return weather;
      }

      // Fallback to mock data for development
      return _mockWeatherData.copyWith(
        latitude: latitude,
        longitude: longitude,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      // Return mock data if API fails
      return _mockWeatherData.copyWith(
        latitude: latitude,
        longitude: longitude,
        timestamp: DateTime.now(),
      );
    }
  }

  Future<WeatherData?> _fetchFromOpenWeatherMap(double latitude, double longitude) async {
    try {
      final uri = Uri.parse('$_openWeatherMapBaseUrl?lat=$latitude&lon=$longitude&appid=$_openWeatherMapApiKey&units=metric');
      
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseOpenWeatherMapResponse(data, latitude, longitude);
      }
    } catch (e) {
      // API call failed
    }
    return null;
  }

  WeatherData? _parseOpenWeatherMapResponse(Map<String, dynamic> data, double latitude, double longitude) {
    try {
      final main = data['main'] ?? {};
      final weather = (data['weather'] as List?)?.first ?? {};
      final wind = data['wind'] ?? {};
      final rain = data['rain'] ?? {};
      final clouds = data['clouds'] ?? {};
      final sys = data['sys'] ?? {};
      
      final location = _getLocationName(data);
      
      return WeatherData(
        id: data['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
        latitude: latitude,
        longitude: longitude,
        location: location,
        timestamp: DateTime.now(),
        temperature: (main['temp'] ?? 0.0).toDouble(),
        feelsLike: (main['feels_like'] ?? 0.0).toDouble(),
        humidity: main['humidity'] ?? 0,
        windSpeed: (wind['speed'] ?? 0.0).toDouble(),
        windDirection: _getWindDirection(wind['deg']),
        pressure: (main['pressure'] ?? 0.0).toDouble(),
        visibility: (data['visibility'] ?? 10000.0).toDouble() / 1000.0, // Convert to km
        description: weather['description'] ?? 'Unknown',
        icon: weather['icon'] ?? '01d',
        precipitation: rain['1h']?.toDouble() ?? 0.0,
        uvIndex: null, // OpenWeatherMap doesn't provide UV index in free tier
        additionalData: {
          'clouds': clouds['all'],
          'sunrise': sys['sunrise'],
          'sunset': sys['sunset'],
          'country': sys['country'],
        },
      );
    } catch (e) {
      // Return null if parsing fails
      return null;
    }
  }

  String _getLocationName(Map<String, dynamic> data) {
    final name = data['name'] ?? '';
    final country = data['sys']?['country'] ?? '';
    
    if (name.isNotEmpty && country.isNotEmpty) {
      return '$name, $country';
    } else if (name.isNotEmpty) {
      return name;
    } else {
      return 'Unknown Location';
    }
  }

  String _getWindDirection(double? degrees) {
    if (degrees == null) return 'Unknown';
    
    const directions = ['N', 'NNE', 'NE', 'ENE', 'E', 'ESE', 'SE', 'SSE',
                       'S', 'SSW', 'SW', 'WSW', 'W', 'WNW', 'NW', 'NNW'];
    
    final index = ((degrees + 11.25) / 22.5).round() % 16;
    return directions[index];
  }

  Future<List<WeatherData>> fetchWeatherForecast(double latitude, double longitude) async {
    try {
      // This would fetch 5-day forecast from OpenWeatherMap
      // For now, return current weather data
      final currentWeather = await fetchWeatherData(latitude, longitude);
      return [currentWeather];
    } catch (e) {
      return [];
    }
  }

  Future<WeatherData?> fetchWeatherByCity(String cityName) async {
    try {
      // This would fetch weather by city name
      // For now, return mock data
      return _mockWeatherData.copyWith(
        location: cityName,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      return null;
    }
  }

  // Helper method to check if weather conditions indicate potential disasters
  bool isWeatherConditionDangerous(WeatherData weather) {
    return weather.isRaining && weather.precipitation! > 50.0 || // Heavy rain
           weather.isWindy && weather.windSpeed > 50.0 || // Strong winds
           weather.temperature > 40.0 || // Extreme heat
           weather.temperature < -10.0; // Extreme cold
  }

  // Get weather alerts based on current conditions
  List<String> getWeatherAlerts(WeatherData weather) {
    final alerts = <String>[];
    
    if (weather.isRaining && weather.precipitation! > 50.0) {
      alerts.add('Heavy rainfall warning - Risk of flooding');
    }
    
    if (weather.isWindy && weather.windSpeed > 50.0) {
      alerts.add('Strong wind warning - Secure loose objects');
    }
    
    if (weather.temperature > 40.0) {
      alerts.add('Extreme heat warning - Stay hydrated and avoid outdoor activities');
    }
    
    if (weather.temperature < -10.0) {
      alerts.add('Extreme cold warning - Dress warmly and limit outdoor exposure');
    }
    
    if (weather.humidity > 90) {
      alerts.add('High humidity - Increased risk of heat-related illnesses');
    }
    
    return alerts;
  }
}
