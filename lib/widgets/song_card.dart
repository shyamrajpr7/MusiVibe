/// MusiVibe - Song Card Widget

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:musivibe/models/song_model.dart' show Song;
import '../provider/providers.dart';
import '../audio_handler.dart';

class SongCard extends ConsumerWidget {
  final Song song;
  final List<Song> allSongs;
  final int startIndex;

  const SongCard({
    super.key,
    required this.song,
    required this.allSongs,
    required this.startIndex,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSong = ref.watch(currentSongProvider);
    final isPlaying = ref.watch(isPlayingProvider);
    final isCurrent = currentSong?.id == song.id;

    return GestureDetector(
      onTap: () async => await _play(ref),
      child: Container(
        width: 160,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    imageUrl: song.thumbnailUrl,
                    height: 160,
                    width: 160,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                        height: 160,
                        width: 160,
                        color: Colors.grey[800],
                        child: const Center(
                            child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    Color(0xFF6C63FF))))),
                    errorWidget: (_, __, ___) => Container(
                        height: 160,
                        width: 160,
                        color: Colors.grey[800],
                        child: const Center(
                            child: Icon(Icons.music_note_rounded,
                                size: 50, color: Colors.white54))),
                  ),
                ),
                if (isCurrent)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.3),
                            const Color(0xFF6C63FF).withOpacity(0.7),
                          ],
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () async => await _handlePlayPause(ref, isCurrent),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isCurrent && isPlaying
                            ? Colors.white
                            : const Color(0xFF6C63FF),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 8)
                        ],
                      ),
                      padding: const EdgeInsets.all(10),
                      child: Icon(
                        isCurrent && isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: isCurrent && isPlaying
                            ? const Color(0xFF6C63FF)
                            : Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ),
                if (isCurrent && isPlaying)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(6)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(
                          3,
                          (i) => Container(
                            width: 3,
                            height: 12,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: BoxDecoration(
                                color: const Color(0xFF6C63FF),
                                borderRadius: BorderRadius.circular(2)),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(song.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w600,
                    fontSize: 14,
                    color: isCurrent ? const Color(0xFF6C63FF) : Colors.white)),
            const SizedBox(height: 2),
            Text(song.artist,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey[400], fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Future<void> _play(WidgetRef ref) async {
    try {
      ref.read(currentSongProvider.notifier).state = song;
      ref.read(playlistProvider.notifier).state = allSongs;
      ref.read(currentIndexProvider.notifier).state = startIndex;
      ref.read(showMiniPlayerProvider.notifier).state = true;
      final handler = await getAudioHandler();
      await handler.setQueue(allSongs, startIndex: startIndex);
      await handler.play();
      ref.read(isPlayingProvider.notifier).state = true;
      ref.read(recentlyPlayedProvider.notifier).addToRecent(song);
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<void> _handlePlayPause(WidgetRef ref, bool isCurrent) async {
    if (!isCurrent) {
      await _play(ref);
      return;
    }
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
}
