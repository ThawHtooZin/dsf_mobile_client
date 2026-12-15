import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../auth/domain/failures/auth_failure.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../../ecommerce/presentation/providers/ecommerce_providers.dart';
import '../models/more_menu_content.dart';
import '../widgets/more_menu_group.dart';
import '../widgets/more_profile_card.dart';

class MorePage extends ConsumerWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final user = authState.asData?.value;
    final cartState = ref.watch(cartStateProvider);
    final inbox = ref.watch(notificationInboxProvider);
    final content = MoreMenuContent.preview.forSession(
      notificationCount: inbox.unreadCount,
      hasUnreadNotifications: inbox.hasUnread,
      isLoggedIn: user != null,
      cartItemCount: cartState.asData?.value.itemCount ?? 0,
      authReady: !authState.isLoading && !authState.hasError,
    );
    final profileError = authState.hasError
        ? _errorMessage(authState.error!)
        : null;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: DsfColors.primary,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: Column(
          children: [
            ColoredBox(
              color: DsfColors.primary,
              child: SafeArea(
                bottom: false,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 52),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: DsfSpacing.xs,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          key: const ValueKey('more-back-button'),
                          tooltip: 'Back to Home',
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/home');
                            }
                          },
                          icon: const Icon(
                            Icons.chevron_left,
                            color: Colors.white,
                            size: 27,
                          ),
                        ),
                        const Expanded(
                          child: Text(
                            'ဓမ္မစကူးလ် ဖောင်ဒေးရှင်း(ဗဟိုရုံး)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: DsfSpacing.lg),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        key: const ValueKey('more-content-scroll'),
                        padding: const EdgeInsets.fromLTRB(
                          DsfSpacing.sm,
                          DsfSpacing.sm,
                          DsfSpacing.sm,
                          DsfSpacing.sm,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            MoreProfileCard(
                              userName: user?.name,
                              isLoggedIn: user != null,
                              isLoading: authState.isLoading,
                              errorMessage: profileError,
                              onSignIn: () => context.push('/sign-in'),
                              onRegister: () => context.push('/register'),
                              onSignOut: () => _signOut(context, ref),
                              onRetry: () {
                                ref.read(authStateProvider.notifier).refresh();
                              },
                            ),
                            const SizedBox(height: DsfSpacing.md),
                            for (
                              var index = 0;
                              index < content.groups.length;
                              index++
                            ) ...[
                              if (index > 0)
                                const SizedBox(height: DsfSpacing.sm),
                              MoreMenuGroupWidget(
                                group: content.groups[index],
                                onItemSelected: (item) {
                                  final route = item.routePath;
                                  if (route != null) {
                                    context.push(route);
                                  }
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: DsfSpacing.sm,
                        vertical: DsfSpacing.xs,
                      ),
                      child: Text(
                        'v1.2.0 • Dhamma School Foundation',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: DsfColors.mutedText,
                          fontSize: 9,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(authStateProvider.notifier).signOut();
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_errorMessage(error))));
    }
  }

  String _errorMessage(Object error) {
    if (error is AuthFailure) {
      return error.message;
    }
    if (error is FormatException) {
      return error.message.toString();
    }
    return error.toString();
  }
}
