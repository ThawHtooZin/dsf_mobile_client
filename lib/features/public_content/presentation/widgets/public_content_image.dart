import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/theme/dsf_theme.dart';
import '../../../../shared/widgets/deadline_loading_indicator.dart';
import '../../domain/media/public_image_url.dart';

final _homeThumbnailCache = CacheManager(
  Config(
    'homePreviewThumbnails',
    stalePeriod: const Duration(days: 30),
    maxNrOfCacheObjects: 24,
  ),
);

class PublicContentImage extends ConsumerWidget {
  const PublicContentImage({
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.placeholder,
    this.loadingBuilder,
    this.errorBuilder,
    this.cacheImage = false,
    super.key,
  });

  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget? placeholder;
  final ImageLoadingBuilder? loadingBuilder;
  final ImageErrorWidgetBuilder? errorBuilder;
  final bool cacheImage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apiBaseUrl = ref.watch(apiConfigProvider).apiBaseUrl;
    final resolvedUrl = PublicImageUrl.resolve(url, apiBaseUrl: apiBaseUrl);

    if (cacheImage) {
      return CachedNetworkImage(
        imageUrl: resolvedUrl,
        cacheManager: _homeThumbnailCache,
        fit: fit,
        width: width,
        height: height,
        placeholder: (context, url) =>
            placeholder ??
            ColoredBox(
              color: DsfColors.background,
              child: DeadlineLoadingIndicator(key: ValueKey(url)),
            ),
        errorWidget: (context, url, error) =>
            errorBuilder?.call(context, error, null) ??
            const ColoredBox(
              color: DsfColors.background,
              child: Center(child: Icon(Icons.image_not_supported_outlined)),
            ),
      );
    }

    return Image.network(
      resolvedUrl,
      fit: fit,
      width: width,
      height: height,
      loadingBuilder: loadingBuilder,
      frameBuilder: (context, child, frame, synchronous) {
        if (synchronous || frame != null || loadingBuilder != null) {
          return child;
        }
        if (placeholder != null) return placeholder!;
        return ColoredBox(
          color: DsfColors.background,
          child: DeadlineLoadingIndicator(key: ValueKey(resolvedUrl)),
        );
      },
      errorBuilder:
          errorBuilder ??
          (_, _, _) => const ColoredBox(
            color: DsfColors.background,
            child: Center(child: Icon(Icons.image_not_supported_outlined)),
          ),
    );
  }
}
