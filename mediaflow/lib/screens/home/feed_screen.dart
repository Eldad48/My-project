import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/providers.dart';
import '../../models/content_item.dart';
import '../../services/content_service.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  final _pageCtrl = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(feedProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _TabBtn(label: 'Following', selected: false, onTap: () {}),
            const SizedBox(width: 20),
            _TabBtn(label: 'For You', selected: true, onTap: () {}),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: feed.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
        ),
        error: (e, _) => Center(
          child: Text('Failed to load feed',
              style: const TextStyle(color: Colors.white)),
        ),
        data: (items) => PageView.builder(
          controller: _pageCtrl,
          scrollDirection: Axis.vertical,
          itemCount: items.length,
          onPageChanged: (i) {
            setState(() => _currentPage = i);
            // Log view interaction
            try {
              ref
                  .read(contentServiceProvider)
                  .logInteraction(contentId: items[i].id, type: 'view');
            } catch (_) {}
          },
          itemBuilder: (ctx, i) => _FeedCard(item: items[i]),
        ),
      ),
    );
  }
}

class _TabBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TabBtn(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : Colors.white54,
              fontSize: 15,
              fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
            ),
          ),
          if (selected)
            Container(
              margin: const EdgeInsets.only(top: 3),
              height: 2,
              width: 24,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    );
  }
}

class _FeedCard extends ConsumerStatefulWidget {
  final ContentItem item;
  const _FeedCard({required this.item});

  @override
  ConsumerState<_FeedCard> createState() => _FeedCardState();
}

class _FeedCardState extends ConsumerState<_FeedCard> {
  late bool _liked;
  late int _likes;

  @override
  void initState() {
    super.initState();
    _liked = widget.item.isLiked;
    _likes = widget.item.likeCount;
  }

  Future<void> _toggleLike() async {
    setState(() {
      _liked = !_liked;
      _likes += _liked ? 1 : -1;
    });
    try {
      await ref
          .read(contentServiceProvider)
          .toggleLike(widget.item.id);
    } catch (_) {}
  }

  String _formatNumber(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Background media
        CachedNetworkImage(
          imageUrl: widget.item.mediaUrl,
          fit: BoxFit.cover,
          placeholder: (ctx, url) => Container(color: const Color(0xFF111111)),
          errorWidget: (ctx, url, e) => Container(
            color: const Color(0xFF111111),
            child: const Icon(Icons.broken_image_outlined,
                color: Colors.white24, size: 48),
          ),
        ),

        // Gradient overlay bottom
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: 300,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.85),
                ],
              ),
            ),
          ),
        ),

        // Right side actions
        Positioned(
          right: 12,
          bottom: 100,
          child: Column(
            children: [
              _ActionBtn(
                icon: _liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                label: _formatNumber(_likes),
                color: _liked ? const Color(0xFFFF3B3B) : Colors.white,
                onTap: _toggleLike,
              ),
              const SizedBox(height: 20),
              _ActionBtn(
                icon: Icons.comment_outlined,
                label: _formatNumber(widget.item.commentCount),
                onTap: () {},
              ),
              const SizedBox(height: 20),
              _ActionBtn(
                icon: Icons.share_outlined,
                label: 'Share',
                onTap: () {
                  try {
                    ref.read(contentServiceProvider).logInteraction(
                        contentId: widget.item.id, type: 'share');
                  } catch (_) {}
                },
              ),
              const SizedBox(height: 20),
              // Rotating avatar
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  color: const Color(0xFF6C63FF),
                ),
                child: widget.item.creatorAvatar != null
                    ? ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: widget.item.creatorAvatar!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Center(
                        child: Text(
                          (widget.item.creatorName ?? 'U')[0].toUpperCase(),
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                        ),
                      ),
              ),
            ],
          ),
        ),

        // Bottom info
        Positioned(
          left: 16,
          right: 80,
          bottom: 90,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.item.creatorName ?? '@creator',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15),
              ),
              const SizedBox(height: 6),
              Text(
                widget.item.caption,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              // Category badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF6C63FF).withOpacity(0.25),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: const Color(0xFF6C63FF).withOpacity(0.5)),
                ),
                child: Text(
                  widget.item.category,
                  style: const TextStyle(
                      color: Color(0xFFBBB7FF), fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 4),
          Text(label,
              style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
