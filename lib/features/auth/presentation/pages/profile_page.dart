import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../providers/auth_state_provider.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: auth.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: TextButton(
            onPressed: () => ref.read(authStateProvider.notifier).refresh(),
            child: const Text('Retry loading profile'),
          ),
        ),
        data: (user) {
          if (user == null) {
            return Center(
              child: FilledButton(
                onPressed: () => context.go('/sign-in?next=%2Fprofile'),
                child: const Text('Sign In'),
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
              Text('Name', style: Theme.of(context).textTheme.labelLarge),
              SelectableText(user.name, key: const ValueKey('profile-name')),
              const Divider(height: 28),
              Text('Email', style: Theme.of(context).textTheme.labelLarge),
              SelectableText(user.email, key: const ValueKey('profile-email')),
            ],
          );
        },
      ),
    );
  }
}
