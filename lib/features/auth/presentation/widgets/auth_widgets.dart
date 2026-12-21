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
    this.description,
    this.backLocation = '/more',
    super.key,
  });

  final String title;
  final String? description;
  final Widget child;
  final String backLocation;

  @override
  Widget build(BuildContext context) {
    return PageBackScope(
      fallback: backLocation,
      child: AuthGradientScaffold(
        heading: title,
        description: description,
        onBack: () => PageBack.go(context, backLocation),
        child: child,
      ),
    );
  }
}

/// Shared layout for sign-in, registration and password recovery.
class AuthGradientScaffold extends StatelessWidget {
  const AuthGradientScaffold({
    required this.heading,
    required this.onBack,
    required this.child,
    this.description,
    super.key,
  });

  final String heading;
  final String? description;
  final VoidCallback onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Scaffold(
      backgroundColor: DsfColors.surface,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: DsfColors.primary,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        leading: IconButton(
          tooltip: tr('Back'),
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topRight,
            radius: 1.15,
            colors: [
              Color.alphaBlend(
                DsfColors.landingStart.withValues(alpha: 0.18),
                DsfColors.surface,
              ),
              DsfColors.surface,
            ],
          ),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              DsfSpacing.xl,
              MediaQuery.paddingOf(context).top +
                  kToolbarHeight +
                  DsfSpacing.xl,
              DsfSpacing.xl,
              DsfSpacing.xl,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: DsfAssetImage(
                        assetName: 'assets/images/dhammaschoollogo.png',
                        width: 104,
                        height: 104,
                        fit: BoxFit.contain,
                        semanticLabel: tr('Dhamma School Foundation logo'),
                      ),
                    ),
                    const SizedBox(height: DsfSpacing.xl),
                    Semantics(
                      header: true,
                      child: Text(
                        tr(heading),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: DsfColors.text,
                          fontSize: DsfTypography.display,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (description != null) ...[
                      const SizedBox(height: DsfSpacing.sm),
                      Text(
                        tr(description!),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: DsfColors.mutedText,
                          fontSize: DsfTypography.body,
                          height: 1.4,
                        ),
                      ),
                    ],
                    const SizedBox(height: DsfSpacing.xxl),
                    child,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.buttonKey,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Key? buttonKey;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: ElevatedButton(
        key: buttonKey,
        style: ElevatedButton.styleFrom(
          backgroundColor: DsfColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DsfRadii.group),
          ),
          textStyle: const TextStyle(
            fontSize: DsfTypography.body,
            fontWeight: FontWeight.w600,
          ),
        ),
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(tr(label), textAlign: TextAlign.center),
      ),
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

/// A single editable field supports paste and OS code autofill across all six boxes.
class AuthCodeField extends StatefulWidget {
  const AuthCodeField({
    required this.controller,
    required this.validator,
    required this.serverError,
    required this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final String? Function(String?) validator;
  final String? serverError;
  final ValueChanged<String> onChanged;

  @override
  State<AuthCodeField> createState() => AuthCodeFieldState();
}

class AuthCodeFieldState extends State<AuthCodeField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_updateFocus);
  }

  void _updateFocus() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_updateFocus);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      initialValue: widget.controller.text,
      validator: widget.validator,
      builder: (field) {
        final value = field.value ?? '';
        final error = widget.serverError ?? field.errorText;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 56,
              child: Stack(
                children: [
                  ExcludeSemantics(
                    child: Row(
                      children: [
                        for (var i = 0; i < 6; i++) ...[
                          if (i > 0) const SizedBox(width: DsfSpacing.sm),
                          Expanded(
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: DsfColors.surface,
                                borderRadius: BorderRadius.circular(
                                  DsfRadii.group,
                                ),
                                border: Border.all(
                                  color: error != null
                                      ? Theme.of(context).colorScheme.error
                                      : _focus.hasFocus &&
                                            i == value.length.clamp(0, 5)
                                      ? DsfColors.primary
                                      : DsfColors.border,
                                  width:
                                      _focus.hasFocus &&
                                          i == value.length.clamp(0, 5)
                                      ? 2
                                      : 1,
                                ),
                              ),
                              child: Text(
                                i < value.length ? value[i] : '',
                                style: const TextStyle(
                                  color: DsfColors.text,
                                  fontSize: DsfTypography.heading,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Positioned.fill(
                    child: Semantics(
                      label: tr('Enter the 6-digit code.'),
                      child: TextField(
                        controller: widget.controller,
                        focusNode: _focus,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                        showCursor: false,
                        style: const TextStyle(color: Colors.transparent),
                        textAlign: TextAlign.center,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isCollapsed: true,
                          filled: false,
                        ),
                        onChanged: (text) {
                          field.didChange(text);
                          widget.onChanged(text);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: DsfSpacing.sm),
                child: Text(
                  tr(error),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: DsfTypography.caption,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
