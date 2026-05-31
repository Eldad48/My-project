class ContentItem {
  final String id;
  final String creatorId;
  final String mediaUrl;
  final String mediaType;
  final String caption;
  final String category;
  final List<String> tags;
  final DateTime createdAt;
  final String? creatorName;
  final String? creatorUsername;
  final String? creatorAvatar;
  final String? thumbnailUrl;
  bool isLiked;
  int likeCount;
  int commentCount;

  ContentItem({
    required this.id,
    required this.creatorId,
    required this.mediaUrl,
    required this.mediaType,
    required this.caption,
    required this.category,
    required this.tags,
    required this.createdAt,
    this.creatorName,
    this.creatorUsername,
    this.creatorAvatar,
    this.thumbnailUrl,
    this.isLiked = false,
    this.likeCount = 0,
    this.commentCount = 0,
  });

  factory ContentItem.fromMap(Map<String, dynamic> map) {
    final profile = map['profiles'] as Map<String, dynamic>?;
    return ContentItem(
      id: map['id'] ?? '',
      creatorId: map['creator_id'] ?? '',
      mediaUrl: map['media_url'] ?? '',
      mediaType: map['media_type'] ?? 'image',
      caption: map['caption'] ?? '',
      category: map['category'] ?? '',
      tags: List<String>.from(map['tags'] ?? []),
      createdAt: DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
      creatorName: profile?['full_name'],
      creatorUsername: profile?['username'],
      creatorAvatar: profile?['avatar_url'],
      isLiked: map['is_liked'] ?? false,
      likeCount: map['like_count'] ?? 0,
      commentCount: map['comment_count'] ?? 0,
    );
  }
}

List<ContentItem> get demoFeedItems => [
      ContentItem(
        id: 'demo-1', creatorId: 'demo',
        mediaUrl: 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800',
        mediaType: 'image', caption: 'Mountain peaks at sunrise 🏔️',
        category: 'Nature', tags: ['mountain', 'sunrise'],
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        creatorName: 'Alex Johnson', creatorUsername: '@alexj', likeCount: 1243, commentCount: 87,
      ),
      ContentItem(
        id: 'demo-2', creatorId: 'demo',
        mediaUrl: 'https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?w=800',
        mediaType: 'image', caption: 'Live music energy 🎸',
        category: 'Music', tags: ['music', 'concert'],
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        creatorName: 'Music World', creatorUsername: '@musicworld', likeCount: 2891, commentCount: 214,
      ),
      ContentItem(
        id: 'demo-3', creatorId: 'demo',
        mediaUrl: 'https://images.unsplash.com/photo-1518770660439-4636190af475?w=800',
        mediaType: 'image', caption: 'Tech trends shaping 2025 🤖',
        category: 'Technology', tags: ['tech', 'ai'],
        createdAt: DateTime.now().subtract(const Duration(hours: 8)),
        creatorName: 'Tech Insights', creatorUsername: '@techinsights', likeCount: 4102, commentCount: 341,
      ),
      ContentItem(
        id: 'demo-4', creatorId: 'demo',
        mediaUrl: 'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=800',
        mediaType: 'image', caption: 'Street style drop 👟',
        category: 'Fashion', tags: ['fashion', 'style'],
        createdAt: DateTime.now().subtract(const Duration(hours: 12)),
        creatorName: 'Style House', creatorUsername: '@stylehouse', likeCount: 3720, commentCount: 189,
      ),
      ContentItem(
        id: 'demo-5', creatorId: 'demo',
        mediaUrl: 'https://images.unsplash.com/photo-1524178232363-1fb2b075b655?w=800',
        mediaType: 'image', caption: 'Golden hour in the city 🌆',
        category: 'Photography', tags: ['photography', 'city'],
        createdAt: DateTime.now().subtract(const Duration(hours: 16)),
        creatorName: 'Urban Lens', creatorUsername: '@urbanlens', likeCount: 5500, commentCount: 412,
      ),
      ContentItem(
        id: 'demo-6', creatorId: 'demo',
        mediaUrl: 'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=800',
        mediaType: 'image', caption: 'Food art 🍜',
        category: 'Food', tags: ['food', 'cooking'],
        createdAt: DateTime.now().subtract(const Duration(hours: 20)),
        creatorName: 'Chef Studio', creatorUsername: '@chefstudio', likeCount: 6210, commentCount: 528,
      ),
    ];
