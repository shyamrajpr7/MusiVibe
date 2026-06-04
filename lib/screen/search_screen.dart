/// MusiVibe - Search Screen

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:musivibe/models/song_model.dart';
import '../provider/providers.dart';
import '../audio_handler.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _currentQuery = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E1E),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF6C63FF).withOpacity(0.3),
                        ),
                      ),
                      child: TextField(
                        controller: _controller,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Search Malayalam songs...',
                          hintStyle: TextStyle(color: Colors.grey[500]),
                          prefixIcon: const Icon(Icons.search_rounded,
                              color: Color(0xFF6C63FF)),
                          suffixIcon: _controller.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear,
                                      color: Colors.grey),
                                  onPressed: () {
                                    _controller.clear();
                                    setState(() => _currentQuery = '');
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onChanged: (v) => setState(() {}),
                        onSubmitted: (v) {
                          if (v.trim().isNotEmpty) {
                            setState(() => _currentQuery = v.trim());
                          }
                        },
                        textInputAction: TextInputAction.search,
                      ),
                    ),
                  ),
                  if (_controller.text.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        if (_controller.text.trim().isNotEmpty) {
                          setState(
                              () => _currentQuery = _controller.text.trim());
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C63FF),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Search'),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: _currentQuery.isEmpty
                  ? _buildEmptyState()
                  : _buildResults(_currentQuery),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_rounded, size: 80, color: Colors.grey[700]),
          const SizedBox(height: 16),
          Text('Search for Malayalam songs',
              style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 16,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text('Try artist names, song titles or moods',
              style: TextStyle(color: Colors.grey[600], fontSize: 13)),
          const SizedBox(height: 24),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              'Romantic',
              'Evergreen',
              'Folk',
              'Devotional',
              'Party',
              'Sad'
            ]
                .map((tag) => GestureDetector(
                      onTap: () {
                        _controller.text = tag;
                        setState(() => _currentQuery = tag);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E1E),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: const Color(0xFF6C63FF).withOpacity(0.4)),
                        ),
                        child: Text(tag,
                            style: const TextStyle(
                                color: Color(0xFF6C63FF),
                                fontSize: 13,
                                fontWeight: FontWeight.w500)),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(String query) {
    final resultsAsync = ref.watch(searchResultsProvider(query));

    return resultsAsync.when(
      data: (songs) {
        if (songs.isEmpty) {
          return Center(
            child: Text('No results for "$query"',
                style: TextStyle(color: Colors.grey[500])),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 160),
          itemCount: songs.length,
          itemBuilder: (context, index) =>
              _buildTile(songs[index], songs, index),
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF))),
      ),
      error: (err, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.red[400]),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => ref.invalidate(searchResultsProvider(query)),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF)),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTile(Song song, List<Song> all, int index) {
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
              child: const Icon(Icons.music_note, color: Colors.white54)),
          errorWidget: (_, __, ___) => Container(
              width: 54,
              height: 54,
              color: Colors.grey[800],
              child: const Icon(Icons.music_note, color: Colors.white54)),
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
      subtitle: Text(song.artist,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: Colors.grey[500], fontSize: 12)),
      trailing: isCurrent && isPlaying
          ? const Icon(Icons.equalizer_rounded, color: Color(0xFF6C63FF))
          : Icon(Icons.play_arrow_rounded, color: Colors.grey[600]),
      onTap: () async => await _play(song, all, index),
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
