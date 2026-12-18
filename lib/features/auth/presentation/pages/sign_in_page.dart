import 'dart:async';

import 'package:dsf_mobile_client/core/navigation/page_links.dart';
import 'package:dsf_mobile_client/core/localization/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../domain/failures/auth_failure.dart';
import '../auth_return_path.dart';
import '../providers/auth_state_provider.dart';
import '../widgets/auth_widgets.dart';

class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final _formKey = GlobalKey<FormState>();

  Locale? _validationLocale;
  bool _hasValidated = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (_validationLocale != null &&
        _validationLocale != locale &&
        _hasValidated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _formKey.currentState?.validate();
      });
    }
    _validationLocale = locale;
  }

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _formError;
  Map<String, List<String>> _fieldErrors = const {};

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_isSubmitting) {
      return;
    }
    _hasValidated = true;
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _formError = null;
      _fieldErrors = const {};
    });

    try {
      await ref
          .read(authStateProvider.notifier)
          .signIn(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
      if (mounted) {
        final next = GoRouterState.of(context).uri.queryParameters['next'];
        final destination = safeAuthReturnPath(next) ?? '/more';
        context.go(destination);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          if (error is AuthFailure && error.fieldErrors.isNotEmpty) {
            _fieldErrors = error.fieldErrors;
            _formError = null;
          } else {
            _formError = _errorMessage(error);
          }
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  String? _emailError(String? value) {
    final requiredError = requiredAuthField(value);
    if (requiredError != null) {
      return requiredError;
    }
    if (!value!.contains('@') || value.startsWith('@') || value.endsWith('@')) {
      return tr("Enter a valid email address");
    }
    return null;
  }

  String? _serverError(String field) {
    final errors = _fieldErrors[field];
    return errors == null || errors.isEmpty ? null : errors.first;
  }

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return AuthPageScaffold(
      title: tr("Sign In"),
      child: Column(
        children: [
          AuthBrandHeader(heading: tr("Dhamma School Foundation")),
          const SizedBox(height: DsfSpacing.lg),
          AuthFormPanel(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthTextField(
                    fieldKey: const ValueKey('sign-in-email-field'),
                    label: tr("Email Address"),
                    hint: tr("Enter your email address"),
                    prefixIcon: Icons.person_outline,
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: _emailError,
                    serverErrorText: _serverError('email'),
                  ),
                  const SizedBox(height: DsfSpacing.md),
                  AuthTextField(
                    fieldKey: const ValueKey('sign-in-password-field'),
                    label: tr("Password"),
                    hint: tr("Enter your password"),
                    prefixIcon: Icons.lock_outline,
                    controller: _passwordController,
                    textInputAction: TextInputAction.done,
                    obscureText: _obscurePassword,
                    validator: requiredAuthField,
                    serverErrorText: _serverError('password'),
                    suffixIcon: IconButton(
                      tooltip: _obscurePassword
                          ? tr("Show password")
                          : tr("Hide password"),
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 19,
                      ),
                    ),
                  ),
                  if (_formError != null) ...[
                    const SizedBox(height: DsfSpacing.xs),
                    Text(
                      tr(_formError!),
                      key: const ValueKey('sign-in-error'),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: DsfTypography.caption,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: DsfSpacing.md),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      key: const ValueKey('sign-in-submit-button'),
                      onPressed: _isSubmitting ? null : _signIn,
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(tr("Sign In")),
                    ),
                  ),
                  const SizedBox(height: DsfSpacing.md),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(tr("Don't have an account?")),
                      TextButton(
                        key: const ValueKey('open-register-button'),
                        onPressed: () => PageLinks.open(
                          context,
                          authRouteWithNext(
                            '/register',
                            GoRouterState.of(
                              context,
                            ).uri.queryParameters['next'],
                          ),
                        ),
                        child: Text(tr("Register")),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _errorMessage(Object error) {
  if (error is TimeoutException) {
    return 'The request timed out. Check your connection and retry.';
  }
  if (error is AuthFailure) {
    return error.message;
  }
  if (error is FormatException) {
    return error.message.toString();
  }
  return error.toString();
}
