

import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:ui';
import '../provider/providers.dart';
import '../../audio_handler.dart';

class NowPlayingScreen extends ConsumerStatefulWidget {
  const NowPlayingScreen({super.key});

  @override
  ConsumerState<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends ConsumerState<NowPlayingScreen> {
  bool _showQueue = false;

  @override
  Widget build(BuildContext context) {
    final currentSong = ref.watch(currentSongProvider);
    final isPlaying = ref.watch(isPlayingProvider);
    final position = ref.watch(playbackPositionProvider);
    final duration = ref.watch(playbackDurationProvider);
    final shuffleMode = ref.watch(shuffleModeProvider);
    final repeatMode = ref.watch(repeatModeProvider);

    if (currentSong == null) {
      return Scaffold(
        body: const Center(child: Text('No song playing')),
      );
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF6C63FF).withOpacity(0.3),
              const Color(0xFF121212),
              const Color(0xFF121212),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header with back button and menu
              _buildHeader(),

              const SizedBox(height: 20),

              // Album Art
              Expanded(
                child: _showQueue
                    ? _buildQueueView()
                    : _buildAlbumArtView(currentSong),
              ),

              // Song Info
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    Text(
                      currentSong.title,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      currentSong.artist,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[400],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Progress Slider
              _buildProgressSlider(position, duration),

              const SizedBox(height: 12),

              // Time Labels
              _buildTimeLabels(position, duration),

              const SizedBox(height: 24),

              // Main Controls
              _buildMainControls(isPlaying, shuffleMode, repeatMode),

              const SizedBox(height: 20),

              // Secondary Controls
              _buildSecondaryControls(currentSong),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32),
            onPressed: () => Navigator.pop(context),
          ),
          Text(
            _showQueue ? 'Up Next' : 'Now Playing',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.more_vert_rounded, size: 28),
            onPressed: _showOptionsMenu,
          ),
        ],
      ),
    );
  }

  Widget _buildAlbumArtView(song) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Hero(
          tag: 'album_art_${song.id}',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: song.thumbnailUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[800],
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[800],
                    child: const Icon(Icons.music_note, size: 100),
                  ),
                ),
                // Subtle gradient overlay
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.1),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQueueView() {
    final playlist = ref.watch(playlistProvider);
    final currentIndex = ref.watch(currentIndexProvider);

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: playlist.length,
      itemBuilder: (context, index) {
        final song = playlist[index];
        final isCurrent = index == currentIndex;

        return ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: CachedNetworkImage(
              imageUrl: song.thumbnailUrl,
              width: 50,
              height: 50,
              fit: BoxFit.cover,
            ),
          ),
          title: Text(
            song.title,
            style: TextStyle(
              fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
              color: isCurrent ? const Color(0xFF6C63FF) : Colors.white,
            ),
          ),
          subtitle: Text(song.artist),
          trailing: isCurrent
              ? const Icon(Icons.equalizer, color: Color(0xFF6C63FF))
              : null,
          onTap: () async {
            final audioHandler = await getAudioHandler();
            await audioHandler.skipToQueueItem(index);
          },
        );
      },
    );
  }

  Widget _buildProgressSlider(Duration position, Duration duration) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SliderTheme(
        data: SliderThemeData(
          trackHeight: 3,
          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
          overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
          activeTrackColor: const Color(0xFF6C63FF),
          inactiveTrackColor: Colors.grey[800],
          thumbColor: Colors.white,
          overlayColor: const Color(0xFF6C63FF).withOpacity(0.2),
        ),
        child: Slider(
          value: duration.inMilliseconds > 0
              ? position.inMilliseconds / duration.inMilliseconds
              : 0.0,
          onChanged: (value) async {
            final audioHandler = await getAudioHandler();
            final newPosition = Duration(
              milliseconds: (value * duration.inMilliseconds).round(),
            );
            await audioHandler.seek(newPosition);
          },
        ),
      ),
    );
  }

  Widget _buildTimeLabels(Duration position, Duration duration) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            _formatDuration(position),
            style: TextStyle(color: Colors.grey[400], fontSize: 12),
          ),
          Text(
            _formatDuration(duration),
            style: TextStyle(color: Colors.grey[400], fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildMainControls(
      bool isPlaying, bool shuffleMode, RepeatMode repeatMode) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Shuffle
          IconButton(
            icon: Icon(
              Icons.shuffle_rounded,
              color: shuffleMode ? const Color(0xFF6C63FF) : Colors.grey[400],
            ),
            iconSize: 28,
            onPressed: () => _toggleShuffle(),
          ),

          // Previous
          IconButton(
            icon: const Icon(Icons.skip_previous_rounded),
            iconSize: 40,
            onPressed: () => _skipPrevious(),
          ),

          // Play/Pause
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFF6C63FF), Color(0xFF4834DF)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6C63FF).withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(
                isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: Colors.white,
              ),
              iconSize: 40,
              onPressed: () => _togglePlayPause(),
            ),
          ),

          // Next
          IconButton(
            icon: const Icon(Icons.skip_next_rounded),
            iconSize: 40,
            onPressed: () => _skipNext(),
          ),

          // Repeat
          IconButton(
            icon: Icon(
              repeatMode == RepeatMode.one
                  ? Icons.repeat_one_rounded
                  : Icons.repeat_rounded,
              color: repeatMode != RepeatMode.none
                  ? const Color(0xFF6C63FF)
                  : Colors.grey[400],
            ),
            iconSize: 28,
            onPressed: () => _toggleRepeat(),
          ),
        ],
      ),
    );
  }

  Widget _buildSecondaryControls(song) {
    final isFavorite = ref.watch(isCurrentSongFavoriteProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : Colors.grey[400],
            ),
            iconSize: 28,
            onPressed: () {
              ref.read(favoriteSongsProvider.notifier).toggleFavorite(song);
            },
          ),
          IconButton(
            icon: Icon(
              _showQueue ? Icons.music_note_rounded : Icons.queue_music_rounded,
              color: _showQueue ? const Color(0xFF6C63FF) : Colors.grey[400],
            ),
            iconSize: 28,
            onPressed: () {
              setState(() => _showQueue = !_showQueue);
            },
          ),
          IconButton(
            icon: Icon(Icons.share_rounded, color: Colors.grey[400]),
            iconSize: 28,
            onPressed: () {
              // TODO: Share functionality
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Share coming soon!')),
              );
            },
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  Future<void> _togglePlayPause() async {
    final audioHandler = await getAudioHandler();
    final isPlaying = ref.read(isPlayingProvider);

    if (isPlaying) {
      await audioHandler.pause();
      ref.read(isPlayingProvider.notifier).state = false;
    } else {
      await audioHandler.play();
      ref.read(isPlayingProvider.notifier).state = true;
    }
  }

  Future<void> _skipNext() async {
    final audioHandler = await getAudioHandler();
    await audioHandler.skipToNext();
  }

  Future<void> _skipPrevious() async {
    final audioHandler = await getAudioHandler();
    await audioHandler.skipToPrevious();
  }

  Future<void> _toggleShuffle() async {
    final audioHandler = await getAudioHandler();
    final currentMode = ref.read(shuffleModeProvider);
    await audioHandler
        .setShuffleMode((!currentMode) as AudioServiceShuffleMode);
    ref.read(shuffleModeProvider.notifier).state = !currentMode;
  }

  Future<void> _toggleRepeat() async {
    final audioHandler = await getAudioHandler();
    final currentMode = ref.read(repeatModeProvider);

    RepeatMode newMode;
    switch (currentMode) {
      case RepeatMode.none:
        newMode = RepeatMode.all;
        break;
      case RepeatMode.all:
        newMode = RepeatMode.one;
        break;
      case RepeatMode.one:
        newMode = RepeatMode.none;
        break;
    }

    ref.read(repeatModeProvider.notifier).state = newMode;
  }

  void _showOptionsMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.playlist_add),
            title: const Text('Add to playlist'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.download_rounded),
            title: const Text('Download'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Song info'),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}
