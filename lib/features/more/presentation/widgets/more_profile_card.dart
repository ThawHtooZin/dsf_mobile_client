import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';

class MoreProfileCard extends StatelessWidget {
  const MoreProfileCard({
    required this.userName,
    required this.isLoggedIn,
    required this.isLoading,
    required this.hasError,
    required this.onSignIn,
    required this.onRegister,
    required this.onSignOut,
    required this.onRetry,
    super.key,
  });

  final String? userName;
  final bool isLoggedIn;
  final bool isLoading;
  final bool hasError;
  final VoidCallback onSignIn;
  final VoidCallback onRegister;
  final VoidCallback onSignOut;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Container(
      key: const ValueKey('more-profile-card'),
      padding: const EdgeInsets.all(DsfSpacing.lg),
      decoration: BoxDecoration(
        color: DsfColors.surface,
        borderRadius: BorderRadius.circular(DsfRadii.group),
        border: Border.all(color: DsfColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C126B36),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 27,
                backgroundColor: DsfColors.primary.withValues(alpha: 0.10),
                child: Icon(
                  isLoggedIn
                      ? Icons.verified_user_outlined
                      : Icons.person_outline,
                  color: DsfColors.primary,
                  size: 29,
                ),
              ),
              const SizedBox(width: DsfSpacing.md),
              Expanded(child: _profileContent()),
            ],
          ),
          if (!isLoading && !hasError) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: DsfSpacing.md),
              child: Divider(height: 1, color: DsfColors.border),
            ),
            if (isLoggedIn)
              OutlinedButton.icon(
                key: const ValueKey('more-sign-out-button'),
                onPressed: onSignOut,
                style: OutlinedButton.styleFrom(
                  foregroundColor: DsfColors.primary,
                  minimumSize: const Size(0, 48),
                ),
                icon: const Icon(Icons.logout, size: 20),
                label: Text(tr('Sign out')),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final scale =
                      MediaQuery.textScalerOf(
                        context,
                      ).scale(DsfTypography.label) /
                      DsfTypography.label;
                  final signIn = ElevatedButton(
                    key: const ValueKey('guest-sign-in-button'),
                    onPressed: onSignIn,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: DsfColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 48),
                    ),
                    child: Text(
                      tr('အကောင့်ဝင်ရန်'),
                      textAlign: TextAlign.center,
                    ),
                  );
                  final register = OutlinedButton(
                    key: const ValueKey('guest-register-button'),
                    onPressed: onRegister,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: DsfColors.primary,
                      minimumSize: const Size(0, 48),
                    ),
                    child: Text(
                      tr('အကောင့်ဖွင့်ရန်'),
                      textAlign: TextAlign.center,
                    ),
                  );
                  if (constraints.maxWidth < 300 * scale) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        signIn,
                        const SizedBox(height: DsfSpacing.sm),
                        register,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: signIn),
                      const SizedBox(width: DsfSpacing.sm),
                      Expanded(child: register),
                    ],
                  );
                },
              ),
          ],
        ],
      ),
    );
  }

  Widget _profileContent() {
    if (isLoading) {
      return const Align(
        alignment: Alignment.centerLeft,
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    if (hasError) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr('Profile'),
            style: const TextStyle(
              color: DsfColors.text,
              fontSize: DsfTypography.section,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            tr('Currently unavailable'),
            style: const TextStyle(color: DsfColors.mutedText),
          ),
          TextButton(
            key: const ValueKey('more-auth-retry-button'),
            onPressed: onRetry,
            child: Text(tr('Retry loading profile')),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isLoggedIn ? userName ?? '' : tr('ဧည့်သည် အကောင့်'),
          key: isLoggedIn ? const ValueKey('more-authenticated-name') : null,
          style: const TextStyle(
            color: DsfColors.text,
            fontSize: DsfTypography.section,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: DsfSpacing.xs),
        Text(
          isLoggedIn ? tr('Profile') : tr('အဖွဲ့ဝင်အဖြစ် ဝင်ရောက်ပါ'),
          style: const TextStyle(
            color: DsfColors.mutedText,
            fontSize: DsfTypography.caption,
          ),
        ),
      ],
    );
  }
}
