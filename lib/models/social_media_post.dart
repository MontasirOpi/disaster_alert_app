import 'package:flutter/foundation.dart';

enum SocialMediaPlatform {
  twitter,
  facebook,
  instagram,
  other,
}

class SocialMediaPost {
  final String id;
  final String content;
  final String author;
  final String authorHandle;
  final String? authorProfileImage;
  final SocialMediaPlatform platform;
  final DateTime timestamp;
  final int likeCount;
  final int retweetCount;
  final int replyCount;
  final List<String> hashtags;
  final String? location;
  final double? latitude;
  final double? longitude;
  final String? mediaUrl;
  final bool isVerified;
  final Map<String, dynamic>? additionalData;

  SocialMediaPost({
    required this.id,
    required this.content,
    required this.author,
    required this.authorHandle,
    this.authorProfileImage,
    required this.platform,
    required this.timestamp,
    this.likeCount = 0,
    this.retweetCount = 0,
    this.replyCount = 0,
    this.hashtags = const [],
    this.location,
    this.latitude,
    this.longitude,
    this.mediaUrl,
    this.isVerified = false,
    this.additionalData,
  });

  factory SocialMediaPost.fromJson(Map<String, dynamic> json) {
    return SocialMediaPost(
      id: json['id'] ?? '',
      content: json['content'] ?? '',
      author: json['author'] ?? '',
      authorHandle: json['authorHandle'] ?? '',
      authorProfileImage: json['authorProfileImage'],
      platform: SocialMediaPlatform.values.firstWhere(
        (e) => e.toString().split('.').last == json['platform'],
        orElse: () => SocialMediaPlatform.other,
      ),
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
      likeCount: json['likeCount'] ?? 0,
      retweetCount: json['retweetCount'] ?? 0,
      replyCount: json['replyCount'] ?? 0,
      hashtags: List<String>.from(json['hashtags'] ?? []),
      location: json['location'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      mediaUrl: json['mediaUrl'],
      isVerified: json['isVerified'] ?? false,
      additionalData: json['additionalData'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'author': author,
      'authorHandle': authorHandle,
      'authorProfileImage': authorProfileImage,
      'platform': platform.toString().split('.').last,
      'timestamp': timestamp.toIso8601String(),
      'likeCount': likeCount,
      'retweetCount': retweetCount,
      'replyCount': replyCount,
      'hashtags': hashtags,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'mediaUrl': mediaUrl,
      'isVerified': isVerified,
      'additionalData': additionalData,
    };
  }

  SocialMediaPost copyWith({
    String? id,
    String? content,
    String? author,
    String? authorHandle,
    String? authorProfileImage,
    SocialMediaPlatform? platform,
    DateTime? timestamp,
    int? likeCount,
    int? retweetCount,
    int? replyCount,
    List<String>? hashtags,
    String? location,
    double? latitude,
    double? longitude,
    String? mediaUrl,
    bool? isVerified,
    Map<String, dynamic>? additionalData,
  }) {
    return SocialMediaPost(
      id: id ?? this.id,
      content: content ?? this.content,
      author: author ?? this.author,
      authorHandle: authorHandle ?? this.authorHandle,
      authorProfileImage: authorProfileImage ?? this.authorProfileImage,
      platform: platform ?? this.platform,
      timestamp: timestamp ?? this.timestamp,
      likeCount: likeCount ?? this.likeCount,
      retweetCount: retweetCount ?? this.retweetCount,
      replyCount: replyCount ?? this.replyCount,
      hashtags: hashtags ?? this.hashtags,
      location: location ?? this.location,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      isVerified: isVerified ?? this.isVerified,
      additionalData: additionalData ?? this.additionalData,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SocialMediaPost && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'SocialMediaPost(id: $id, author: $author, platform: $platform)';
  }

  // Helper methods
  bool containsHashtag(String hashtag) {
    return hashtags.any((tag) => 
        tag.toLowerCase().contains(hashtag.toLowerCase().replaceAll('#', '')));
  }

  bool containsDisasterKeywords() {
    final disasterKeywords = [
      'flood', 'cyclone', 'hurricane', 'typhoon', 'earthquake',
      'tsunami', 'wildfire', 'landslide', 'emergency', 'disaster',
      'evacuation', 'warning', 'alert', 'shelter', 'rescue'
    ];
    
    final contentLower = content.toLowerCase();
    return disasterKeywords.any((keyword) => contentLower.contains(keyword));
  }

  int get totalEngagement => likeCount + retweetCount + replyCount;
  
  bool get isHighEngagement => totalEngagement > 100;
  bool get isRecent => DateTime.now().difference(timestamp).inHours < 24;
}
