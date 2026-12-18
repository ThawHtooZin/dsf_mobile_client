import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/theme/dsf_theme.dart';
import '../../../../shared/widgets/deadline_loading_indicator.dart';
import '../../domain/media/public_image_url.dart';

class PublicContentImage extends ConsumerWidget {
  const PublicContentImage({
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.loadingBuilder,
    this.errorBuilder,
    super.key,
  });

  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final ImageLoadingBuilder? loadingBuilder;
  final ImageErrorWidgetBuilder? errorBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apiBaseUrl = ref.watch(apiConfigProvider).apiBaseUrl;
    final resolvedUrl = PublicImageUrl.resolve(url, apiBaseUrl: apiBaseUrl);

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
