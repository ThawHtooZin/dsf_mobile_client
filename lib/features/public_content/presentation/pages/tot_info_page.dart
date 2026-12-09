import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../widgets/training_scaffold.dart';

class TotInfoPage extends StatelessWidget {
  const TotInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const TrainingScaffold(
      title: 'ToT',
      backPath: '/more',
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(DsfSpacing.xl),
          child: Text('Profile information will be added soon.'),
        ),
      ),
    );
  }
}
