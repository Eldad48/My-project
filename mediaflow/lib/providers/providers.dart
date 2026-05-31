import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';
import '../services/content_service.dart';
import '../services/external_content_service.dart';
import '../models/content_item.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final contentServiceProvider = Provider<ContentService>((ref) => ContentService());
final externalContentProvider = Provider<ExternalContentService>((ref) => ExternalContentService());

/// Main feed — mixes Supabase user posts + Pexels videos + Unsplash images
final feedProvider = FutureProvider<List<ContentItem>>((ref) async {
  final supabase = ref.read(contentServiceProvider);
  final external = ref.read(externalContentProvider);

  try {
    // Run both fetches at the same time
    final results = await Future.wait([
      supabase.getFeed().catchError((_) => <ContentItem>[]),
      external.getMixedFeed(preferredCategories: [
        'nature', 'technology', 'music', 'fashion', 'travel', 'food'
      ]),
    ]);

    final supabaseItems = results[0];
    final externalItems = results[1];

    // Combine: user posts first, then external content
    final combined = [...supabaseItems, ...externalItems];

    if (combined.isEmpty) return demoFeedItems;

    // Shuffle so external and user content are mixed
    combined.shuffle();
    return combined;
  } catch (_) {
    // Fallback: try external only
    try {
      final items = await external.getMixedFeed();
      return items.isEmpty ? demoFeedItems : items;
    } catch (_) {
      return demoFeedItems;
    }
  }
});

/// Explore grid — Unsplash images + Supabase content
final exploreProvider = FutureProvider<List<ContentItem>>((ref) async {
  final supabase = ref.read(contentServiceProvider);
  final external = ref.read(externalContentProvider);

  try {
    final results = await Future.wait([
      supabase.getExploreContent().catchError((_) => <ContentItem>[]),
      external.fetchUnsplashEditorial(perPage: 30),
      external.fetchUnsplashImages(query: 'lifestyle', perPage: 15),
      external.fetchUnsplashImages(query: 'nature', perPage: 15),
    ]);

    final all = results.expand((list) => list).toList()..shuffle();
    return all.isEmpty ? demoFeedItems : all;
  } catch (_) {
    return demoFeedItems;
  }
});

/// Subscriptions — Pexels curated videos
final subscriptionsProvider = FutureProvider<List<ContentItem>>((ref) async {
  final supabase = ref.read(contentServiceProvider);
  final external = ref.read(externalContentProvider);

  try {
    final results = await Future.wait([
      supabase.getSubscriptionFeed().catchError((_) => <ContentItem>[]),
      external.fetchPexelsCuratedVideos(perPage: 20),
      external.fetchPexelsVideos(query: 'travel', perPage: 10),
    ]);

    final all = results.expand((list) => list).toList();
    return all.isEmpty ? demoFeedItems : all;
  } catch (_) {
    return demoFeedItems;
  }
});

// Bottom nav state
class NavNotifier extends StateNotifier<int> {
  NavNotifier() : super(0);
  void setIndex(int i) => state = i;
}

final navIndexProvider = StateNotifierProvider<NavNotifier, int>(
  (ref) => NavNotifier(),
);
