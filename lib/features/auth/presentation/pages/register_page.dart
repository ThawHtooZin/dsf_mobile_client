import 'dart:async';
import 'dart:convert';

import 'package:dhamma_school_foundation/core/navigation/page_links.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/loading_deadline.dart';
import '../../../../core/theme/dsf_theme.dart';
import '../../auth_dependencies.dart';
import '../../domain/failures/auth_failure.dart';
import '../auth_error_message.dart';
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
  final _codeFormKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  Timer? _cooldownTimer;
  DateTime? _resendAfter;
  bool _codeSent = false;
  int _codeVersion = 0;
  String? _codeError;

  int get _secondsUntilResend {
    final remaining =
        _resendAfter?.difference(DateTime.now()).inMilliseconds ?? 0;
    return remaining <= 0 ? 0 : (remaining + 999) ~/ 1000;
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    _resendAfter = DateTime.now().add(const Duration(seconds: 60));
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _secondsUntilResend == 0) timer.cancel();
      if (mounted) setState(() {});
    });
  }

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
    _cooldownTimer?.cancel();
    _codeController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  Future<void> _requestCode({bool resend = false}) async {
    if (_isSubmitting || (resend && _secondsUntilResend > 0)) return;
    if (!resend) {
      _hasValidated = true;
      if (!(_formKey.currentState?.validate() ?? false)) return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
      _formError = null;
      _fieldErrors = const {};
      _codeError = null;
    });
    try {
      await withLoadingDeadline(
        () => ref
            .read(authRemoteDataSourceProvider)
            .requestRegistrationCode(
              email: _emailController.text.trim(),
              locale: TranslationRuntime.locale.languageCode == 'my'
                  ? 'my'
                  : 'en',
            ),
      );
      if (!mounted) return;
      _codeController.clear();
      setState(() {
        _codeVersion++;
        _codeSent = true;
        _startCooldown();
      });
    } catch (error) {
      if (mounted) {
        setState(
          () => _formError = error is AuthFailure && error.statusCode == 429
              ? 'Too many requests. Please wait and try again.'
              : authErrorMessage(error),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _backToDetails() {
    if (_isSubmitting) return;
    _cooldownTimer?.cancel();
    _resendAfter = null;
    _codeController.clear();
    setState(() {
      _codeSent = false;
      _codeError = null;
      _formError = null;
    });
  }

  void _clearFieldError(String field) {
    if (_fieldErrors.containsKey(field) || _formError != null) {
      setState(() {
        _fieldErrors = Map.of(_fieldErrors)..remove(field);
        _formError = null;
      });
    }
  }

  Future<void> _createAccount() async {
    if (_isSubmitting || !(_codeFormKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
      _formError = null;
      _codeError = null;
    });
    try {
      await ref
          .read(authStateProvider.notifier)
          .register(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            code: _codeController.text,
            password: _passwordController.text,
            passwordConfirmation: _confirmationController.text,
          );
    } catch (error) {
      if (mounted) {
        setState(() {
          if (error is AuthFailure && error.fieldErrors.isNotEmpty) {
            if (error.fieldErrors.containsKey('code')) {
              final message = error.fieldErrors['code']!.first;
              _codeError = message.contains('Too many attempts')
                  ? 'Too many requests. Please wait and try again.'
                  : message;
            } else {
              _fieldErrors = error.fieldErrors;
              _codeSent = false;
              _cooldownTimer?.cancel();
            }
          } else {
            _formError = authErrorMessage(error);
          }
        });
      }
      return;
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
    if (!mounted) return;
    _cooldownTimer?.cancel();
    final next = GoRouterState.of(context).uri.queryParameters['next'];
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.check_circle_outline, color: DsfColors.primary),
        title: Text(tr('Registration successful.')),
        content: Text(tr('Your account is ready and you’re signed in.')),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(tr('Done')),
          ),
        ],
      ),
    );
    if (mounted) context.go(safeAuthReturnPath(next) ?? '/more');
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
    if (_codeSent) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _backToDetails();
        },
        child: AuthGradientScaffold(
          heading: 'Check your email',
          description: 'Enter the 6-digit code.',
          onBack: _backToDetails,
          child: _verificationContent(),
        ),
      );
    }
    return AuthPageScaffold(
      title: 'Create Account',
      description: 'Join Dhamma School Foundation',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Form(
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
                  onChanged: (_) => _clearFieldError('name'),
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
                  onChanged: (_) => _clearFieldError('email'),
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
                    if (value!.runes.length < 8) {
                      return tr('Use at least 8 characters');
                    }
                    if (utf8.encode(value).length > 72) {
                      return tr('Use a shorter password.');
                    }
                    return null;
                  },
                  serverErrorText: _serverError('password'),
                  onChanged: (_) => _clearFieldError('password'),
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
                  onChanged: (_) => _clearFieldError('password_confirmation'),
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
                AuthPrimaryButton(
                  buttonKey: const ValueKey('register-send-code-button'),
                  label: 'Send code',
                  isLoading: _isSubmitting,
                  onPressed: () => _requestCode(),
                ),
              ],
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

  Widget _verificationContent() {
    return Form(
      key: _codeFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _emailController.text.trim(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: DsfColors.primary,
              fontWeight: FontWeight.w600,
              fontSize: DsfTypography.body,
            ),
          ),
          const SizedBox(height: DsfSpacing.lg),
          AuthCodeField(
            key: ValueKey(_codeVersion),
            controller: _codeController,
            validator: (value) => RegExp(r'^[0-9]{6}$').hasMatch(value ?? '')
                ? null
                : tr('Enter the 6-digit code.'),
            serverError: _codeError,
            onChanged: (_) {
              if (_codeError != null) setState(() => _codeError = null);
            },
          ),
          const SizedBox(height: DsfSpacing.lg),
          if (_formError != null) ...[
            Text(
              tr(_formError!),
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            const SizedBox(height: DsfSpacing.sm),
          ],
          AuthPrimaryButton(
            buttonKey: const ValueKey('register-submit-button'),
            label: 'Create Account',
            isLoading: _isSubmitting,
            onPressed: _createAccount,
          ),
          const SizedBox(height: DsfSpacing.sm),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: DsfSpacing.sm,
            children: [
              TextButton(
                onPressed: _isSubmitting || _secondsUntilResend > 0
                    ? null
                    : () => _requestCode(resend: true),
                child: Text(
                  _secondsUntilResend > 0
                      ? '${tr('Resend code')} ($_secondsUntilResend)'
                      : tr('Resend code'),
                ),
              ),
              TextButton(
                onPressed: _isSubmitting ? null : _backToDetails,
                child: Text(tr('Change email')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
