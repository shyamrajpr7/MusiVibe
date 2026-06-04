/// MusiVibe - Library Screen

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:musivibe/models/song_model.dart';
import '../provider/providers.dart';
import '../song_model.dart';
import '../audio_handler.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen>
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
        elevation: 0,
        title: const Text(
          'Your Library',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF6C63FF),
          indicatorWeight: 3,
          labelColor: const Color(0xFF6C63FF),
          unselectedLabelColor: Colors.grey,
          labelStyle: const TextStyle(fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'Favourites ❤️'),
            Tab(text: 'Recently Played 🕐'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFavourites(),
          _buildRecentlyPlayed(),
        ],
      ),
    );
  }

  // =========================================================================
  // FAVOURITES TAB
  // =========================================================================

  Widget _buildFavourites() {
    final favs = ref.watch(favoriteSongsProvider);

    if (favs.isEmpty) {
      return _emptyState(
        icon: Icons.favorite_border_rounded,
        title: 'No favourites yet',
        subtitle: 'Tap the ❤️ on any song to save it here',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 160),
      itemCount: favs.length,
      itemBuilder: (_, i) => _songTile(
        favs[i],
        favs,
        i,
        onRemove: () => ref
            .read(favoriteSongsProvider.notifier)
            .removeFavorite(favs[i].id),
      ),
    );
  }

  // =========================================================================
  // RECENTLY PLAYED TAB
  // =========================================================================

  Widget _buildRecentlyPlayed() {
    final recent = ref.watch(recentlyPlayedProvider);

    if (recent.isEmpty) {
      return _emptyState(
        icon: Icons.history_rounded,
        title: 'Nothing played yet',
        subtitle: 'Songs you listen to will appear here',
      );
    }

    return Column(
      children: [
        // Clear history button
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () => _confirmClearHistory(context),
            icon: const Icon(Icons.delete_outline,
                color: Colors.grey, size: 18),
            label: const Text('Clear',
                style: TextStyle(color: Colors.grey, fontSize: 13)),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 160),
            itemCount: recent.length,
            itemBuilder: (_, i) => _songTile(recent[i], recent, i),
          ),
        ),
      ],
    );
  }

  void _confirmClearHistory(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Clear History',
            style: TextStyle(color: Colors.white)),
        content: const Text('Remove all recently played songs?',
            style: TextStyle(color: Colors.grey)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              ref.read(recentlyPlayedProvider.notifier).clearHistory();
              Navigator.pop(context);
            },
            child: const Text('Clear',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // SHARED SONG TILE
  // =========================================================================

  Widget _songTile(Song song, List<Song> all, int index,
      {VoidCallback? onRemove}) {
    final current = ref.watch(currentSongProvider);
    final isPlaying = ref.watch(isPlayingProvider);
    final isCurrent = current?.id == song.id;

    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Stack(
        children: [
          ClipRRect(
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
                child: const Icon(Icons.music_note,
                    color: Colors.white54),
              ),
              errorWidget: (_, __, ___) => Container(
                width: 54,
                height: 54,
                color: Colors.grey[800],
                child: const Icon(Icons.music_note,
                    color: Colors.white54),
              ),
            ),
          ),
          if (isCurrent)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.black.withOpacity(0.5),
                ),
                child: Icon(
                  isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  color: const Color(0xFF6C63FF),
                  size: 24,
                ),
              ),
            ),
        ],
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
              icon: const Icon(Icons.favorite,
                  color: Colors.red, size: 20),
              onPressed: onRemove,
            )
          : isCurrent && isPlaying
              ? const Icon(Icons.equalizer_rounded,
                  color: Color(0xFF6C63FF))
              : Icon(Icons.play_arrow_rounded,
                  color: Colors.grey[600]),
      onTap: () async => await _play(song, all, index),
    );
  }

  // =========================================================================
  // EMPTY STATE
  // =========================================================================

  Widget _emptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 56, color: Colors.grey[600]),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(color: Colors.grey[500], fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // PLAY SONG
  // =========================================================================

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
      print('Error playing: $e');
    }
  }
}
