/// MusiVibe - Music API Service
/// Fetches Malayalam music metadata from YouTube Data API v3
/// Actual audio streams are resolved at play time via youtube_explode_dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/song_model.dart';

enum MusicSource { youtube, jamendo }

class MusicApiService {
  static const String _youtubeBaseUrl = 'https://www.googleapis.com/youtube/v3';

  static const String _youtubeApiKey =
      '';

  final http.Client _client;

  MusicApiService({http.Client? client}) : _client = client ?? http.Client();

  // =========================================================================
  // PUBLIC API METHODS
  // =========================================================================

  /// Search for Malayalam songs
  Future<List<Song>> searchMalayalamSongs({
    required String query,
    MusicSource source = MusicSource.youtube,
    int limit = 20,
  }) async {
    try {
      return await _searchYoutube('$query malayalam', limit);
    } catch (e) {
      print('Error searching songs: $e');
      return [];
    }
  }

  /// Fetch Malayalam songs by category
  Future<List<Song>> getMalayalamByCategory({
    required String category,
    MusicSource source = MusicSource.youtube,
    int limit = 20,
  }) async {
    final categoryQueries = {
      'new_releases': 'new malayalam songs 2025',
      'evergreen': 'malayalam evergreen classic hits',
      'romantic': 'malayalam romantic songs',
      'devotional': 'malayalam devotional songs',
      'folk': 'malayalam nadanpattu folk songs',
      'indie': 'malayalam indie independent music',
      'film': 'malayalam film songs hits',
      'energetic': 'malayalam dance party songs',
    };

    final query = categoryQueries[category] ?? 'malayalam music';
    return await searchMalayalamSongs(query: query, limit: limit);
  }

  /// Get trending Malayalam tracks
  Future<List<Song>> getTrendingMalayalam({
    MusicSource source = MusicSource.youtube,
    int limit = 20,
  }) async {
    try {
      final url = Uri.parse(
        '$_youtubeBaseUrl/videos'
        '?part=snippet,contentDetails'
        '&chart=mostPopular'
        '&regionCode=IN'
        '&videoCategoryId=10'
        '&maxResults=$limit'
        '&key=$_youtubeApiKey',
      );

      final response = await _client.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List items = data['items'] ?? [];

        return items
            .map((item) => Song.fromYoutubeJson({...item, 'id': item['id']}))
            .where((s) => s.id.isNotEmpty)
            .take(limit)
            .toList();
      } else {
        print('YouTube trending error: ${response.statusCode}');
        return await searchMalayalamSongs(
            query: 'trending malayalam songs 2025', limit: limit);
      }
    } catch (e) {
      print('Error fetching trending: $e');
      return [];
    }
  }

  /// Get songs by specific artist
  Future<List<Song>> getSongsByArtist({
    required String artistName,
    MusicSource source = MusicSource.youtube,
    int limit = 20,
  }) async {
    return await searchMalayalamSongs(
      query: '$artistName malayalam songs',
      limit: limit,
    );
  }

  // =========================================================================
  // PRIVATE HELPERS
  // =========================================================================

  Future<List<Song>> _searchYoutube(String query, int limit) async {
    try {
      final encodedQuery = Uri.encodeComponent(query);
      final searchUrl = Uri.parse(
        '$_youtubeBaseUrl/search'
        '?part=snippet'
        '&q=$encodedQuery'
        '&type=video'
        '&videoCategoryId=10'
        '&maxResults=$limit'
        '&regionCode=IN'
        '&relevanceLanguage=ml'
        '&key=$_youtubeApiKey',
      );

      final response = await _client.get(searchUrl);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List items = data['items'] ?? [];

        final videoIds = items
            .map((item) => item['id']?['videoId']?.toString() ?? '')
            .where((id) => id.isNotEmpty)
            .join(',');

        Map<String, Map<String, dynamic>> detailsMap = {};
        if (videoIds.isNotEmpty) {
          detailsMap = await _fetchVideoDetails(videoIds);
        }

        return items
            .map((item) {
              final videoId = item['id']?['videoId']?.toString() ?? '';
              if (detailsMap.containsKey(videoId)) {
                return Song.fromYoutubeJson({
                  ...item,
                  'contentDetails': detailsMap[videoId]!['contentDetails'],
                });
              }
              return Song.fromYoutubeJson(item);
            })
            .where((s) => s.id.isNotEmpty)
            .toList();
      } else {
        print('YouTube search error: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('YouTube search error: $e');
      return [];
    }
  }

  Future<Map<String, Map<String, dynamic>>> _fetchVideoDetails(
      String videoIds) async {
    try {
      final url = Uri.parse(
        '$_youtubeBaseUrl/videos'
        '?part=contentDetails'
        '&id=$videoIds'
        '&key=$_youtubeApiKey',
      );

      final response = await _client.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List items = data['items'] ?? [];
        return {
          for (var item in items)
            item['id'].toString(): item as Map<String, dynamic>
        };
      }
    } catch (e) {
      print('Error fetching video details: $e');
    }
    return {};
  }

  void dispose() {
    _client.close();
  }
}
