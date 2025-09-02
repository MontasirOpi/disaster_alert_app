import 'package:flutter/foundation.dart';

enum AlertType {
  flood,
  cyclone,
  earthquake,
  wildfire,
  landslide,
  tsunami,
  other,
}

enum AlertSeverity {
  info,
  warning,
  critical,
}

class Alert {
  final String id;
  final String title;
  final String description;
  final AlertType type;
  final AlertSeverity severity;
  final double latitude;
  final double longitude;
  final String location;
  final DateTime timestamp;
  final DateTime? expiresAt;
  final String? source;
  final Map<String, dynamic>? additionalData;
  final bool isActive;

  Alert({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.severity,
    required this.latitude,
    required this.longitude,
    required this.location,
    required this.timestamp,
    this.expiresAt,
    this.source,
    this.additionalData,
    this.isActive = true,
  });

  factory Alert.fromJson(Map<String, dynamic> json) {
    return Alert(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      type: AlertType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => AlertType.other,
      ),
      severity: AlertSeverity.values.firstWhere(
        (e) => e.toString().split('.').last == json['severity'],
        orElse: () => AlertSeverity.info,
      ),
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      location: json['location'] ?? '',
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
      expiresAt: json['expiresAt'] != null 
          ? DateTime.parse(json['expiresAt']) 
          : null,
      source: json['source'],
      additionalData: json['additionalData'],
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'type': type.toString().split('.').last,
      'severity': severity.toString().split('.').last,
      'latitude': latitude,
      'longitude': longitude,
      'location': location,
      'timestamp': timestamp.toIso8601String(),
      'expiresAt': expiresAt?.toIso8601String(),
      'source': source,
      'additionalData': additionalData,
      'isActive': isActive,
    };
  }

  Alert copyWith({
    String? id,
    String? title,
    String? description,
    AlertType? type,
    AlertSeverity? severity,
    double? latitude,
    double? longitude,
    String? location,
    DateTime? timestamp,
    DateTime? expiresAt,
    String? source,
    Map<String, dynamic>? additionalData,
    bool? isActive,
  }) {
    return Alert(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      severity: severity ?? this.severity,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      location: location ?? this.location,
      timestamp: timestamp ?? this.timestamp,
      expiresAt: expiresAt ?? this.expiresAt,
      source: source ?? this.source,
      additionalData: additionalData ?? this.additionalData,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Alert && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Alert(id: $id, title: $title, type: $type, severity: $severity)';
  }
}
