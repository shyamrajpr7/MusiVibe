/// MusiVibe - Profile Screen

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:musivibe/models/song_model.dart';
import '../provider/providers.dart';
import '../song_model.dart';
import '../audio_handler.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favourites = ref.watch(favoriteSongsProvider);
    final recent = ref.watch(recentlyPlayedProvider);
    final currentSong = ref.watch(currentSongProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 160),
          children: [
            // ── Header ──────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF6C63FF), Color(0xFF121212)],
                ),
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 48,
                    backgroundColor: Colors.white24,
                    child: Icon(Icons.person_rounded,
                        size: 48, color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Music Lover',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Malayalam Music Enthusiast 🎵',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 20),

                  // Stats row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _stat(favourites.length.toString(), 'Favourites'),
                      _verticalDivider(),
                      _stat(recent.length.toString(), 'Played'),
                      _verticalDivider(),
                      _stat('0', 'Playlists'),
                    ],
                  ),
                ],
              ),
            ),

            // ── Now Playing ─────────────────────────────────────────────
            if (currentSong != null) ...[
              _sectionTitle('Now Playing'),
              _nowPlayingTile(currentSong, ref, context),
            ],

            // ── Recent Favourites ────────────────────────────────────────
            if (favourites.isNotEmpty) ...[
              _sectionTitle('Your Favourites'),
              SizedBox(
                height: 110,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: favourites.length,
                  itemBuilder: (_, i) =>
                      _miniSongCard(favourites[i], favourites, i, ref),
                ),
              ),
            ],

            // ── Settings ────────────────────────────────────────────────
            _sectionTitle('Settings'),
            _menuItem(
              icon: Icons.notifications_outlined,
              title: 'Notifications',
              subtitle: 'Manage alerts',
              onTap: () => _showComingSoon(context),
            ),
            _menuItem(
              icon: Icons.download_outlined,
              title: 'Downloads',
              subtitle: 'Offline music',
              onTap: () => _showComingSoon(context),
            ),
            _menuItem(
              icon: Icons.equalizer_rounded,
              title: 'Audio Quality',
              subtitle: 'High quality streaming',
              onTap: () => _showComingSoon(context),
            ),

            _sectionTitle('More'),
            _menuItem(
              icon: Icons.info_outline,
              title: 'About MusiVibe',
              subtitle: 'Version 1.0.0',
              onTap: () => _showAbout(context),
            ),
            _menuItem(
              icon: Icons.help_outline,
              title: 'Help & Support',
              subtitle: 'Get assistance',
              onTap: () => _showComingSoon(context),
            ),
            _menuItem(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              subtitle: 'How we use your data',
              onTap: () => _showComingSoon(context),
            ),
            _menuItem(
              icon: Icons.logout,
              title: 'Logout',
              subtitle: 'Sign out of your account',
              isDestructive: true,
              onTap: () => _confirmLogout(context),
            ),
          ],
        ),
      ),
    );
  }

  // ── Widgets ─────────────────────────────────────────────────────────────

  Widget _stat(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white)),
        const SizedBox(height: 2),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _verticalDivider() {
    return Container(width: 1, height: 32, color: Colors.white24);
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _nowPlayingTile(Song song, WidgetRef ref, BuildContext context) {
    final isPlaying = ref.watch(isPlayingProvider);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: song.thumbnailUrl,
              width: 50,
              height: 50,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(
                width: 50,
                height: 50,
                color: Colors.grey[800],
                child: const Icon(Icons.music_note, color: Colors.white54),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14)),
                Text(song.artist,
                    maxLines: 1,
                    style: TextStyle(color: Colors.grey[400], fontSize: 12)),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
              color: const Color(0xFF6C63FF),
              size: 36,
            ),
            onPressed: () async {
              final handler = await getAudioHandler();
              if (isPlaying) {
                await handler.pause();
                ref.read(isPlayingProvider.notifier).state = false;
              } else {
                await handler.play();
                ref.read(isPlayingProvider.notifier).state = true;
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _miniSongCard(Song song, List<Song> all, int index, WidgetRef ref) {
    return GestureDetector(
      onTap: () async {
        ref.read(currentSongProvider.notifier).state = song;
        ref.read(playlistProvider.notifier).state = all;
        ref.read(currentIndexProvider.notifier).state = index;
        ref.read(showMiniPlayerProvider.notifier).state = true;
        final handler = await getAudioHandler();
        await handler.setQueue(all, startIndex: index);
        await handler.play();
        ref.read(isPlayingProvider.notifier).state = true;
        ref.read(recentlyPlayedProvider.notifier).addToRecent(song);
      },
      child: Container(
        width: 80,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: song.thumbnailUrl,
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                  width: 72,
                  height: 72,
                  color: Colors.grey[800],
                  child: const Icon(Icons.music_note, color: Colors.white54),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              song.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isDestructive
              ? Colors.red.withOpacity(0.1)
              : const Color(0xFF6C63FF).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon,
            color: isDestructive ? Colors.red : const Color(0xFF6C63FF),
            size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive ? Colors.red : Colors.white,
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
      ),
      subtitle: Text(subtitle,
          style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      trailing: Icon(Icons.chevron_right, color: Colors.grey[600], size: 20),
      onTap: onTap,
    );
  }

  // ── Dialogs ──────────────────────────────────────────────────────────────

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Coming soon!'),
        backgroundColor: Color(0xFF6C63FF),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('MusiVibe',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text(
          'Version 1.0.0\n\nYour go-to app for Malayalam music.\nBuilt with ❤️ for Kerala music lovers.',
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK', style: TextStyle(color: Color(0xFF6C63FF))),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Logout', style: TextStyle(color: Colors.white)),
        content: const Text('Are you sure you want to logout?',
            style: TextStyle(color: Colors.grey)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
