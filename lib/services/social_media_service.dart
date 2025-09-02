import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:disaster_alert_app/models/social_media_post.dart';

class SocialMediaService {
  static const String _twitterApiBaseUrl =
      'https://api.twitter.com/2/tweets/search/recent';
  static const String _mockApiUrl = 'https://api.mockapi.io/social-posts';

  // Mock social media posts for development/testing
  static final List<SocialMediaPost> _mockPosts = [
    SocialMediaPost(
      id: '1',
      content:
          'Heavy rainfall causing flooding in Dhaka. Stay safe everyone! #floodBD #DhakaFlood #StaySafe',
      author: 'Weather Alert BD',
      authorHandle: '@WeatherAlertBD',
      authorProfileImage: 'https://via.placeholder.com/50',
      platform: SocialMediaPlatform.twitter,
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      likeCount: 45,
      retweetCount: 23,
      replyCount: 8,
      hashtags: ['#floodBD', '#DhakaFlood', '#StaySafe'],
      location: 'Dhaka, Bangladesh',
      latitude: 23.8103,
      longitude: 90.4125,
      isVerified: true,
    ),
    SocialMediaPost(
      id: '2',
      content:
          'Cyclone warning issued for coastal areas. Prepare emergency kits and follow evacuation orders. #CycloneMocha #CycloneWarning #EmergencyPrep',
      author: 'Disaster Management BD',
      authorHandle: '@DisasterMgmtBD',
      authorProfileImage: 'https://via.placeholder.com/50',
      platform: SocialMediaPlatform.twitter,
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      likeCount: 89,
      retweetCount: 156,
      replyCount: 34,
      hashtags: ['#CycloneMocha', '#CycloneWarning', '#EmergencyPrep'],
      location: 'Chittagong, Bangladesh',
      latitude: 22.3419,
      longitude: 91.8132,
      isVerified: true,
    ),
    SocialMediaPost(
      id: '3',
      content:
          'Water levels rising rapidly in Old Dhaka. Avoid low-lying areas and move to higher ground if possible. #floodBD #OldDhaka #FloodWarning',
      author: 'Dhaka City Updates',
      authorHandle: '@DhakaCityUpdates',
      authorProfileImage: 'https://via.placeholder.com/50',
      platform: SocialMediaPlatform.twitter,
      timestamp: DateTime.now().subtract(const Duration(hours: 4)),
      likeCount: 67,
      retweetCount: 89,
      replyCount: 23,
      hashtags: ['#floodBD', '#OldDhaka', '#FloodWarning'],
      location: 'Old Dhaka, Bangladesh',
      latitude: 23.7099,
      longitude: 90.4071,
      isVerified: false,
    ),
    SocialMediaPost(
      id: '4',
      content:
          'Emergency shelters open in Cox\'s Bazar. If you need assistance, contact local authorities. #CycloneMocha #CoxsBazar #EmergencyShelter',
      author: 'Red Crescent BD',
      authorHandle: '@RedCrescentBD',
      authorProfileImage: 'https://via.placeholder.com/50',
      platform: SocialMediaPlatform.twitter,
      timestamp: DateTime.now().subtract(const Duration(hours: 6)),
      likeCount: 234,
      retweetCount: 445,
      replyCount: 67,
      hashtags: ['#CycloneMocha', '#CoxsBazar', '#EmergencyShelter'],
      location: 'Cox\'s Bazar, Bangladesh',
      latitude: 21.4272,
      longitude: 92.0058,
      isVerified: true,
    ),
  ];

  Future<List<SocialMediaPost>> fetchPosts(List<String> hashtags) async {
    try {
      // Try to fetch from real APIs first
      final posts = await _fetchFromTwitter(hashtags);
      if (posts.isNotEmpty) {
        return posts;
      }

      // Fallback to mock data for development
      return _filterMockPostsByHashtags(hashtags);
    } catch (e) {
      // Return filtered mock data if APIs fail
      return _filterMockPostsByHashtags(hashtags);
    }
  }

  Future<List<SocialMediaPost>> _fetchFromTwitter(List<String> hashtags) async {
    try {
      // This would use Twitter API v2 to search for tweets
      // For now, return empty list as we don't have API keys
      return [];
    } catch (e) {
      return [];
    }
  }

  List<SocialMediaPost> _filterMockPostsByHashtags(List<String> hashtags) {
    return _mockPosts.where((post) {
      return hashtags.any((hashtag) => post.containsHashtag(hashtag));
    }).toList();
  }

