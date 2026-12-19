import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../core/theme/dsf_theme.dart';

typedef GalleryItemBuilder = Widget Function(BuildContext context, int index);

/// A reusable grid and fullscreen viewer for images, videos and documents.
class MediaGallery extends StatelessWidget {
  const MediaGallery({
    super.key,
    required this.title,
    required this.itemCount,
    required this.thumbnailBuilder,
    required this.viewerBuilder,
    this.aspectRatio,
  });

  final String title;
  final int itemCount;
  final GalleryItemBuilder thumbnailBuilder;
  final GalleryItemBuilder viewerBuilder;
  final double? aspectRatio;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    if (itemCount == 0) return const SizedBox.shrink();
    final count = itemCount > 6 ? 4 : itemCount;
    return ClipRRect(
      borderRadius: BorderRadius.circular(DsfRadii.card),
      child: AspectRatio(
        aspectRatio:
            aspectRatio ??
            (count == 1
                ? 16 / 9
                : count == 3
                ? 4 / 3
                : 1),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(1),
          itemCount: count,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: count == 1 ? 1 : 2,
            crossAxisSpacing: 2,
            mainAxisSpacing: 2,
          ),
          itemBuilder: (context, index) => InkWell(
            onTap: () => showDialog<void>(
              context: context,
              barrierColor: Colors.black87,
              builder: (_) => _GalleryViewer(
                title: title,
                itemCount: itemCount,
                initialIndex: index,
                itemBuilder: viewerBuilder,
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                thumbnailBuilder(context, index),
                if (index == count - 1 && itemCount > count)
                  ColoredBox(
                    color: Colors.black54,
                    child: Center(
                      child: Text(
                        '+${itemCount - count}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: DsfTypography.hero,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GalleryViewer extends StatefulWidget {
  const _GalleryViewer({
    required this.title,
    required this.itemCount,
    required this.initialIndex,
    required this.itemBuilder,
  });

  final String title;
  final int itemCount;
  final int initialIndex;
  final GalleryItemBuilder itemBuilder;

  @override
  State<_GalleryViewer> createState() => _GalleryViewerState();
}

class _GalleryViewerState extends State<_GalleryViewer> {
  late int index = widget.initialIndex;
  late final PageController controller = PageController(initialPage: index);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void move(int delta) {
    final target = index + delta;
    if (target < 0 || target >= widget.itemCount) return;
    controller.animateToPage(
      target,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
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
                  '${index + 1}/${widget.itemCount}',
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
                    controller: controller,
                    itemCount: widget.itemCount,
                    onPageChanged: (page) => setState(() => index = page),
                    itemBuilder: widget.itemBuilder,
                  ),
                  if (index > 0)
                    Positioned(
                      left: 8,
                      child: arrow(Icons.chevron_left, () => move(-1)),
                    ),
                  if (index < widget.itemCount - 1)
                    Positioned(
                      right: 8,
                      child: arrow(Icons.chevron_right, () => move(1)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget arrow(IconData icon, VoidCallback onPressed) => Material(
    color: Colors.black45,
    shape: const CircleBorder(),
    child: IconButton(
      onPressed: onPressed,
      icon: Icon(icon, color: Colors.white, size: 34),
      tooltip: icon == Icons.chevron_left
          ? tr("Previous media")
          : tr("Next media"),
    ),
  );
}
