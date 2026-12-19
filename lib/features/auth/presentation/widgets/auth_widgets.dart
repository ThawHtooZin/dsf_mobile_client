import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:dhamma_school_foundation/core/navigation/page_back.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../../shared/widgets/dsf_asset_image.dart';

class AuthPageScaffold extends StatelessWidget {
  const AuthPageScaffold({
    required this.title,
    required this.child,
    this.backLocation = '/more',
    super.key,
  });

  final String title;
  final Widget child;
  final String backLocation;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return PageBackScope(
      fallback: backLocation,
      child: Scaffold(
        appBar: AppBar(
          leading: PageBackButton(fallback: backLocation),
          title: Text(tr(title), maxLines: 1, overflow: TextOverflow.ellipsis),
          centerTitle: true,
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                key: ValueKey('auth-scroll-$title'),
                padding: const EdgeInsets.symmetric(horizontal: DsfSpacing.lg),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: child,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({required this.heading, super.key});

  final String heading;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Column(
      children: [
        DsfAssetImage(
          assetName: 'assets/images/dhammaschoollogo.png',
          width: 68,
          height: 68,
          borderRadius: BorderRadius.circular(DsfRadii.pill),
          semanticLabel: tr("Dhamma School Foundation logo"),
        ),
        const SizedBox(height: DsfSpacing.sm),
        Text(
          tr(heading),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: DsfColors.primary,
            fontSize: DsfTypography.title,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class AuthFormPanel extends StatelessWidget {
  const AuthFormPanel({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(DsfSpacing.md),
      decoration: BoxDecoration(
        color: DsfColors.surface,
        border: Border.all(color: DsfColors.border),
        borderRadius: BorderRadius.circular(DsfRadii.group),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class AuthTextField extends StatelessWidget {
  const AuthTextField({
    required this.label,
    required this.hint,
    required this.prefixIcon,
    required this.validator,
    this.fieldKey,
    this.controller,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.suffixIcon,
    this.serverErrorText,
    this.inputFormatters,
    this.autofillHints,
    this.onChanged,
    super.key,
  });

  final String label;
  final String hint;
  final IconData prefixIcon;
  final String? Function(String?) validator;
  final Key? fieldKey;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? serverErrorText;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr(label),
          style: const TextStyle(
            fontSize: DsfTypography.caption,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: DsfSpacing.xs),
        TextFormField(
          key: fieldKey,
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          obscureText: obscureText,
          validator: validator,
          inputFormatters: inputFormatters,
          autofillHints: autofillHints,
          onChanged: onChanged,
          forceErrorText: localizedValidationError(serverErrorText),
          style: const TextStyle(fontSize: DsfTypography.label),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: DsfColors.mutedText,
              fontSize: DsfTypography.caption,
            ),
            prefixIcon: Icon(prefixIcon, size: 18),
            suffixIcon: suffixIcon,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: DsfSpacing.md,
              vertical: DsfSpacing.md,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(DsfRadii.group),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(DsfRadii.group),
              borderSide: const BorderSide(color: DsfColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(DsfRadii.group),
              borderSide: const BorderSide(color: DsfColors.primary),
            ),
          ),
        ),
      ],
    );
  }
}

String? requiredAuthField(String? value) {
  if (value == null || value.trim().isEmpty) {
    return tr('Required');
  }
  return null;
}
