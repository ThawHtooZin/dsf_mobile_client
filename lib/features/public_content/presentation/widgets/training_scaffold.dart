import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
    return Scaffold(
      appBar: AppBar(
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(backPath);
            }
          },
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(top: false, child: body),
      bottomNavigationBar: HomeBottomNavigation(
        currentIndex: -1,
        onTap: (index) {
          if (index == 0) context.go('/home');
          if (index == 1) context.go('/shop');
        },
      ),
    );
  }
}

Widget trainingUnavailableMedia() {
  return Container(
    key: const ValueKey('training-media-unavailable'),
    color: DsfColors.background,
    child: const AspectRatio(
      aspectRatio: 16 / 9,
      child: Center(child: Text('Video unavailable')),
    ),
  );
}
