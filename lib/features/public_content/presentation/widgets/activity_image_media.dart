import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';

class ActivityImageMedia extends StatelessWidget {
  const ActivityImageMedia({required this.url, super.key});

  final String url;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(DsfRadii.card),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Image.network(
          url,
          fit: BoxFit.contain,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const ColoredBox(
              color: DsfColors.background,
              child: Center(child: CircularProgressIndicator()),
            );
          },
          errorBuilder: (_, _, _) => const ColoredBox(
            color: DsfColors.background,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.broken_image_outlined, size: 38),
                  SizedBox(height: DsfSpacing.xs),
                  Text('Image unavailable'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
