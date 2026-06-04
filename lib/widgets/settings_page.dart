// settings_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../provider/providers.dart';
import '../audio_handler.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _pushNotifications = true;
  bool _newReleases = true;
  bool _autoPlay = false;
  bool _highQuality = true;
  bool _offlineMode = false;
  bool _showActivity = true;
  String _selectedTheme = 'Dark';

  @override
  Widget build(BuildContext context) {
    final favourites = ref.watch(favoriteSongsProvider);
    final recent = ref.watch(recentlyPlayedProvider);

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
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: Colors.white),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'Settings',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Profile summary card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.15)),
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.white24,
                          child: Icon(Icons.person_rounded,
                              size: 28, color: Colors.white),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Music Lover',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                              SizedBox(height: 2),
                              Text('Malayalam Music Enthusiast 🎵',
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 12)),
                            ],
                          ),
                        ),

                        // Mini stats
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('${favourites.length} Favs',
                                style: const TextStyle(
                                    color: Color(0xFF6C63FF),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text('${recent.length} Played',
                                style: TextStyle(
                                    color: Colors.white.withOpacity(0.5),
                                    fontSize: 11)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Notifications ────────────────────────────────────────────
            _sectionTitle('Notifications'),
            _switchItem(
              icon: Icons.notifications_outlined,
              title: 'Push Notifications',
              subtitle: 'Likes, follows & comments',
              value: _pushNotifications,
              onChanged: (v) => setState(() => _pushNotifications = v),
            ),
            _switchItem(
              icon: Icons.new_releases_outlined,
              title: 'New Releases',
              subtitle: 'From artists you follow',
              value: _newReleases,
              onChanged: (v) => setState(() => _newReleases = v),
            ),

            // ── Playback ─────────────────────────────────────────────────
            _sectionTitle('Playback'),
            _switchItem(
              icon: Icons.play_circle_outline_rounded,
              title: 'AutoPlay',
              subtitle: 'Continue with similar tracks',
              value: _autoPlay,
              onChanged: (v) => setState(() => _autoPlay = v),
            ),
            _switchItem(
              icon: Icons.high_quality_rounded,
              title: 'High Quality Audio',
              subtitle: 'Uses more data',
              value: _highQuality,
              onChanged: (v) => setState(() => _highQuality = v),
            ),
            _switchItem(
              icon: Icons.download_outlined,
              title: 'Offline Mode',
              subtitle: 'Only play downloaded tracks',
              value: _offlineMode,
              onChanged: (v) => setState(() => _offlineMode = v),
            ),
            _menuItem(
              icon: Icons.equalizer_rounded,
              title: 'Audio Quality',
              subtitle: 'High quality streaming',
              onTap: () => _showComingSoon(),
            ),

            // ── Appearance ───────────────────────────────────────────────
            _sectionTitle('Appearance'),
            _themeTile(),
            _switchItem(
              icon: Icons.visibility_outlined,
              title: 'Show Listening Activity',
              subtitle: 'Let followers see what you play',
              value: _showActivity,
              onChanged: (v) => setState(() => _showActivity = v),
            ),

            // ── Account ──────────────────────────────────────────────────
            _sectionTitle('Account'),
            _menuItem(
              icon: Icons.person_outline_rounded,
              title: 'Edit Profile',
              subtitle: 'Name, photo, bio',
              onTap: () => _showComingSoon(),
            ),
            _menuItem(
              icon: Icons.lock_outline_rounded,
              title: 'Privacy & Security',
              subtitle: 'Password, two-factor auth',
              onTap: () => _showComingSoon(),
            ),
            _menuItem(
              icon: Icons.download_outlined,
              title: 'Downloads',
              subtitle: 'Manage offline music',
              onTap: () => _showComingSoon(),
            ),

            // ── More ─────────────────────────────────────────────────────
            _sectionTitle('More'),
            _menuItem(
              icon: Icons.info_outline,
              title: 'About MusiVibe',
              subtitle: 'Version 1.0.0',
              onTap: () => _showAbout(),
            ),
            _menuItem(
              icon: Icons.help_outline,
              title: 'Help & Support',
              subtitle: 'Get assistance',
              onTap: () => _showComingSoon(),
            ),
            _menuItem(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              subtitle: 'How we use your data',
              onTap: () => _showComingSoon(),
            ),
            _menuItem(
              icon: Icons.logout,
              title: 'Logout',
              subtitle: 'Sign out of your account',
              isDestructive: true,
              onTap: () => _confirmLogout(),
            ),
          ],
        ),
      ),
    );
  }

  // ── Widgets ──────────────────────────────────────────────────────────────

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

  Widget _iconBox(IconData icon, {bool isDestructive = false}) {
    return Container(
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
      leading: _iconBox(icon, isDestructive: isDestructive),
      title: Text(title,
          style: TextStyle(
              color: isDestructive ? Colors.red : Colors.white,
              fontWeight: FontWeight.w500,
              fontSize: 14)),
      subtitle: Text(subtitle,
          style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      trailing: Icon(Icons.chevron_right, color: Colors.grey[600], size: 20),
      onTap: onTap,
    );
  }

  Widget _switchItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: _iconBox(icon),
      title: Text(title,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w500, fontSize: 14)),
      subtitle: Text(subtitle,
          style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      trailing: Switch.adaptive(
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFF6C63FF),
        activeTrackColor: const Color(0xFF6C63FF).withOpacity(0.4),
        inactiveThumbColor: Colors.white38,
        inactiveTrackColor: Colors.white12,
      ),
    );
  }

  Widget _themeTile() {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: _iconBox(Icons.palette_outlined),
      title: const Text('Theme',
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.w500, fontSize: 14)),
      subtitle: Text('Current: $_selectedTheme',
          style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      trailing: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedTheme,
          dropdownColor: const Color(0xFF1E1E1E),
          style: const TextStyle(color: Colors.white, fontSize: 13),
          icon: Icon(Icons.expand_more_rounded, color: Colors.grey[600]),
          items: ['Dark', 'Light', 'Amoled', 'Auto']
              .map((t) => DropdownMenuItem(value: t, child: Text(t)))
              .toList(),
          onChanged: (v) => setState(() => _selectedTheme = v!),
        ),
      ),
    );
  }

  // ── Dialogs — identical pattern to ProfileScreen ─────────────────────────

  void _showComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Coming soon!'),
        backgroundColor: Color(0xFF6C63FF),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showAbout() {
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

  void _confirmLogout() {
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
