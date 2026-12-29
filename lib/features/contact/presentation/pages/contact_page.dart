import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/navigation/external_links.dart';
import '../../../../core/navigation/page_back.dart';
import '../../../../core/theme/dsf_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/contact_map_preview.dart';

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  // sRGB equivalents of the web Contact Us page's Tailwind green palette.
  static const _primary = Color(0xFF008236);
  static const _dark = Color(0xFF0D542B);
  static const _shadow = Color(0x14032E15);
  static const _mapTint = Color(0xFFF0FDF4);
  static const _border = Color(0xFFE5E7EB);
  static const _label = Color(0xFF4B5563);
  static const _address = Color(0xFF374151);
  static const _phone = '+95 9 755 944 247';
  static const _email = 'contact@dhammaschoolfoundation.org';
  static final _directions = Uri.parse(
    'https://maps.app.goo.gl/xZLu1PWfqHL7Hyzs9',
  );

  Future<void> _open(BuildContext context, Uri uri) async {
    try {
      final opened = switch (uri.scheme) {
        'tel' ||
        'mailto' => await launchUrl(uri, mode: LaunchMode.externalApplication),
        _ => await launchExternalWebLink(uri),
      };
      if (opened) return;
    } on PlatformException {
      // Some devices have no app registered for this contact method.
    }
    if (context.mounted) {
      _showFeedback(context, AppLocalizations.of(context)!.couldNotOpenLink);
    }
  }

  Future<void> _copy(BuildContext context, String value) async {
    final strings = AppLocalizations.of(context)!;
    try {
      await Clipboard.setData(ClipboardData(text: value));
    } on PlatformException {
      if (context.mounted) _showFeedback(context, strings.couldNotCopy);
      return;
    }
    if (context.mounted) _showFeedback(context, strings.contactCopied);
  }

  void _showFeedback(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: _dark,
          duration: const Duration(seconds: 2),
          content: Text(message),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final heading = Theme.of(context).textTheme.headlineLarge?.copyWith(
      color: _dark,
      fontSize: 36,
      fontWeight: FontWeight.w700,
    );
    final address = [
      strings.officeMonastery,
      strings.officeCompound,
      strings.officeStreet,
      strings.officeCity,
    ];
    return PageBackScope(
      fallback: '/more',
      child: Scaffold(
        backgroundColor: DsfColors.surface,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final phone = _ContactCard(
                      icon: Icons.phone_outlined,
                      label: strings.contactCallUs,
                      value: _phone,
                      copyLabel: strings.contactCopyPhone,
                      onOpen: () => _open(
                        context,
                        Uri(scheme: 'tel', path: _phone.replaceAll(' ', '')),
                      ),
                      onCopy: () => _copy(context, _phone),
                    );
                    final email = _ContactCard(
                      icon: Icons.mail_outline_rounded,
                      label: strings.contactEmailUs,
                      value: _email,
                      copyLabel: strings.contactCopyEmail,
                      onOpen: () =>
                          _open(context, Uri(scheme: 'mailto', path: _email)),
                      onCopy: () => _copy(context, _email),
                    );
                    final office = Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SectionTitle(strings.contactVisitOffice),
                          const SizedBox(height: 16),
                          for (final (index, line) in address.indexed)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                line,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: index == 0
                                          ? const Color(0xFF111827)
                                          : _address,
                                      fontWeight: index == 0
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      height: 1.55,
                                    ),
                              ),
                            ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              _ContactAction(
                                label: strings.contactDirections,
                                icon: const Icon(
                                  Icons.directions_outlined,
                                  size: 17,
                                ),
                                color: _primary,
                                foreground: Colors.white,
                                onTap: () => _open(context, _directions),
                              ),
                              _ContactAction(
                                label: strings.contactCopyAddress,
                                icon: const Icon(Icons.copy_outlined, size: 17),
                                color: DsfColors.surface,
                                foreground: _dark,
                                border: const BorderSide(color: _border),
                                onTap: () => _copy(context, address.join('\n')),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                    final map = SizedBox(
                      height: constraints.maxWidth >= 736 ? 320 : 256,
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          color: _mapTint,
                          border: Border(top: BorderSide(color: _border)),
                        ),
                        child: ContactMapPreview(
                          label: strings.contactMap,
                          markerColor: _primary,
                          onOpen: () => _open(context, _directions),
                        ),
                      ),
                    );
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: PageBackButton(fallback: '/more'),
                        ),
                        const SizedBox(height: 8),
                        Semantics(
                          header: true,
                          child: Text(strings.contactUs, style: heading),
                        ),
                        const SizedBox(height: 24),
                        if (constraints.maxWidth >= 608)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: phone),
                              const SizedBox(width: 16),
                              Expanded(child: email),
                            ],
                          )
                        else ...[
                          phone,
                          const SizedBox(height: 16),
                          email,
                        ],
                        const SizedBox(height: 16),
                        _ContactSurface(
                          child: constraints.maxWidth >= 736
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(flex: 2, child: office),
                                    Expanded(flex: 3, child: map),
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [office, map],
                                ),
                        ),
                        const SizedBox(height: 16),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: _dark,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _SectionTitle(
                                  strings.contactFollow,
                                  color: Colors.white,
                                ),
                                const SizedBox(height: 16),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: [
                                    _ContactAction(
                                      label: 'Facebook',
                                      icon: Image.asset(
                                        'assets/images/contact-facebook.png',
                                        width: 24,
                                        height: 24,
                                        excludeFromSemantics: true,
                                      ),
                                      color: Colors.white.withValues(
                                        alpha: .12,
                                      ),
                                      foreground: Colors.white,
                                      external: true,
                                      onTap: () => _open(
                                        context,
                                        Uri.https(
                                          'www.facebook.com',
                                          '/DhammaSchoolFoundation',
                                        ),
                                      ),
                                    ),
                                    _ContactAction(
                                      label: 'YouTube',
                                      icon: Image.asset(
                                        'assets/images/contact-youtube.png',
                                        width: 24,
                                        height: 24,
                                        excludeFromSemantics: true,
                                      ),
                                      color: Colors.white.withValues(
                                        alpha: .12,
                                      ),
                                      foreground: Colors.white,
                                      external: true,
                                      onTap: () => _open(
                                        context,
                                        Uri.https(
                                          'www.youtube.com',
                                          '/@DhammaSchoolFoundation',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label, {this.color = ContactPage._dark});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      label,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
        color: color,
        fontSize: DsfTypography.heading,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _ContactSurface extends StatelessWidget {
  const _ContactSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: DsfColors.surface,
    elevation: 2,
    shadowColor: ContactPage._shadow,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: ContactPage._border),
    ),
    clipBehavior: Clip.antiAlias,
    child: child,
  );
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.copyLabel,
    required this.onOpen,
    required this.onCopy,
  });

  final IconData icon;
  final String label;
  final String value;
  final String copyLabel;
  final VoidCallback onOpen;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return _ContactSurface(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: ContactPage._primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SizedBox.square(
                dimension: 44,
                child: Icon(icon, size: 20, color: Colors.white),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Semantics(
                link: true,
                child: InkWell(
                  onTap: onOpen,
                  borderRadius: BorderRadius.circular(4),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: text.bodyMedium?.copyWith(
                            color: ContactPage._label,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          value.replaceFirst('@', '@\u200B'),
                          semanticsLabel: value,
                          style: text.bodyMedium?.copyWith(
                            color: ContactPage._dark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox.square(
              dimension: 44,
              child: IconButton(
                tooltip: copyLabel,
                onPressed: onCopy,
                icon: const Icon(Icons.copy_outlined, size: 17),
                style: IconButton.styleFrom(
                  foregroundColor: ContactPage._dark,
                  side: const BorderSide(color: ContactPage._border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactAction extends StatelessWidget {
  const _ContactAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.foreground,
    required this.onTap,
    this.border = BorderSide.none,
    this.external = false,
  });

  final String label;
  final Widget icon;
  final Color color;
  final Color foreground;
  final VoidCallback onTap;
  final BorderSide border;
  final bool external;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
      side: border,
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: IconTheme(
            data: IconThemeData(color: foreground),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                icon,
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (external) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.open_in_new, size: 14),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
