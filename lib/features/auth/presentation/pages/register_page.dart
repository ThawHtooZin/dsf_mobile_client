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

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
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

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;
  bool _isSubmitting = false;
  String? _formError;
  Map<String, List<String>> _fieldErrors = const {};

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  Future<void> _createAccount() async {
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
          .register(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
            passwordConfirmation: _confirmationController.text,
          );
      if (mounted) {
        final next = GoRouterState.of(context).uri.queryParameters['next'];
        context.go(safeAuthReturnPath(next) ?? '/more');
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
      title: tr("Create Account"),
      child: Column(
        children: [
          AuthBrandHeader(heading: tr("Join Dhamma School Foundation")),
          const SizedBox(height: DsfSpacing.lg),
          AuthFormPanel(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthTextField(
                    fieldKey: const ValueKey('register-name-field'),
                    label: tr("Full Name"),
                    hint: tr("Enter your full name"),
                    prefixIcon: Icons.person_outline,
                    controller: _nameController,
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    validator: requiredAuthField,
                    serverErrorText: _serverError('name'),
                  ),
                  const SizedBox(height: DsfSpacing.md),
                  AuthTextField(
                    fieldKey: const ValueKey('register-email-field'),
                    label: tr("Email Address"),
                    hint: 'name@example.com',
                    prefixIcon: Icons.alternate_email,
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: _emailError,
                    serverErrorText: _serverError('email'),
                  ),
                  const SizedBox(height: DsfSpacing.md),
                  AuthTextField(
                    fieldKey: const ValueKey('register-password-field'),
                    label: tr("Password"),
                    hint: tr("Create a password"),
                    prefixIcon: Icons.lock_outline,
                    controller: _passwordController,
                    textInputAction: TextInputAction.next,
                    obscureText: _obscurePassword,
                    validator: (value) {
                      final requiredError = requiredAuthField(value);
                      if (requiredError != null) {
                        return requiredError;
                      }
                      if (value!.length < 8) {
                        return tr('Use at least 8 characters');
                      }
                      return null;
                    },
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
                  const SizedBox(height: DsfSpacing.md),
                  AuthTextField(
                    fieldKey: const ValueKey('register-confirm-password-field'),
                    label: tr("Confirm Password"),
                    hint: tr("Re-enter your password"),
                    prefixIcon: Icons.lock_outline,
                    controller: _confirmationController,
                    textInputAction: TextInputAction.done,
                    obscureText: _obscureConfirmation,
                    validator: (value) {
                      final requiredError = requiredAuthField(value);
                      if (requiredError != null) {
                        return requiredError;
                      }
                      if (value != _passwordController.text) {
                        return tr('Passwords do not match');
                      }
                      return null;
                    },
                    serverErrorText: _serverError('password_confirmation'),
                    suffixIcon: IconButton(
                      tooltip: _obscureConfirmation
                          ? tr("Show password")
                          : tr("Hide password"),
                      onPressed: () {
                        setState(() {
                          _obscureConfirmation = !_obscureConfirmation;
                        });
                      },
                      icon: Icon(
                        _obscureConfirmation
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 19,
                      ),
                    ),
                  ),
                  const SizedBox(height: DsfSpacing.lg),
                  if (_formError != null) ...[
                    Text(
                      tr(_formError!),
                      key: const ValueKey('register-error'),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: DsfTypography.caption,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: DsfSpacing.sm),
                  ],
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      key: const ValueKey('register-submit-button'),
                      onPressed: _isSubmitting ? null : _createAccount,
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(tr("Create Account")),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: DsfSpacing.md),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(tr("Already have an account?")),
              TextButton(
                key: const ValueKey('open-sign-in-button'),
                onPressed: () => PageLinks.open(
                  context,
                  authRouteWithNext(
                    '/sign-in',
                    GoRouterState.of(context).uri.queryParameters['next'],
                  ),
                ),
                child: Text(tr("Sign In")),
              ),
            ],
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
