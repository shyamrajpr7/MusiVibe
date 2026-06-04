/// MusiVibe - Home Screen

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:musivibe/widgets/%20app_gradient_header.dart'
    show AppGradientHeader;
import '../provider/providers.dart';
import '../widgets/category_section.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: RefreshIndicator(
        color: const Color(0xFF6C63FF),
        onRefresh: () async {
          ref.invalidate(trendingMalayalamProvider);
          ref.invalidate(newReleasesProvider);
          ref.invalidate(evergreenHitsProvider);
          ref.invalidate(romanticSongsProvider);
          ref.invalidate(indieSongsProvider);
        },
        child: CustomScrollView(
          slivers: [
            const AppGradientHeader(),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Discover Malayalam Music',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your daily dose of Kerala\'s finest beats',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: Colors.grey[400]),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: CategorySection(
                title: 'Trending Now 🔥',
                provider: trendingMalayalamProvider,
                onSeeAll: () => _showCategory(context, 'Trending'),
              ),
            ),
            SliverToBoxAdapter(
              child: CategorySection(
                title: 'New Releases 🆕',
                provider: newReleasesProvider,
                onSeeAll: () => _showCategory(context, 'New Releases'),
              ),
            ),
            SliverToBoxAdapter(
              child: CategorySection(
                title: 'Evergreen Classics 💚',
                provider: evergreenHitsProvider,
                onSeeAll: () => _showCategory(context, 'Evergreen'),
              ),
            ),
            SliverToBoxAdapter(
              child: CategorySection(
                title: 'Romantic Moods 💕',
                provider: romanticSongsProvider,
                onSeeAll: () => _showCategory(context, 'Romantic'),
              ),
            ),
            SliverToBoxAdapter(
              child: CategorySection(
                title: 'Indie & Independent 🎸',
                provider: indieSongsProvider,
                onSeeAll: () => _showCategory(context, 'Indie'),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 160)),
          ],
        ),
      ),
    );
  }

  void _showCategory(BuildContext context, String category) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening $category...'),
        backgroundColor: const Color(0xFF6C63FF),
      ),
    );
  }
}
