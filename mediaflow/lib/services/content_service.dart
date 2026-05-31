import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/content_item.dart';

class ContentService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final _uuid = const Uuid();

  /// Fetch personalised feed for current user
  Future<List<ContentItem>> getFeed({int limit = 20}) async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null) return [];

    // Fetch content ordered by recent + random to simulate recommendation
    final data = await _supabase
        .from('content')
        .select('*, profiles(full_name, username, avatar_url)')
        .neq('creator_id', uid)
        .order('created_at', ascending: false)
        .limit(limit);

    return (data as List).map((e) => ContentItem.fromMap(e)).toList();
  }

  /// Fetch all content for explore (images + videos)
  Future<List<ContentItem>> getExploreContent({int limit = 40}) async {
    final data = await _supabase
        .from('content')
        .select('*, profiles(full_name, username, avatar_url)')
        .order('created_at', ascending: false)
        .limit(limit);

    return (data as List).map((e) => ContentItem.fromMap(e)).toList();
  }

  /// Fetch content from followed creators
  Future<List<ContentItem>> getSubscriptionFeed() async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null) return [];

    final follows = await _supabase
        .from('follows')
        .select('following_id')
        .eq('follower_id', uid);

    final followingIds =
        (follows as List).map((f) => f['following_id'] as String).toList();
    if (followingIds.isEmpty) return [];

    final data = await _supabase
        .from('content')
        .select('*, profiles(full_name, username, avatar_url)')
        .inFilter('creator_id', followingIds)
        .order('created_at', ascending: false)
        .limit(30);

    return (data as List).map((e) => ContentItem.fromMap(e)).toList();
  }

  /// Log an interaction
  Future<void> logInteraction({
    required String contentId,
    required String type, // like, view, skip, share, comment
    int? watchDurationSeconds,
  }) async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null) return;
    await _supabase.from('interactions').insert({
      'user_id': uid,
      'content_id': contentId,
      'interaction_type': type,
      if (watchDurationSeconds != null)
        'watch_duration_seconds': watchDurationSeconds,
    });
  }

  /// Toggle like
  Future<bool> toggleLike(String contentId) async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null) return false;

    final existing = await _supabase
        .from('interactions')
        .select()
        .eq('user_id', uid)
        .eq('content_id', contentId)
        .eq('interaction_type', 'like')
        .maybeSingle();

    if (existing != null) {
      await _supabase
          .from('interactions')
          .delete()
          .eq('user_id', uid)
          .eq('content_id', contentId)
          .eq('interaction_type', 'like');
      return false;
    } else {
      await logInteraction(contentId: contentId, type: 'like');
      return true;
    }
  }

  /// Upload media content
  Future<ContentItem?> uploadContent({
    required File file,
    required String caption,
    required String category,
    required List<String> tags,
    required String mediaType,
  }) async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null) return null;

    final fileExt = file.path.split('.').last;
    final fileName = '${_uuid.v4()}.$fileExt';
    final storagePath = '$uid/$fileName';

    await _supabase.storage.from('media').upload(storagePath, file);

    final mediaUrl =
        _supabase.storage.from('media').getPublicUrl(storagePath);

    final data = await _supabase
        .from('content')
        .insert({
          'creator_id': uid,
          'media_url': mediaUrl,
          'media_type': mediaType,
          'caption': caption,
          'category': category,
          'tags': tags,
        })
        .select('*, profiles(full_name, username, avatar_url)')
        .single();

    return ContentItem.fromMap(data);
  }

  /// Follow / unfollow a creator
  Future<bool> toggleFollow(String creatorId) async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null) return false;

    final existing = await _supabase
        .from('follows')
        .select()
        .eq('follower_id', uid)
        .eq('following_id', creatorId)
        .maybeSingle();

    if (existing != null) {
      await _supabase
          .from('follows')
          .delete()
          .eq('follower_id', uid)
          .eq('following_id', creatorId);
      return false;
    } else {
      await _supabase
          .from('follows')
          .insert({'follower_id': uid, 'following_id': creatorId});
      return true;
    }
  }

  /// Get user's own profile content
  Future<List<ContentItem>> getUserContent(String userId) async {
    final data = await _supabase
        .from('content')
        .select('*, profiles(full_name, username, avatar_url)')
        .eq('creator_id', userId)
        .order('created_at', ascending: false);
    return (data as List).map((e) => ContentItem.fromMap(e)).toList();
  }
}
