/// MusiVibe - Playlist Screen

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:musivibe/models/song_model.dart' show Song;
import '../provider/providers.dart';

import '../audio_handler.dart';

class PlaylistScreen extends ConsumerStatefulWidget {
  const PlaylistScreen({super.key});

  @override
  ConsumerState<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends ConsumerState<PlaylistScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        title: const Text(
          'My Playlists',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF6C63FF),
          labelColor: const Color(0xFF6C63FF),
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: 'Favourites ❤️'),
            Tab(text: 'Recent 🕐'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFavourites(),
          _buildRecent(),
        ],
      ),
    );
  }

  Widget _buildFavourites() {
    final favs = ref.watch(favoriteSongsProvider);

    if (favs.isEmpty) {
      return _emptyState(
        icon: Icons.favorite_border_rounded,
        title: 'No favourites yet',
        subtitle: 'Tap the heart on any song to save it here',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 160),
      itemCount: favs.length,
      itemBuilder: (_, i) => _songTile(
        favs[i],
        favs,
        i,
        onRemove: () =>
            ref.read(favoriteSongsProvider.notifier).removeFavorite(favs[i].id),
      ),
    );
  }

  Widget _buildRecent() {
    final recent = ref.watch(recentlyPlayedProvider);

    if (recent.isEmpty) {
      return _emptyState(
        icon: Icons.history_rounded,
        title: 'Nothing played yet',
        subtitle: 'Songs you listen to will appear here',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 160),
      itemCount: recent.length,
      itemBuilder: (_, i) => _songTile(recent[i], recent, i),
    );
  }

  Widget _songTile(Song song, List<Song> all, int index,
      {VoidCallback? onRemove}) {
    final current = ref.watch(currentSongProvider);
    final isPlaying = ref.watch(isPlayingProvider);
    final isCurrent = current?.id == song.id;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CachedNetworkImage(
          imageUrl: song.thumbnailUrl,
          width: 54,
          height: 54,
          fit: BoxFit.cover,
          placeholder: (_, __) => Container(
            width: 54,
            height: 54,
            color: Colors.grey[800],
            child: const Icon(Icons.music_note, color: Colors.white54),
          ),
          errorWidget: (_, __, ___) => Container(
            width: 54,
            height: 54,
            color: Colors.grey[800],
            child: const Icon(Icons.music_note, color: Colors.white54),
          ),
        ),
      ),
      title: Text(
        song.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: isCurrent ? const Color(0xFF6C63FF) : Colors.white,
          fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        song.artist,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: Colors.grey[500], fontSize: 12),
      ),
      trailing: onRemove != null
          ? IconButton(
              icon: const Icon(Icons.favorite, color: Colors.red, size: 20),
              onPressed: onRemove,
            )
          : isCurrent && isPlaying
              ? const Icon(Icons.equalizer_rounded, color: Color(0xFF6C63FF))
              : Icon(Icons.play_arrow_rounded, color: Colors.grey[600]),
      onTap: () async => await _play(song, all, index),
    );
  }

  Widget _emptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 72, color: Colors.grey[700]),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _play(Song song, List<Song> all, int index) async {
    try {
      ref.read(currentSongProvider.notifier).state = song;
      ref.read(playlistProvider.notifier).state = all;
      ref.read(currentIndexProvider.notifier).state = index;
      ref.read(showMiniPlayerProvider.notifier).state = true;
      final handler = await getAudioHandler();
      await handler.setQueue(all, startIndex: index);
      await handler.play();
      ref.read(isPlayingProvider.notifier).state = true;
      ref.read(recentlyPlayedProvider.notifier).addToRecent(song);
    } catch (e) {
      print('Error: $e');
    }
  }
}
