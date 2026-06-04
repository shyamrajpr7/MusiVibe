/// MusiVibe - Mini Player Widget

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:musivibe/screen/%20now_playing_screen.dart' show NowPlayingScreen;
import '../../provider/providers.dart';
import '../../audio_handler.dart';


class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSong = ref.watch(currentSongProvider);
    final isPlaying = ref.watch(isPlayingProvider);
    final progress = ref.watch(playbackProgressProvider);
    final showMiniPlayer = ref.watch(showMiniPlayerProvider);

    if (currentSong == null || !showMiniPlayer) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const NowPlayingScreen())),
      child: Container(
        height: 72,
        margin: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1E1E1E), Color(0xFF2C2C2C)],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          children: [
            // Progress Bar
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                backgroundColor: Colors.transparent,
                valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF6C63FF)),
                minHeight: 3,
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    // Album Art
                    Hero(
                      tag: 'album_art_${currentSong.id}',
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: CachedNetworkImage(
                          imageUrl: currentSong.thumbnailUrl,
                          height: 50,
                          width: 50,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                              color: Colors.grey[800],
                              child: const Icon(Icons.music_note, size: 24)),
                          errorWidget: (_, __, ___) => Container(
                              color: Colors.grey[800],
                              child: const Icon(Icons.music_note, size: 24)),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Song info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(currentSong.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: Colors.white)),
                          const SizedBox(height: 2),
                          Text(currentSong.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: Colors.grey[400], fontSize: 12)),
                        ],
                      ),
                    ),

                    // Favourite
                    IconButton(
                      icon: Icon(
                        ref.watch(isCurrentSongFavoriteProvider)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: ref.watch(isCurrentSongFavoriteProvider)
                            ? Colors.red
                            : Colors.grey[400],
                        size: 22,
                      ),
                      onPressed: () => ref
                          .read(favoriteSongsProvider.notifier)
                          .toggleFavorite(currentSong),
                    ),

                    // Play/Pause
                    Container(
                      decoration: const BoxDecoration(
                          color: Color(0xFF6C63FF), shape: BoxShape.circle),
                      child: IconButton(
                        icon: Icon(
                            isPlaying ? Icons.pause : Icons.play_arrow,
                            color: Colors.white),
                        onPressed: () => _togglePlayPause(ref),
                      ),
                    ),

                    const SizedBox(width: 4),

                    // Next
                    IconButton(
                      icon: const Icon(Icons.skip_next,
                          size: 28, color: Colors.white),
                      onPressed: () => _skipNext(ref),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _togglePlayPause(WidgetRef ref) async {
    try {
      final handler = await getAudioHandler();
      final isPlaying = ref.read(isPlayingProvider);
      if (isPlaying) {
        await handler.pause();
        ref.read(isPlayingProvider.notifier).state = false;
      } else {
        await handler.play();
        ref.read(isPlayingProvider.notifier).state = true;
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<void> _skipNext(WidgetRef ref) async {
    try {
      final handler = await getAudioHandler();
      await handler.skipToNext();
      final song = handler.currentSong;
      if (song != null) {
        ref.read(currentSongProvider.notifier).state = song;
        ref.read(recentlyPlayedProvider.notifier).addToRecent(song);
      }
    } catch (e) {
      print('Error: $e');
    }
  }
}