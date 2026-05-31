import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/content_item.dart';

// ── Replace these with your actual API keys ──────────────────
const String kPexelsApiKey = 'YOUR_PEXELS_API_KEY';
const String kUnsplashAccessKey = 'YOUR_UNSPLASH_ACCESS_KEY';
// ─────────────────────────────────────────────────────────────

class ExternalContentService {
  // ── PEXELS ──────────────────────────────────────────────────

  /// Fetch trending videos from Pexels
  Future<List<ContentItem>> fetchPexelsVideos({
    String query = 'trending',
    int perPage = 15,
  }) async {
    try {
      final uri = Uri.parse(
        'https://api.pexels.com/videos/search?query=$query&per_page=$perPage&orientation=portrait',
      );
      final response = await http.get(uri, headers: {
        'Authorization': kPexelsApiKey,
      });

      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body);
      final videos = data['videos'] as List;

      return videos.map((v) {
        // Get the HD or SD video file url
        final files = v['video_files'] as List;
        final file = files.firstWhere(
          (f) => f['quality'] == 'hd',
          orElse: () => files.first,
        );

        final user = v['user'];
        return ContentItem(
          id: 'pexels_v_${v['id']}',
          creatorId: 'pexels_${user['id']}',
          mediaUrl: file['link'] ?? '',
          mediaType: 'video',
          caption: v['url']?.toString().split('/')[4]?.replaceAll('-', ' ') ??
              'Beautiful video from Pexels',
          category: _guessCategory(query),
          tags: [query, 'pexels', 'trending'],
          createdAt: DateTime.now(),
          creatorName: user['name'] ?? 'Pexels Creator',
          creatorUsername: '@${(user['name'] ?? 'creator').toLowerCase().replaceAll(' ', '_')}',
          creatorAvatar: user['url'],
          likeCount: (v['duration'] ?? 0) * 10,
          commentCount: (v['duration'] ?? 0) * 2,
          thumbnailUrl: v['image'] ?? '',
        );
      }).where((item) => item.mediaUrl.isNotEmpty).toList();
    } catch (e) {
      return [];
    }
  }

  /// Fetch curated videos from Pexels (no query needed)
  Future<List<ContentItem>> fetchPexelsCuratedVideos({
    int perPage = 15,
  }) async {
    try {
      final uri = Uri.parse(
        'https://api.pexels.com/videos/popular?per_page=$perPage',
      );
      final response = await http.get(uri, headers: {
        'Authorization': kPexelsApiKey,
      });

      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body);
      final videos = data['videos'] as List;

      return videos.map((v) {
        final files = v['video_files'] as List;
        final file = files.firstWhere(
          (f) => f['quality'] == 'hd',
          orElse: () => files.first,
        );
        final user = v['user'];
        return ContentItem(
          id: 'pexels_v_${v['id']}',
          creatorId: 'pexels_${user['id']}',
          mediaUrl: file['link'] ?? '',
          mediaType: 'video',
          caption: 'Trending on Pexels 🎬',
          category: 'Photography',
          tags: ['pexels', 'popular', 'video'],
          createdAt: DateTime.now(),
          creatorName: user['name'] ?? 'Pexels Creator',
          creatorUsername: '@${(user['name'] ?? 'creator').toLowerCase().replaceAll(' ', '_')}',
          likeCount: v['duration'] * 15,
          commentCount: v['duration'] * 3,
          thumbnailUrl: v['image'] ?? '',
        );
      }).where((item) => item.mediaUrl.isNotEmpty).toList();
    } catch (e) {
      return [];
    }
  }

  // ── UNSPLASH ─────────────────────────────────────────────────

  /// Fetch images from Unsplash by topic
  Future<List<ContentItem>> fetchUnsplashImages({
    String query = 'nature',
    int perPage = 20,
  }) async {
    try {
      final uri = Uri.parse(
        'https://api.unsplash.com/search/photos?query=$query&per_page=$perPage&orientation=portrait',
      );
      final response = await http.get(uri, headers: {
        'Authorization': 'Client-ID $kUnsplashAccessKey',
      });

      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body);
      final photos = data['results'] as List;

      return photos.map((p) {
        final user = p['user'];
        final urls = p['urls'];
        return ContentItem(
          id: 'unsplash_${p['id']}',
          creatorId: 'unsplash_${user['id']}',
          mediaUrl: urls['regular'] ?? urls['small'] ?? '',
          mediaType: 'image',
          caption: p['description'] ??
              p['alt_description'] ??
              'Beautiful photo on Unsplash 📸',
          category: _guessCategory(query),
          tags: [
            query,
            'unsplash',
            ...(p['tags'] as List? ?? [])
                .take(3)
                .map((t) => t['title']?.toString() ?? '')
                .where((t) => t.isNotEmpty)
          ],
          createdAt: DateTime.tryParse(p['created_at'] ?? '') ?? DateTime.now(),
          creatorName: user['name'] ?? 'Unsplash Photographer',
          creatorUsername: '@${user['username'] ?? 'photographer'}',
          creatorAvatar: user['profile_image']?['small'],
          likeCount: p['likes'] ?? 0,
          commentCount: (p['likes'] ?? 0) ~/ 10,
        );
      }).where((item) => item.mediaUrl.isNotEmpty).toList();
    } catch (e) {
      return [];
    }
  }

  /// Fetch editorial/curated photos from Unsplash
  Future<List<ContentItem>> fetchUnsplashEditorial({
    int perPage = 20,
  }) async {
    try {
      final uri = Uri.parse(
        'https://api.unsplash.com/photos?per_page=$perPage&order_by=popular',
      );
      final response = await http.get(uri, headers: {
        'Authorization': 'Client-ID $kUnsplashAccessKey',
      });

      if (response.statusCode != 200) return [];

      final photos = jsonDecode(response.body) as List;

      return photos.map((p) {
        final user = p['user'];
        final urls = p['urls'];
        return ContentItem(
          id: 'unsplash_${p['id']}',
          creatorId: 'unsplash_${user['id']}',
          mediaUrl: urls['regular'] ?? urls['small'] ?? '',
          mediaType: 'image',
          caption: p['description'] ??
              p['alt_description'] ??
              'Featured on Unsplash ✨',
          category: 'Photography',
          tags: ['unsplash', 'featured', 'photography'],
          createdAt: DateTime.tryParse(p['created_at'] ?? '') ?? DateTime.now(),
          creatorName: user['name'] ?? 'Unsplash Photographer',
          creatorUsername: '@${user['username'] ?? 'photographer'}',
          creatorAvatar: user['profile_image']?['small'],
          likeCount: p['likes'] ?? 0,
          commentCount: (p['likes'] ?? 0) ~/ 10,
        );
      }).where((item) => item.mediaUrl.isNotEmpty).toList();
    } catch (e) {
      return [];
    }
  }

  // ── COMBINED FEED ─────────────────────────────────────────────

  /// Returns a mixed feed of Pexels videos + Unsplash images
  /// based on a user's preferred categories
  Future<List<ContentItem>> getMixedFeed({
    List<String> preferredCategories = const [],
  }) async {
    final categories = preferredCategories.isNotEmpty
        ? preferredCategories
        : ['nature', 'technology', 'music', 'fashion', 'travel'];

    // Pick 2 random categories to query
    final queries = (categories..shuffle()).take(2).toList();

    final futures = await Future.wait([
      fetchPexelsCuratedVideos(perPage: 10),
      fetchUnsplashEditorial(perPage: 15),
      fetchPexelsVideos(query: queries[0].toLowerCase(), perPage: 8),
      fetchUnsplashImages(
          query: queries.length > 1 ? queries[1].toLowerCase() : 'lifestyle',
          perPage: 10),
    ]);

    // Merge all results and shuffle for variety
    final all = futures.expand((list) => list).toList()..shuffle();
    return all;
  }

  // ── HELPERS ───────────────────────────────────────────────────

  String _guessCategory(String query) {
    final q = query.toLowerCase();
    if (q.contains('nature') || q.contains('landscape') || q.contains('forest'))
      return 'Nature';
    if (q.contains('tech') || q.contains('computer') || q.contains('code'))
      return 'Technology';
    if (q.contains('music') || q.contains('concert') || q.contains('guitar'))
      return 'Music';
    if (q.contains('fashion') || q.contains('style') || q.contains('outfit'))
      return 'Fashion';
    if (q.contains('food') || q.contains('cooking') || q.contains('recipe'))
      return 'Food';
    if (q.contains('travel') || q.contains('city') || q.contains('street'))
      return 'Travel';
    if (q.contains('sport') || q.contains('fitness') || q.contains('gym'))
      return 'Sports';
    if (q.contains('art') || q.contains('paint') || q.contains('design'))
      return 'Art';
    return 'Photography';
  }
}
