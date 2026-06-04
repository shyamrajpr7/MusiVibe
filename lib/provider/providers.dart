/// MusiVibe - State Management with Riverpod
/// Provides global access to music service and player state

import 'package:flutter/material.dart'; // 👈 ADDED
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/music_api_service.dart';
import '../models/song_model.dart';

// ============================================================================
// SERVICE PROVIDERS
// ============================================================================

/// Music API Service Provider (singleton)
final musicApiServiceProvider = Provider<MusicApiService>((ref) {
  final service = MusicApiService();
  ref.onDispose(() => service.dispose());
  return service;
});

// ============================================================================
// SEARCH PROVIDERS
// ============================================================================

/// Current search query state
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Selected music source — now defaults to YouTube
final musicSourceProvider =
    StateProvider<MusicSource>((ref) => MusicSource.youtube);

/// Search results provider
final searchResultsProvider = FutureProvider.family<List<Song>, String>(
  (ref, query) async {
    if (query.isEmpty) return [];
    final service = ref.watch(musicApiServiceProvider);
    final source = ref.watch(musicSourceProvider);
    return await service.searchMalayalamSongs(
      query: query,
      source: source,
      limit: 30,
    );
  },
);

// ============================================================================
// CATEGORY PROVIDERS
// ============================================================================

/// Trending Malayalam songs
final trendingMalayalamProvider = FutureProvider<List<Song>>((ref) async {
  final service = ref.watch(musicApiServiceProvider);
  final source = ref.watch(musicSourceProvider);
  return await service.getTrendingMalayalam(source: source, limit: 20);
});

/// New Releases
final newReleasesProvider = FutureProvider<List<Song>>((ref) async {
  final service = ref.watch(musicApiServiceProvider);
  final source = ref.watch(musicSourceProvider);
  return await service.getMalayalamByCategory(
      category: 'new_releases', source: source, limit: 20);
});

/// Evergreen Hits
final evergreenHitsProvider = FutureProvider<List<Song>>((ref) async {
  final service = ref.watch(musicApiServiceProvider);
  final source = ref.watch(musicSourceProvider);
  return await service.getMalayalamByCategory(
      category: 'evergreen', source: source, limit: 20);
});

/// Romantic Songs
final romanticSongsProvider = FutureProvider<List<Song>>((ref) async {
  final service = ref.watch(musicApiServiceProvider);
  final source = ref.watch(musicSourceProvider);
  return await service.getMalayalamByCategory(
      category: 'romantic', source: source, limit: 20);
});

/// Indie/Independent Music
final indieSongsProvider = FutureProvider<List<Song>>((ref) async {
  final service = ref.watch(musicApiServiceProvider);
  final source = ref.watch(musicSourceProvider);
  return await service.getMalayalamByCategory(
      category: 'indie', source: source, limit: 20);
});

// ============================================================================
// PLAYBACK STATE PROVIDERS
// ============================================================================

/// Currently playing song
final currentSongProvider = StateProvider<Song?>((ref) => null);

/// Current playlist/queue
final playlistProvider = StateProvider<List<Song>>((ref) => []);

/// Current song index in playlist
final currentIndexProvider = StateProvider<int>((ref) => 0);

/// Playback state (playing/paused)
final isPlayingProvider = StateProvider<bool>((ref) => false);

/// Shuffle mode
final shuffleModeProvider = StateProvider<bool>((ref) => false);

/// Repeat mode
enum RepeatMode { none, one, all }

final repeatModeProvider = StateProvider<RepeatMode>((ref) => RepeatMode.none);

/// Current playback position
final playbackPositionProvider =
    StateProvider<Duration>((ref) => Duration.zero);

/// Total duration of current song
final playbackDurationProvider =
    StateProvider<Duration>((ref) => Duration.zero);

// ============================================================================
// FAVORITES & HISTORY PROVIDERS
// ============================================================================

final favoriteSongsProvider =
    StateNotifierProvider<FavoriteSongsNotifier, List<Song>>(
  (ref) => FavoriteSongsNotifier(),
);

class FavoriteSongsNotifier extends StateNotifier<List<Song>> {
  FavoriteSongsNotifier() : super([]);

  void addFavorite(Song song) {
    if (!state.any((s) => s.id == song.id)) {
      state = [...state, song];
    }
  }

  void removeFavorite(String songId) {
    state = state.where((song) => song.id != songId).toList();
  }

  bool isFavorite(String songId) {
    return state.any((song) => song.id == songId);
  }

  void toggleFavorite(Song song) {
    if (isFavorite(song.id)) {
      removeFavorite(song.id);
    } else {
      addFavorite(song);
    }
  }
}

final recentlyPlayedProvider =
    StateNotifierProvider<RecentlyPlayedNotifier, List<Song>>(
  (ref) => RecentlyPlayedNotifier(),
);

class RecentlyPlayedNotifier extends StateNotifier<List<Song>> {
  RecentlyPlayedNotifier() : super([]);
  static const int maxRecentSongs = 50;

  void addToRecent(Song song) {
    state = state.where((s) => s.id != song.id).toList();
    state = [song, ...state];
    if (state.length > maxRecentSongs) {
      state = state.sublist(0, maxRecentSongs);
    }
  }

  void clearHistory() {}
}

// ============================================================================
// UI STATE PROVIDERS
// ============================================================================

final currentTabProvider = StateProvider<int>((ref) => 0);
final showMiniPlayerProvider = StateProvider<bool>((ref) => false);
final albumColorPaletteProvider =
    StateProvider<Map<String, int>?>((ref) => null);

// ============================================================================
// COMPUTED PROVIDERS
// ============================================================================

final isCurrentSongFavoriteProvider = Provider<bool>((ref) {
  final currentSong = ref.watch(currentSongProvider);
  final favorites = ref.watch(favoriteSongsProvider.notifier);
  if (currentSong == null) return false;
  return favorites.isFavorite(currentSong.id);
});

final playbackProgressProvider = Provider<double>((ref) {
  final position = ref.watch(playbackPositionProvider);
  final duration = ref.watch(playbackDurationProvider);
  if (duration.inMilliseconds == 0) return 0.0;
  return position.inMilliseconds / duration.inMilliseconds;
});

// ============================================================================
// THEME PROVIDER                                                    👈 ADDED
// ============================================================================

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.dark);
