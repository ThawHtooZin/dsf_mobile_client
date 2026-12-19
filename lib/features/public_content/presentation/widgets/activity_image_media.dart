import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../../shared/widgets/deadline_loading_indicator.dart';

class ActivityImageMedia extends StatelessWidget {
  const ActivityImageMedia({required this.url, super.key});

  final String url;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(DsfRadii.card),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Image.network(
          url,
          fit: BoxFit.contain,
          frameBuilder: (context, child, frame, synchronous) {
            if (synchronous || frame != null) return child;
            return ColoredBox(
              color: DsfColors.background,
              child: DeadlineLoadingIndicator(key: ValueKey(url)),
            );
          },
          errorBuilder: (_, _, _) => ColoredBox(
            color: DsfColors.background,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.broken_image_outlined, size: 38),
                  SizedBox(height: DsfSpacing.xs),
                  Text(tr("Image unavailable")),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
