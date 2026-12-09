import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../domain/entities/public_content_models.dart';
import '../../domain/media/youtube_media.dart';
import 'activity_youtube_media.dart';
import 'public_content_image.dart';

class PublicContentMediaGallery extends StatelessWidget {
  const PublicContentMediaGallery({required this.items, required this.title, super.key});
  final List<ContentMediaItem> items;
  final String title;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    if (items.length == 1 &&
        items.first.kind == 'video' &&
        YouTubeMedia.videoIdFrom(items.first.url) != null) {
      return ActivityYouTubeMedia(source: items.first.url);
    }
    final shown = items.length > 6 ? items.take(4).toList() : items;
    final count = shown.length;
    return ClipRRect(
      borderRadius: BorderRadius.circular(DsfRadii.card),
      child: AspectRatio(
        aspectRatio: count == 1 ? 16 / 9 : count == 3 ? 4 / 3 : 1,
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(1),
          itemCount: count,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: count == 1 ? 1 : 2,
            crossAxisSpacing: 2,
            mainAxisSpacing: 2,
          ),
          itemBuilder: (context, index) {
            final item = shown[index];
            return InkWell(
              onTap: () => showDialog<void>(context: context, barrierColor: Colors.black87, builder: (_) => _MediaViewer(items: items, index: index, title: title)),
              child: Stack(fit: StackFit.expand, children: [
                _tile(item),
                if (item.kind == 'video') const Center(child: Icon(Icons.play_circle_fill, size: 48, color: Colors.white)),
                if (index == count - 1 && items.length > count)
                  ColoredBox(color: Colors.black54, child: Center(child: Text('+${items.length - count}', style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)))),
              ]),
            );
          },
        ),
      ),
    );
  }

  Widget _tile(ContentMediaItem item) {
    if (item.kind == 'image' && item.url != null) {
      return PublicContentImage(url: item.url!, fit: BoxFit.cover);
    }
    final videoId = item.kind == 'video' ? YouTubeMedia.videoIdFrom(item.url) : null;
    if (videoId != null) {
      return PublicContentImage(
        url: 'https://img.youtube.com/vi/$videoId/hqdefault.jpg',
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const ColoredBox(color: DsfColors.background),
      );
    }
    return const ColoredBox(color: DsfColors.background, child: Center(child: Icon(Icons.perm_media_outlined, color: DsfColors.mutedText)));
  }
}

class _MediaViewer extends StatefulWidget {
  const _MediaViewer({required this.items, required this.index, required this.title});
  final List<ContentMediaItem> items;
  final int index;
  final String title;
  @override
  State<_MediaViewer> createState() => _MediaViewerState();
}

class _MediaViewerState extends State<_MediaViewer> {
  late int index = widget.index;
  late final PageController _pageController = PageController(initialPage: widget.index);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _move(int delta) {
    final target = index + delta;
    if (target < 0 || target >= widget.items.length) return;
    _pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
                Expanded(
                  child: Text(
                    widget.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                Text(
                  '${index + 1}/${widget.items.length}',
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(width: 16),
              ],
            ),
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PageView.builder(
                    controller: _pageController,
                    itemCount: widget.items.length,
                    onPageChanged: (page) => setState(() => index = page),
                    itemBuilder: (context, page) => _viewerItem(widget.items[page]),
                  ),
                  if (index > 0)
                    Positioned(
                      left: 8,
                      child: _arrow(Icons.chevron_left, () => _move(-1)),
                    ),
                  if (index < widget.items.length - 1)
                    Positioned(
                      right: 8,
                      child: _arrow(Icons.chevron_right, () => _move(1)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _viewerItem(ContentMediaItem item) {
    if (item.kind == 'image' && item.url != null) {
      return Center(
        child: InteractiveViewer(
          child: PublicContentImage(url: item.url!, fit: BoxFit.contain),
        ),
      );
    }
    if (item.kind == 'video' && YouTubeMedia.videoIdFrom(item.url) != null) {
      return Center(
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: ActivityYouTubeMedia(source: item.url),
        ),
      );
    }
    return const Center(
      child: Text('Media unavailable', style: TextStyle(color: Colors.white)),
    );
  }

  Widget _arrow(IconData icon, VoidCallback onPressed) => Material(
    color: Colors.black45,
    shape: const CircleBorder(),
    child: IconButton(
      onPressed: onPressed,
      icon: Icon(icon, color: Colors.white, size: 34),
      tooltip: icon == Icons.chevron_left ? 'Previous media' : 'Next media',
    ),
  );
}
