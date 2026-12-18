import 'package:dsf_mobile_client/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../../shared/widgets/dsf_asset_image.dart';

class HomeHeroBanner extends StatelessWidget {
  const HomeHeroBanner({super.key});

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(DsfRadii.group),
      child: AspectRatio(
        aspectRatio: 2.1,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DsfAssetImage(
              assetName: 'assets/images/home_hero.jpeg',
              width: double.infinity,
              height: double.infinity,
              semanticLabel: tr("DSF Home hero image"),
            ),
            Positioned(
              bottom: DsfSpacing.sm,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 20,
                  height: 4,
                  decoration: BoxDecoration(
                    color: DsfColors.primary,
                    borderRadius: BorderRadius.circular(DsfRadii.pill),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
