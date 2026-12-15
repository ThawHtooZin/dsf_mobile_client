import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';

class MoreProfileCard extends StatelessWidget {
  const MoreProfileCard({
    required this.userName,
    required this.isLoggedIn,
    required this.isLoading,
    required this.errorMessage,
    required this.onSignIn,
    required this.onRegister,
    required this.onSignOut,
    required this.onRetry,
    super.key,
  });

  final String? userName;
  final bool isLoggedIn;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onSignIn;
  final VoidCallback onRegister;
  final VoidCallback onSignOut;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('more-profile-card'),
      decoration: BoxDecoration(
        color: DsfColors.primary,
        borderRadius: BorderRadius.circular(DsfRadii.group),
      ),
      padding: const EdgeInsets.all(DsfSpacing.md),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: Colors.white.withValues(alpha: 0.18),
                child: Icon(
                  isLoggedIn
                      ? Icons.verified_user_outlined
                      : Icons.person_outline,
                  size: 30,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: DsfSpacing.md),
              Expanded(child: _profileContent(context)),
            ],
          ),
          if (!isLoading && errorMessage == null) ...[
            const SizedBox(height: DsfSpacing.md),
            if (isLoggedIn)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  key: const ValueKey('more-sign-out-button'),
                  onPressed: onSignOut,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.55),
                    ),
                    backgroundColor: Colors.white.withValues(alpha: 0.14),
                  ),
                  child: const Text('အကောင့်မှ ထွက်ရန်'),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        key: const ValueKey('guest-sign-in-button'),
                        onPressed: onSignIn,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: DsfColors.primary,
                        ),
                        child: const Text('အကောင့်ဝင်ရန်'),
                      ),
                    ),
                  ),
                  const SizedBox(width: DsfSpacing.sm),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        key: const ValueKey('guest-register-button'),
                        onPressed: onRegister,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.55),
                          ),
                          backgroundColor: Colors.white.withValues(alpha: 0.14),
                        ),
                        child: const Text('အကောင့်ဖွင့်ရန်'),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }

  Widget _profileContent(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
        ),
      );
    }

    if (errorMessage != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            errorMessage!,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
          TextButton(
            key: const ValueKey('more-auth-retry-button'),
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            child: const Text('ပြန်ကြိုးစားရန်'),
          ),
        ],
      );
    }

    if (isLoggedIn) {
      return Text(
        userName ?? '',
        key: const ValueKey('more-authenticated-name'),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ဧည့်သည် အကောင့်',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: DsfSpacing.xs),
        Text(
          'အဖွဲ့ဝင်အဖြစ် ဝင်ရောက်ပါ',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.85),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
