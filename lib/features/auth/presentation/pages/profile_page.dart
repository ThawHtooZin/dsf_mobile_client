import 'package:dhamma_school_foundation/core/navigation/page_links.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:dhamma_school_foundation/core/navigation/page_back.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../providers/auth_state_provider.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    watchLocale(context);
    final auth = ref.watch(authStateProvider);
    return PageBackScope(
      fallback: '/more',
      child: Scaffold(
        appBar: AppBar(
          leading: const PageBackButton(fallback: '/more'),
          title: Text(tr("Profile")),
        ),
        body: auth.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: TextButton(
              onPressed: () => ref.read(authStateProvider.notifier).refresh(),
              child: Text(tr("Retry loading profile")),
            ),
          ),
          data: (user) {
            if (user == null) {
              return Center(
                child: FilledButton(
                  onPressed: () =>
                      PageLinks.open(context, '/sign-in?next=%2Fprofile'),
                  child: Text(tr("Sign In")),
                ),
              );
            }
            return ListView(
              padding: const EdgeInsets.all(DsfSpacing.lg),
              children: [
                const CircleAvatar(
                  radius: 36,
                  child: Icon(Icons.person_outline, size: 38),
                ),
                const SizedBox(height: DsfSpacing.lg),
                Text(tr("Name"), style: Theme.of(context).textTheme.labelLarge),
                SelectableText(user.name, key: const ValueKey('profile-name')),
                const Divider(height: 28),
                Text(
                  tr("Email"),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                SelectableText(
                  user.email,
                  key: const ValueKey('profile-email'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
