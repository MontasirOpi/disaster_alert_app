import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:disaster_alert_app/models/alert.dart';

class AlertService {
  static const String _gdacsBaseUrl = 'https://www.gdacs.org/xml/rss.xml';
  static const String _mockApiUrl = 'https://api.mockapi.io/disaster-alerts';
  
  // Mock data for development/testing
  static final List<Alert> _mockAlerts = [
    Alert(
      id: '1',
      title: 'Flood Warning - Dhaka Region',
      description: 'Heavy rainfall has caused flooding in the Dhaka region. Water levels are rising rapidly. Evacuation orders have been issued for low-lying areas.',
      type: AlertType.flood,
      severity: AlertSeverity.critical,
      latitude: 23.8103,
      longitude: 90.4125,
      location: 'Dhaka, Bangladesh',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      source: 'Bangladesh Meteorological Department',
    ),
    Alert(
      id: '2',
      title: 'Cyclone Alert - Bay of Bengal',
      description: 'Tropical cyclone forming in the Bay of Bengal. Expected to make landfall within 48 hours. Coastal areas should prepare for strong winds and heavy rainfall.',
      type: AlertType.cyclone,
      severity: AlertSeverity.warning,
      latitude: 22.0,
      longitude: 89.0,
      location: 'Bay of Bengal',
      timestamp: DateTime.now().subtract(const Duration(hours: 6)),
      source: 'India Meteorological Department',
    ),
    Alert(
      id: '3',
      title: 'Heavy Rainfall Warning',
      description: 'Heavy rainfall expected across northern Bangladesh. Risk of flash floods and landslides in hilly areas.',
      type: AlertType.flood,
      severity: AlertSeverity.warning,
      latitude: 24.0,
      longitude: 90.0,
      location: 'Northern Bangladesh',
      timestamp: DateTime.now().subtract(const Duration(hours: 12)),
      source: 'Bangladesh Meteorological Department',
    ),
  ];

  Future<List<Alert>> fetchDisasterAlerts() async {
    try {
      // Try to fetch from real APIs first
      final alerts = await _fetchFromGDACS();
      if (alerts.isNotEmpty) {
        return alerts;
      }

      // Fallback to mock data for development
      return _mockAlerts;
    } catch (e) {
      // Return mock data if all APIs fail
      return _mockAlerts;
    }
  }

  Future<List<Alert>> _fetchFromGDACS() async {
    try {
      final response = await http.get(Uri.parse(_gdacsBaseUrl))
          .timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        return _parseGDACSResponse(response.body);
      }
    } catch (e) {
      // GDACS API failed, return empty list
    }
    return [];
  }

  List<Alert> _parseGDACSResponse(String xmlResponse) {
    // This is a simplified parser for GDACS RSS feed
    // In a real implementation, you would use an XML parser
    final alerts = <Alert>[];
    
    try {
      // Basic XML parsing for RSS feed
      if (xmlResponse.contains('<item>')) {
        final items = xmlResponse.split('<item>');
        
        for (final item in items.skip(1)) {
          try {
            final title = _extractXmlValue(item, 'title');
            final description = _extractXmlValue(item, 'description');
            final pubDate = _extractXmlValue(item, 'pubDate');
            final link = _extractXmlValue(item, 'link');
            
            if (title.isNotEmpty && description.isNotEmpty) {
              final alert = _createAlertFromGDACS(
                title: title,
                description: description,
                pubDate: pubDate,
                link: link,
              );
              if (alert != null) {
                alerts.add(alert);
              }
            }
          } catch (e) {
            // Skip malformed items
            continue;
          }
        }
      }
    } catch (e) {
      // Parsing failed
    }
    
    return alerts;
  }

  String _extractXmlValue(String xml, String tag) {
    final startTag = '<$tag>';
    final endTag = '</$tag>';
    
    final startIndex = xml.indexOf(startTag);
    if (startIndex == -1) return '';
    
    final endIndex = xml.indexOf(endTag, startIndex);
    if (endIndex == -1) return '';
    
    return xml.substring(startIndex + startTag.length, endIndex).trim();
  }

  Alert? _createAlertFromGDACS({
    required String title,
    required String description,
    required String pubDate,
    required String link,
  }) {
    try {
      // Determine alert type from title/description
      AlertType type = AlertType.other;
      AlertSeverity severity = AlertSeverity.info;
      
      final lowerTitle = title.toLowerCase();
      final lowerDesc = description.toLowerCase();
      
      if (lowerTitle.contains('flood') || lowerDesc.contains('flood')) {
        type = AlertType.flood;
        severity = AlertSeverity.warning;
      } else if (lowerTitle.contains('cyclone') || lowerTitle.contains('hurricane') || 
                 lowerTitle.contains('typhoon')) {
        type = AlertType.cyclone;
        severity = AlertSeverity.critical;
      } else if (lowerTitle.contains('earthquake')) {
        type = AlertType.earthquake;
        severity = AlertSeverity.critical;
      } else if (lowerTitle.contains('tsunami')) {
        type = AlertType.tsunami;
        severity = AlertSeverity.critical;
      }
      
      // Extract location from title or description
      String location = 'Unknown Location';
      if (lowerTitle.contains('bangladesh') || lowerDesc.contains('bangladesh')) {
        location = 'Bangladesh';
      } else if (lowerTitle.contains('india') || lowerDesc.contains('india')) {
        location = 'India';
      }
      
      // Parse date
      DateTime timestamp;
      try {
        timestamp = DateTime.parse(pubDate);
      } catch (e) {
        timestamp = DateTime.now();
      }
      
      return Alert(
        id: link.isNotEmpty ? link.hashCode.toString() : DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        description: description,
        type: type,
        severity: severity,
        latitude: 0.0, // GDACS doesn't provide coordinates in RSS
        longitude: 0.0,
        location: location,
        timestamp: timestamp,
        source: 'GDACS',
        additionalData: {'link': link},
      );
    } catch (e) {
      return null;
    }
  }

  Future<List<Alert>> fetchAlertsByLocation(double latitude, double longitude, double radiusKm) async {
    final allAlerts = await fetchDisasterAlerts();
    
    return allAlerts.where((alert) {
      if (alert.latitude == 0.0 && alert.longitude == 0.0) {
        // If no coordinates, include based on location text
        return alert.location.toLowerCase().contains('bangladesh') ||
               alert.location.toLowerCase().contains('dhaka') ||
               alert.location.toLowerCase().contains('chittagong');
      }
      
      final distance = _calculateDistance(latitude, longitude, alert.latitude, alert.longitude);
      return distance <= radiusKm;
    }).toList();
  }

  Future<List<Alert>> fetchAlertsByType(AlertType type) async {
    final allAlerts = await fetchDisasterAlerts();
    return allAlerts.where((alert) => alert.type == type).toList();
  }

  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // Earth's radius in kilometers
    
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);
    
    final a = sin(dLat / 2) * sin(dLat / 2) +
        sin(lat1) * sin(lat2) * sin(dLon / 2) * sin(dLon / 2);
    
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return earthRadius * c;
  }
  
  double _degreesToRadians(double degrees) {
    return degrees * (3.14159265359 / 180);
  }
}
