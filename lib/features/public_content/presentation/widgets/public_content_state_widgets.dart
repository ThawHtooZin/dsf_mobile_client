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
    this.titleMaxLines = 1,
    super.key,
  });

  final String title;
  final Widget body;
  final bool showBack;
  final int titleMaxLines;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final titleText = tr(title);
    double? toolbarHeight;
    if (titleMaxLines > 1) {
      final media = MediaQuery.of(context);
      final painter =
          TextPainter(
            text: TextSpan(
              text: titleText,
              style: Theme.of(context).appBarTheme.titleTextStyle,
            ),
            textDirection: Directionality.of(context),
            textScaler: media.textScaler,
            maxLines: titleMaxLines,
          )..layout(
            maxWidth: (media.size.width - media.padding.horizontal - 88)
                .clamp(1.0, double.infinity)
                .toDouble(),
          );
      toolbarHeight = (painter.height + 16)
          .clamp(kToolbarHeight, double.infinity)
          .toDouble();
      painter.dispose();
    }
    final scaffold = Scaffold(
      appBar: AppBar(
        toolbarHeight: toolbarHeight,
        title: Text(
          titleText,
          maxLines: titleMaxLines,
          overflow: TextOverflow.ellipsis,
        ),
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