  Future<List<SocialMediaPost>> fetchPostsByLocation(
      double latitude, double longitude, double radiusKm) async {
    try {
      final allPosts = await fetchPosts(['#floodBD', '#CycloneMocha']);

      return allPosts.where((post) {
        if (post.latitude == null || post.longitude == null) {
          // If no coordinates, include based on location text
          return post.location?.toLowerCase().contains('bangladesh') == true ||
              post.location?.toLowerCase().contains('dhaka') == true ||
              post.location?.toLowerCase().contains('chittagong') == true;
        }

        final distance = _calculateDistance(
            latitude, longitude, post.latitude!, post.longitude!);
        return distance <= radiusKm;
      }).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<SocialMediaPost>> fetchPostsByPlatform(
      SocialMediaPlatform platform) async {
    try {
      final allPosts = await fetchPosts(['#floodBD', '#CycloneMocha']);
      return allPosts.where((post) => post.platform == platform).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<SocialMediaPost>> fetchRecentPosts(int hours) async {
    try {
      final allPosts = await fetchPosts(['#floodBD', '#CycloneMocha']);
      final cutoffTime = DateTime.now().subtract(Duration(hours: hours));

      return allPosts
          .where((post) => post.timestamp.isAfter(cutoffTime))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<SocialMediaPost>> fetchHighEngagementPosts() async {
    try {
      final allPosts = await fetchPosts(['#floodBD', '#CycloneMocha']);
      return allPosts.where((post) => post.isHighEngagement).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<SocialMediaPost>> searchPosts(String query) async {
    try {
      final allPosts = await fetchPosts(['#floodBD', '#CycloneMocha']);

      return allPosts.where((post) {
        final searchQuery = query.toLowerCase();
        return post.content.toLowerCase().contains(searchQuery) ||
            post.author.toLowerCase().contains(searchQuery) ||
            (post.location?.toLowerCase().contains(searchQuery) == true) ||
            post.hashtags.any((tag) => tag.toLowerCase().contains(searchQuery));
      }).toList();
    } catch (e) {
      return [];
    }
  }

  // Helper method to analyze sentiment and extract disaster-related information
  Map<String, dynamic> analyzePost(SocialMediaPost post) {
    final analysis = <String, dynamic>{
      'isDisasterRelated': post.containsDisasterKeywords(),
      'urgency': _calculateUrgency(post),
      'credibility': _calculateCredibility(post),
      'locationAccuracy': _calculateLocationAccuracy(post),
    };

    return analysis;
  }

  int _calculateUrgency(SocialMediaPost post) {
    int urgency = 1; // Low urgency by default

    // Check for urgent keywords
    final urgentKeywords = [
      'emergency',
      'urgent',
      'immediate',
      'now',
      'warning',
      'alert'
    ];
    final content = post.content.toLowerCase();

    for (final keyword in urgentKeywords) {
      if (content.contains(keyword)) {
        urgency += 2;
      }
    }

    // Check engagement (high engagement might indicate urgency)
    if (post.isHighEngagement) {
      urgency += 1;
    }

    // Check if post is recent
    if (post.isRecent) {
      urgency += 1;
    }

    return urgency.clamp(1, 5); // Scale 1-5
  }

  int _calculateCredibility(SocialMediaPost post) {
    int credibility = 3; // Medium credibility by default

    // Verified accounts get higher credibility
    if (post.isVerified) {
      credibility += 2;
    }

    // Official accounts get higher credibility
    final officialAccounts = [
      'weatheralertbd',
      'disastermgmtbd',
      'redcrescentbd'
    ];
    if (officialAccounts
        .any((account) => post.authorHandle.toLowerCase().contains(account))) {
      credibility += 2;
    }

    // High engagement might indicate credibility
    if (post.isHighEngagement) {
      credibility += 1;
    }

    return credibility.clamp(1, 5); // Scale 1-5
  }

  int _calculateLocationAccuracy(SocialMediaPost post) {
    if (post.latitude != null && post.longitude != null) {
      return 5; // High accuracy with coordinates
    } else if ((post.location?.isNotEmpty == true) &&
        post.location != 'Unknown Location') {
      return 3; // Medium accuracy with location name
    } else {
      return 1; // Low accuracy
    }
  }

  double _calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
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
