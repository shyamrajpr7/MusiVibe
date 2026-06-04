// notifications_page.dart

import 'package:flutter/material.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  static final List<_NotifItem> _notifications = [
    _NotifItem(
      icon: Icons.favorite_rounded,
      iconColor: Color(0xFFFF4D6D),
      title: 'New Like',
      subtitle: 'Aria loved your playlist "Late Night Vibes"',
      time: '2m ago',
      unread: true,
    ),
    _NotifItem(
      icon: Icons.person_add_rounded,
      iconColor: Color(0xFF6C63FF),
      title: 'New Follower',
      subtitle: 'Jordan started following you',
      time: '18m ago',
      unread: true,
    ),
    _NotifItem(
      icon: Icons.music_note_rounded,
      iconColor: Color(0xFF00D4AA),
      title: 'New Release',
      subtitle: 'Tame Impala dropped a new track you might like',
      time: '1h ago',
      unread: true,
    ),
    _NotifItem(
      icon: Icons.comment_rounded,
      iconColor: Color(0xFFFFB347),
      title: 'Comment',
      subtitle: 'Sam commented on "Chill Sundays": 🔥🔥🔥',
      time: '3h ago',
      unread: false,
    ),
    _NotifItem(
      icon: Icons.playlist_add_check_rounded,
      iconColor: Color(0xFF6C63FF),
      title: 'Playlist Added',
      subtitle: '"Morning Boost" was added to 12 libraries',
      time: '5h ago',
      unread: false,
    ),
    _NotifItem(
      icon: Icons.star_rounded,
      iconColor: Color(0xFFFFD700),
      title: 'Top Chart',
      subtitle: 'Your track reached #4 on Weekly Indie Charts',
      time: 'Yesterday',
      unread: false,
    ),
    _NotifItem(
      icon: Icons.share_rounded,
      iconColor: Color(0xFF00D4AA),
      title: 'Shared',
      subtitle: 'Alex shared your mix with 5 friends',
      time: '2 days ago',
      unread: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications.where((n) => n.unread).length;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notifications',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (unreadCount > 0)
              Text(
                '$unreadCount unread',
                style: const TextStyle(
                  color: Color(0xFF6C63FF),
                  fontSize: 12,
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text(
              'Mark all read',
              style: TextStyle(color: Color(0xFF6C63FF), fontSize: 13),
            ),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _notifications.length,
        separatorBuilder: (_, __) => const Divider(
          color: Color(0xFF1E1E1E),
          height: 1,
          indent: 72,
        ),
        itemBuilder: (context, index) {
          final item = _notifications[index];
          return _NotificationTile(item: item);
        },
      ),
    );
  }
}

class _NotifItem {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String time;
  final bool unread;

  const _NotifItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.unread,
  });
}

class _NotificationTile extends StatelessWidget {
  final _NotifItem item;
  const _NotificationTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: item.unread
          ? const Color(0xFF6C63FF).withOpacity(0.07)
          : Colors.transparent,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: item.iconColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(item.icon, color: item.iconColor, size: 22),
        ),
        title: Row(
          children: [
            Text(
              item.title,
              style: TextStyle(
                color: Colors.white,
                fontWeight: item.unread ? FontWeight.bold : FontWeight.normal,
                fontSize: 14,
              ),
            ),
            if (item.unread) ...[
              const SizedBox(width: 8),
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: Color(0xFF6C63FF),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            item.subtitle,
            style: TextStyle(
              color: Colors.white.withOpacity(0.55),
              fontSize: 13,
            ),
          ),
        ),
        trailing: Text(
          item.time,
          style: TextStyle(
            color: Colors.white.withOpacity(0.35),
            fontSize: 11,
          ),
        ),
        onTap: () {},
      ),
    );
  }
}
