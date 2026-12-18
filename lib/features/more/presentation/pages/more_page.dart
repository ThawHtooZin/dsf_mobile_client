import 'package:dsf_mobile_client/core/navigation/page_links.dart';
import 'package:dsf_mobile_client/core/navigation/page_back.dart';
import 'package:dsf_mobile_client/core/navigation/main_tab_shell.dart';
import 'package:dsf_mobile_client/core/localization/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../auth/domain/failures/auth_failure.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../home/presentation/widgets/tab_swipe_region.dart';
import '../models/more_menu_content.dart';
import '../widgets/more_menu_group.dart';
import '../widgets/more_profile_card.dart';

class MorePage extends ConsumerWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    watchLocale(context);
    final authState = ref.watch(authStateProvider);
    final user = authState.asData?.value;
    final content = MoreMenuContent.preview.forSession(
      isLoggedIn: user != null,
      authReady: !authState.isLoading && !authState.hasError,
    );
    final profileError = authState.hasError
        ? _errorMessage(authState.error!)
        : null;

    return PageBackScope(
      fallback: '/home',
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: DsfColors.primary,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: TabSwipeRegion(
          onSwipeRight: () {
            if (context.canPop()) {
              context.pop();
            } else {
              MainTabs.home(context);
            }
          },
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
                              tooltip: tr('Back'),
                              onPressed: () {
                                if (context.canPop()) {
                                  context.pop();
                                } else {
                                  MainTabs.home(context);
                                }
                              },
                              icon: const Icon(
                                Icons.chevron_left,
                                color: Colors.white,
                                size: 27,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                tr('ပိုမို'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: DsfTypography.title,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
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
                              DsfSpacing.lg,
                              DsfSpacing.lg,
                              DsfSpacing.lg,
                              DsfSpacing.xl,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                MoreProfileCard(
                                  userName: user?.name,
                                  isLoggedIn: user != null,
                                  isLoading: authState.isLoading,
                                  errorMessage: profileError,
                                  onSignIn: () =>
                                      PageLinks.open(context, '/sign-in'),
                                  onRegister: () =>
                                      PageLinks.open(context, '/register'),
                                  onSignOut: () => _signOut(context, ref),
                                  onRetry: () => ref
                                      .read(authStateProvider.notifier)
                                      .refresh(),
                                ),
                                const SizedBox(height: DsfSpacing.xl),
                                for (
                                  var index = 0;
                                  index < content.groups.length;
                                  index++
                                ) ...[
                                  if (index > 0)
                                    const SizedBox(height: DsfSpacing.lg),
                                  MoreMenuGroupWidget(
                                    group: content.groups[index],
                                    onItemSelected: (item) {
                                      final route = item.routePath;
                                      if (route != null) {
                                        PageLinks.open(context, route);
                                      }
                                    },
                                  ),
                                ],
                              ],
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
      ).showSnackBar(SnackBar(content: Text(tr(_errorMessage(error)))));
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
