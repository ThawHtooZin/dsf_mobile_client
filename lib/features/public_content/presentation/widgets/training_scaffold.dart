import 'package:dsf_mobile_client/core/navigation/main_tab_shell.dart';
import 'package:dsf_mobile_client/core/navigation/page_back.dart';
import 'package:dsf_mobile_client/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../home/presentation/widgets/home_bottom_navigation.dart';

class TrainingScaffold extends StatelessWidget {
  const TrainingScaffold({
    required this.title,
    required this.backPath,
    required this.body,
    super.key,
  });

  final String title;
  final String backPath;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return PageBackScope(
      fallback: backPath,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tr(title), maxLines: 1, overflow: TextOverflow.ellipsis),
          leading: PageBackButton(fallback: backPath),
        ),
        body: SafeArea(top: false, child: body),
        bottomNavigationBar: HomeBottomNavigation(
          currentIndex: -1,
          onTap: (index) {
            if (index == 0) MainTabs.home(context);
            if (index == 1) MainTabs.shop(context);
          },
        ),
      ),
    );
  }
}

Widget trainingUnavailableMedia() {
  return Container(
    key: const ValueKey('training-media-unavailable'),
    color: DsfColors.background,
    child: AspectRatio(
      aspectRatio: 16 / 9,
      child: Center(child: Text(tr("Video unavailable"))),
    ),
  );
}
