import 'package:flutter/material.dart';

import '../../core/theme/dsf_theme.dart';

class DsfAssetImage extends StatelessWidget {
  const DsfAssetImage({
    required this.assetName,
    required this.width,
    required this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
    this.semanticLabel,
    super.key,
  });

  final String? assetName;
  final double width;
  final double height;
  final BoxFit fit;
  final BorderRadiusGeometry borderRadius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final image = ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        width: width,
        height: height,
        child: assetName == null
            ? _placeholder()
            : Image.asset(
                assetName!,
                width: width,
                height: height,
                fit: fit,
                excludeFromSemantics: true,
                frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                  if (wasSynchronouslyLoaded || frame != null) {
                    return child;
                  }
                  return _placeholder();
                },
                errorBuilder: (context, error, stackTrace) => _placeholder(),
              ),
      ),
    );

    if (semanticLabel == null) {
      return ExcludeSemantics(child: image);
    }

    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(child: image),
    );
  }

  Widget _placeholder() {
    return const ColoredBox(
      color: DsfColors.background,
      child: Center(
        child: Icon(Icons.image_outlined, color: DsfColors.mutedText),
      ),
    );
  }
}
