/// MusiVibe - Song Model
/// Represents a single track with metadata and streaming information

import 'package:flutter/foundation.dart';

@immutable
class Song {
  final String id;
  final String title;
  final String artist;
  final String? album;
  final String thumbnailUrl;
  final String streamUrl;
  final Duration? duration;
  final String? genre;
  final int? releaseYear;
  final Map<String, dynamic>? metadata;

  const Song({
    required this.id,
    required this.title,
    required this.artist,
    this.album,
    required this.thumbnailUrl,
    required this.streamUrl,
    this.duration,
    this.genre,
    this.releaseYear,
    this.metadata,
  });

  /// Factory constructor to create Song from YouTube Data API v3 response
  /// YouTube doesn't give direct stream URLs — streamUrl stores the videoId
  /// Use youtube_explode_dart to get actual stream from videoId at play time
  factory Song.fromYoutubeJson(Map<String, dynamic> json) {
    final snippet = json['snippet'] as Map<String, dynamic>? ?? {};
    final id = json['id'];

    // id can be a string (from search) or object (from videos endpoint)
    String videoId = '';
    if (id is String) {
      videoId = id;
    } else if (id is Map) {
      videoId = id['videoId']?.toString() ?? '';
    }

    // Pick best available thumbnail
    final thumbnails = snippet['thumbnails'] as Map<String, dynamic>? ?? {};
    final thumbUrl = (thumbnails['high'] ??
                thumbnails['medium'] ??
                thumbnails['default'])?['url']
            ?.toString() ??
        '';

    // Parse duration from contentDetails if available (ISO 8601 format like PT3M45S)
    Duration? duration;
    final contentDetails = json['contentDetails'] as Map<String, dynamic>?;
    if (contentDetails != null) {
      duration =
          _parseIsoDuration(contentDetails['duration']?.toString() ?? '');
    }

    return Song(
      id: videoId,
      title: snippet['title']?.toString() ?? 'Unknown Title',
      artist: snippet['channelTitle']?.toString() ?? 'Unknown Artist',
      album: null,
      thumbnailUrl: thumbUrl,
      streamUrl: videoId, // resolved to real stream URL at play time
      duration: duration,
      genre: null,
      releaseYear: snippet['publishedAt'] != null
          ? DateTime.tryParse(snippet['publishedAt'])?.year
          : null,
      metadata: json,
    );
  }

  /// Parse ISO 8601 duration string (e.g., PT3M45S) into Duration
  static Duration? _parseIsoDuration(String iso) {
    if (iso.isEmpty) return null;
    final regex = RegExp(r'PT(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?');
    final match = regex.firstMatch(iso);
    if (match == null) return null;
    final hours = int.tryParse(match.group(1) ?? '0') ?? 0;
    final minutes = int.tryParse(match.group(2) ?? '0') ?? 0;
    final seconds = int.tryParse(match.group(3) ?? '0') ?? 0;
    return Duration(hours: hours, minutes: minutes, seconds: seconds);
  }

  /// Factory constructor to create Song from Jamendo API response (kept for fallback)
  factory Song.fromJamendoJson(Map<String, dynamic> json) {
    return Song(
      id: json['id']?.toString() ?? '',
      title: json['name'] ?? 'Unknown Title',
      artist: json['artist_name'] ?? 'Unknown Artist',
      album: json['album_name'],
      thumbnailUrl: json['album_image'] ?? json['image'] ?? '',
      streamUrl: json['audio'] ?? json['audiodownload'] ?? '',
      duration: json['duration'] != null
          ? Duration(seconds: int.tryParse(json['duration'].toString()) ?? 0)
          : null,
      genre: json['musicinfo']?['tags']?['genres']?.first,
      releaseYear: json['releasedate'] != null
          ? DateTime.tryParse(json['releasedate'])?.year
          : null,
      metadata: json,
    );
  }

  /// Factory constructor to create Song from Audiomack API response
  factory Song.fromAudiomackJson(Map<String, dynamic> json) {
    return Song(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? 'Unknown Title',
      artist: json['artist'] ?? 'Unknown Artist',
      album: json['album'],
      thumbnailUrl: json['image'] ?? json['thumbnail'] ?? '',
      streamUrl: json['url'] ?? json['stream_url'] ?? '',
      duration:
          json['duration'] != null ? Duration(seconds: json['duration']) : null,
      genre: json['genre'],
      releaseYear: json['year'],
      metadata: json,
    );
  }

  /// Convert Song to JSON for local storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'album': album,
      'thumbnailUrl': thumbnailUrl,
      'streamUrl': streamUrl,
      'duration': duration?.inSeconds,
      'genre': genre,
      'releaseYear': releaseYear,
      'metadata': metadata,
    };
  }

  /// Create Song from JSON (for local storage retrieval)
  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['id'],
      title: json['title'],
      artist: json['artist'],
      album: json['album'],
      thumbnailUrl: json['thumbnailUrl'],
      streamUrl: json['streamUrl'],
      duration:
          json['duration'] != null ? Duration(seconds: json['duration']) : null,
      genre: json['genre'],
      releaseYear: json['releaseYear'],
      metadata: json['metadata'],
    );
  }

  Song copyWith({
    String? id,
    String? title,
    String? artist,
    String? album,
    String? thumbnailUrl,
    String? streamUrl,
    Duration? duration,
    String? genre,
    int? releaseYear,
    Map<String, dynamic>? metadata,
  }) {
    return Song(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      streamUrl: streamUrl ?? this.streamUrl,
      duration: duration ?? this.duration,
      genre: genre ?? this.genre,
      releaseYear: releaseYear ?? this.releaseYear,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Song && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Song(id: $id, title: $title, artist: $artist)';
}
