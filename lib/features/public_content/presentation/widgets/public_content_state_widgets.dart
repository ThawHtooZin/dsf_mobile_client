import 'package:dhamma_school_foundation/core/navigation/page_back.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../domain/failures/public_content_failure.dart';

class PublicContentScaffold extends StatelessWidget {
  const PublicContentScaffold({
    required this.title,
    required this.body,
    this.showBack = true,
    super.key,
  });

  final String title;
  final Widget body;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final scaffold = Scaffold(
      appBar: AppBar(
        title: Text(tr(title), maxLines: 1, overflow: TextOverflow.ellipsis),
        leading: showBack ? const PageBackButton(fallback: '/home') : null,
      ),
      body: body,
    );
    return showBack
        ? PageBackScope(fallback: '/home', child: scaffold)
        : scaffold;
  }
}

String publicContentErrorMessage(Object error) {
  if (error is PublicContentFailure) return error.message;
  return 'Content is unavailable right now. Please try again.';
}

class PublicContentLoading extends StatelessWidget {
  const PublicContentLoading({super.key});

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return const Center(child: CircularProgressIndicator());
  }
}

class PublicContentEmpty extends StatelessWidget {
  const PublicContentEmpty({
    required this.title,
    required this.message,
    super.key,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(DsfSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inbox_outlined, size: 42),
            const SizedBox(height: DsfSpacing.md),
            Text(tr(title), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: DsfSpacing.xs),
            Text(tr(message), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class PublicContentError extends StatelessWidget {
  const PublicContentError({
    required this.error,
    required this.onRetry,
    super.key,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(DsfSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 38),
            const SizedBox(height: DsfSpacing.md),
            Text(
              tr(publicContentErrorMessage(error)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: DsfSpacing.md),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(tr("Retry")),
            ),
          ],
        ),
      ),
    );
  }
}
