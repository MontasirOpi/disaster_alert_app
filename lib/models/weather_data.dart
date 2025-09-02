import 'package:flutter/foundation.dart';

class WeatherData {
  final String id;
  final double latitude;
  final double longitude;
  final String location;
  final DateTime timestamp;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final String windDirection;
  final double pressure;
  final double visibility;
  final String description;
  final String icon;
  final double? precipitation;
  final double? uvIndex;
  final Map<String, dynamic>? additionalData;

  WeatherData({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.location,
    required this.timestamp,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.windDirection,
    required this.pressure,
    required this.visibility,
    required this.description,
    required this.icon,
    this.precipitation,
    this.uvIndex,
    this.additionalData,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      id: json['id'] ?? '',
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      location: json['location'] ?? '',
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
      temperature: (json['temperature'] ?? 0.0).toDouble(),
      feelsLike: (json['feelsLike'] ?? 0.0).toDouble(),
      humidity: json['humidity'] ?? 0,
      windSpeed: (json['windSpeed'] ?? 0.0).toDouble(),
      windDirection: json['windDirection'] ?? '',
      pressure: (json['pressure'] ?? 0.0).toDouble(),
      visibility: (json['visibility'] ?? 0.0).toDouble(),
      description: json['description'] ?? '',
      icon: json['icon'] ?? '',
      precipitation: json['precipitation']?.toDouble(),
      uvIndex: json['uvIndex']?.toDouble(),
      additionalData: json['additionalData'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'latitude': latitude,
      'longitude': longitude,
      'location': location,
      'timestamp': timestamp.toIso8601String(),
      'temperature': temperature,
      'feelsLike': feelsLike,
      'humidity': humidity,
      'windSpeed': windSpeed,
      'windDirection': windDirection,
      'pressure': pressure,
      'visibility': visibility,
      'description': description,
      'icon': icon,
      'precipitation': precipitation,
      'uvIndex': uvIndex,
      'additionalData': additionalData,
    };
  }

  WeatherData copyWith({
    String? id,
    double? latitude,
    double? longitude,
    String? location,
    DateTime? timestamp,
    double? temperature,
    double? feelsLike,
    int? humidity,
    double? windSpeed,
    String? windDirection,
    double? pressure,
    double? visibility,
    String? description,
    String? icon,
    double? precipitation,
    double? uvIndex,
    Map<String, dynamic>? additionalData,
  }) {
    return WeatherData(
      id: id ?? this.id,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      location: location ?? this.location,
      timestamp: timestamp ?? this.timestamp,
      temperature: temperature ?? this.temperature,
      feelsLike: feelsLike ?? this.feelsLike,
      humidity: humidity ?? this.humidity,
      windSpeed: windSpeed ?? this.windSpeed,
      windDirection: windDirection ?? this.windDirection,
      pressure: pressure ?? this.pressure,
      visibility: visibility ?? this.visibility,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      precipitation: precipitation ?? this.precipitation,
      uvIndex: uvIndex ?? this.uvIndex,
      additionalData: additionalData ?? this.additionalData,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WeatherData && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'WeatherData(id: $id, location: $location, temperature: $temperature°C)';
  }

  // Helper methods
  bool get isRaining => precipitation != null && precipitation! > 0;
  bool get isWindy => windSpeed > 20.0; // Wind speed > 20 km/h
  bool get isHumid => humidity > 70;
  bool get isHot => temperature > 30.0;
  bool get isCold => temperature < 10.0;
}
