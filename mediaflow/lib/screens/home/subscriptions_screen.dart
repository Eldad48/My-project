import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/providers.dart';
import '../../models/content_item.dart';
import 'package:timeago/timeago.dart' as timeago;

// Demo creators for the horizontal creator row
const _demoCreators = [
  ('Alex J.', 'https://i.pravatar.cc/150?img=1'),
  ('Music W.', 'https://i.pravatar.cc/150?img=2'),
  ('Tech I.', 'https://i.pravatar.cc/150?img=3'),
  ('Style H.', 'https://i.pravatar.cc/150?img=4'),
  ('Urban L.', 'https://i.pravatar.cc/150?img=5'),
  ('Chef S.', 'https://i.pravatar.cc/150?img=6'),
];

class SubscriptionsScreen extends ConsumerWidget {
  const SubscriptionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subs = ref.watch(subscriptionsProvider);
    // Fallback to explore content for demo
    final explore = ref.watch(exploreProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // App bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    const Text(
                      'Subscriptions',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.notifications_none_rounded,
                          color: Colors.white),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),

            // Horizontal creator avatar row (YouTube-style)
            SliverToBoxAdapter(
              child: SizedBox(
                height: 90,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                  separatorBuilder: (_, __) => const SizedBox(width: 16),
                  itemCount: _demoCreators.length,
                  itemBuilder: (ctx, i) {
                    final (name, avatar) = _demoCreators[i];
                    return Column(
                      children: [
                        Stack(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: const Color(0xFF6C63FF), width: 2),
                              ),
                              child: ClipOval(
                                child: Image.network(avatar,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        Container(color: const Color(0xFF6C63FF))),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                width: 16,
                                height: 16,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF6C63FF),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.add,
                                    color: Colors.white, size: 10),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          name,
                          style: const TextStyle(
                              color: Color(0xFF999999), fontSize: 10),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

            const SliverToBoxAdapter(
              child: Divider(color: Color(0xFF1A1A1A), height: 1),
            ),

            // Content list
            subs.when(
              loading: () => const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(top: 100),
                  child: Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFF6C63FF)),
                  ),
                ),
              ),
              error: (_, __) => explore.maybeWhen(
                data: (items) => _buildList(items),
                orElse: () => const SliverToBoxAdapter(child: SizedBox()),
              ),
              data: (items) => items.isEmpty
                  ? explore.maybeWhen(
                      data: (exploreItems) => _buildList(exploreItems),
                      orElse: () => const SliverToBoxAdapter(
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.only(top: 80),
                            child: Column(
                              children: [
                                Icon(Icons.subscriptions_outlined,
                                    color: Color(0xFF333333), size: 48),
                                SizedBox(height: 12),
                                Text(
                                  'Follow creators to see their content here',
                                  style: TextStyle(color: Color(0xFF666666)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                  : _buildList(items),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<ContentItem> items) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (ctx, i) => _SubItem(item: items[i]),
        childCount: items.length,
      ),
    );
  }
}

class _SubItem extends StatelessWidget {
  final ContentItem item;
  const _SubItem({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: item.mediaUrl,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  placeholder: (_, __) =>
                      Container(height: 200, color: const Color(0xFF111111)),
                ),
                if (item.mediaType == 'video')
                  Positioned.fill(
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.play_arrow_rounded,
                            color: Colors.white, size: 30),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Meta
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFF6C63FF),
                child: Text(
                  (item.creatorName ?? 'U')[0].toUpperCase(),
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.caption,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item.creatorName ?? 'Creator'} • ${timeago.format(item.createdAt)}',
                      style: const TextStyle(
                          color: Color(0xFF666666), fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.more_vert_rounded,
                  color: Color(0xFF555555), size: 20),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFF111111), height: 1),
        ],
      ),
    );
  }
}
