import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/providers.dart';
import '../../models/content_item.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _selectedCategory = 'All';

  final _categories = [
    'All', 'Technology', 'Music', 'Sports', 'Fashion',
    'Nature', 'Food', 'Travel', 'Photography', 'Art',
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final explore = ref.watch(exploreProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Search bar
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: TextField(
                controller: _searchCtrl,
                style: const TextStyle(color: Colors.white),
                onChanged: (v) => setState(() => _query = v.toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Search content...',
                  hintStyle: const TextStyle(color: Color(0xFF555555)),
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: Color(0xFF555555), size: 20),
                  suffixIcon: _query.isNotEmpty
                      ? GestureDetector(
                          onTap: () {
                            _searchCtrl.clear();
                            setState(() => _query = '');
                          },
                          child: const Icon(Icons.close_rounded,
                              color: Color(0xFF555555), size: 18),
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFF111111),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: Color(0xFF222222)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: Color(0xFF6C63FF)),
                  ),
                ),
              ),
            ),

            // Category chips
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemCount: _categories.length,
                itemBuilder: (ctx, i) {
                  final cat = _categories[i];
                  final sel = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: sel
                            ? const Color(0xFF6C63FF)
                            : const Color(0xFF111111),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: sel
                              ? const Color(0xFF6C63FF)
                              : const Color(0xFF2A2A2A),
                        ),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          color: sel ? Colors.white : const Color(0xFF888888),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            // Grid
            Expanded(
              child: explore.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(
                      color: Color(0xFF6C63FF)),
                ),
                error: (e, _) => const Center(
                  child: Text('Failed to load',
                      style: TextStyle(color: Colors.white)),
                ),
                data: (items) {
                  final filtered = items.where((item) {
                    final matchQuery = _query.isEmpty ||
                        item.caption.toLowerCase().contains(_query) ||
                        item.category.toLowerCase().contains(_query) ||
                        item.tags.any((t) => t.toLowerCase().contains(_query));
                    final matchCat = _selectedCategory == 'All' ||
                        item.category == _selectedCategory;
                    return matchQuery && matchCat;
                  }).toList();

                  if (filtered.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.search_off_rounded,
                              color: Color(0xFF333333), size: 48),
                          SizedBox(height: 12),
                          Text('No content found',
                              style: TextStyle(color: Color(0xFF666666))),
                        ],
                      ),
                    );
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 2,
                      mainAxisSpacing: 2,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (ctx, i) =>
                        _GridItem(item: filtered[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridItem extends StatelessWidget {
  final ContentItem item;
  const _GridItem({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showDetail(context),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CachedNetworkImage(
            imageUrl: item.mediaUrl,
            fit: BoxFit.cover,
            placeholder: (ctx, url) =>
                Container(color: const Color(0xFF111111)),
          ),
          if (item.mediaType == 'video')
            const Positioned(
              top: 6,
              right: 6,
              child: Icon(Icons.play_circle_outline_rounded,
                  color: Colors.white70, size: 18),
            ),
          // Like count badge
          Positioned(
            bottom: 6,
            left: 6,
            child: Row(
              children: [
                const Icon(Icons.favorite_rounded,
                    color: Colors.white, size: 12),
                const SizedBox(width: 3),
                Text(
                  item.likeCount >= 1000
                      ? '${(item.likeCount / 1000).toStringAsFixed(1)}K'
                      : item.likeCount.toString(),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF111111),
      isScrollControlled: true,
      shape:
          const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        builder: (_, sc) => SingleChildScrollView(
          controller: sc,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFF333333),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              ClipRRect(
                child: CachedNetworkImage(
                  imageUrl: item.mediaUrl,
                  width: double.infinity,
                  height: 300,
                  fit: BoxFit.cover,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: const Color(0xFF6C63FF),
                        child: Text(
                          (item.creatorName ?? 'U')[0].toUpperCase(),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.creatorName ?? 'Creator',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                          Text(
                            item.creatorUsername ?? '',
                            style: const TextStyle(
                                color: Color(0xFF888888), fontSize: 12),
                          ),
                        ],
                      ),
                      const Spacer(),
                      OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF6C63FF),
                          side: const BorderSide(color: Color(0xFF6C63FF)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 6),
                        ),
                        child: const Text('Follow',
                            style: TextStyle(fontSize: 12)),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    Text(item.caption,
                        style: const TextStyle(color: Colors.white)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: item.tags
                          .map((t) => Text('#$t',
                              style: const TextStyle(
                                  color: Color(0xFF6C63FF), fontSize: 13)))
                          .toList(),
                    ),
                    const SizedBox(height: 16),
                    Row(children: [
                      const Icon(Icons.favorite_border_rounded,
                          color: Colors.white70, size: 24),
                      const SizedBox(width: 6),
                      Text('${item.likeCount}',
                          style:
                              const TextStyle(color: Colors.white70)),
                      const SizedBox(width: 20),
                      const Icon(Icons.comment_outlined,
                          color: Colors.white70, size: 24),
                      const SizedBox(width: 6),
                      Text('${item.commentCount}',
                          style:
                              const TextStyle(color: Colors.white70)),
                      const Spacer(),
                      const Icon(Icons.share_outlined,
                          color: Colors.white70, size: 24),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
