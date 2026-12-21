import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/translations.dart';
import '../../../../core/navigation/page_back.dart';
import '../../../../core/network/loading_deadline.dart';
import '../../../../core/theme/dsf_theme.dart';
import '../../auth_dependencies.dart';
import '../../domain/failures/auth_failure.dart';
import '../auth_error_message.dart';
import '../auth_return_path.dart';
import '../widgets/auth_widgets.dart';

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({this.next, super.key});

  final String? next;

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _emailForm = GlobalKey<FormState>();
  final _codeForm = GlobalKey<FormState>();
  final _resetForm = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  Timer? _cooldownTimer;
  DateTime? _resendAfter;
  bool _codeSent = false;
  bool _showPasswordForm = false;
  int _codeVersion = 0;
  bool _complete = false;
  bool _submitting = false;
  bool _hidePassword = true;
  bool _hideConfirmation = true;
  String? _error;
  String? _codeError;

  int get _secondsUntilResend {
    final remaining =
        _resendAfter?.difference(DateTime.now()).inMilliseconds ?? 0;
    return remaining <= 0 ? 0 : (remaining + 999) ~/ 1000;
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _email.dispose();
    _code.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    _resendAfter = DateTime.now().add(const Duration(seconds: 60));
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _secondsUntilResend == 0) {
        timer.cancel();
      }
      if (mounted) setState(() {});
    });
  }

  String _displayError(Object error) {
    if (error is AuthFailure && error.statusCode == 429) {
      return 'Too many requests. Please wait and try again.';
    }
    if (error is AuthFailure && error.statusCode != null) {
      return 'Something went wrong. Please try again.';
    }
    return authErrorMessage(error);
  }

  Future<void> _requestCode({bool resend = false}) async {
    if (_submitting ||
        (!resend && !(_emailForm.currentState?.validate() ?? false))) {
      return;
    }
    if (resend && _secondsUntilResend > 0) return;
    setState(() {
      _submitting = true;
      _error = null;
      _codeError = null;
    });
    try {
      await withLoadingDeadline(
        () => ref
            .read(authRemoteDataSourceProvider)
            .requestPasswordReset(
              email: _email.text.trim(),
              locale: TranslationRuntime.locale.languageCode == 'my'
                  ? 'my'
                  : 'en',
            ),
      );
      if (!mounted) return;
      _code.clear();
      setState(() {
        _codeVersion++;
        _codeSent = true;
        _showPasswordForm = false;
        _startCooldown();
      });
    } catch (error) {
      if (mounted) setState(() => _error = _displayError(error));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _resetPassword() async {
    if (_submitting || !(_resetForm.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await withLoadingDeadline(
        () => ref
            .read(authRemoteDataSourceProvider)
            .resetPassword(
              email: _email.text.trim(),
              code: _code.text,
              password: _password.text,
              confirmation: _confirmation.text,
            ),
      );
      if (!mounted) return;
      _password.clear();
      _confirmation.clear();
      _code.clear();
      _cooldownTimer?.cancel();
      setState(() => _complete = true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        if (error is AuthFailure && error.fieldErrors.containsKey('code')) {
          _codeError = 'The code is invalid or expired.';
          _showPasswordForm = false;
        } else {
          _error = _displayError(error);
        }
      });
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _changeEmail() {
    _cooldownTimer?.cancel();
    _resendAfter = null;
    _code.clear();
    _password.clear();
    _confirmation.clear();
    setState(() {
      _codeSent = false;
      _showPasswordForm = false;
      _error = null;
      _codeError = null;
    });
  }

  void _continueToPassword() {
    if (!(_codeForm.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _showPasswordForm = true;
      _error = null;
    });
  }

  void _goBack(String signInLocation) {
    if (_submitting) return;
    if (_showPasswordForm && !_complete) {
      setState(() {
        _showPasswordForm = false;
        _error = null;
      });
    } else if (_codeSent && !_complete) {
      _changeEmail();
    } else {
      PageBack.go(context, signInLocation);
    }
  }

  String? _validateEmail(String? value) {
    final requiredError = requiredAuthField(value);
    if (requiredError != null) return requiredError;
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value!.trim())) {
      return tr('Enter a valid email address');
    }
    return null;
  }

  String? _validateCode(String? value) {
    return RegExp(r'^[0-9]{6}$').hasMatch(value ?? '')
        ? null
        : tr('Enter the 6-digit code.');
  }

  String? _validatePassword(String? value) {
    final requiredError = requiredAuthField(value);
    if (requiredError != null) return requiredError;
    if (value!.runes.length < 8) return tr('Use at least 8 characters');
    if (utf8.encode(value).length > 72) return tr('Use a shorter password.');
    return null;
  }

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final signInLocation = authRouteWithNext('/sign-in', widget.next);
    final inRecoveryStep = _codeSent && !_complete;
    final heading = _complete
        ? 'Reset password'
        : _showPasswordForm
        ? 'Set new password'
        : _codeSent
        ? 'Check your email'
        : 'Forgot Password?';
    final description = _complete
        ? 'Your password has been reset.'
        : _showPasswordForm
        ? 'Use at least 8 characters'
        : _codeSent
        ? 'If an account exists, a code will be sent to this email.'
        : 'Enter your email address to receive a reset code.';

    final scaffold = AuthGradientScaffold(
      heading: heading,
      description: description,
      onBack: () => _goBack(signInLocation),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_complete)
            _primaryButton(
              'Sign In',
              () => PageBack.go(context, signInLocation),
            )
          else if (_showPasswordForm)
            _passwordContent()
          else if (_codeSent)
            _codeContent()
          else
            _emailContent(),
          if (!_codeSent && !_complete) ...[
            const SizedBox(height: DsfSpacing.lg),
            Center(
              child: TextButton(
                onPressed: () => PageBack.go(context, signInLocation),
                child: Text(tr('Back to sign in')),
              ),
            ),
          ],
        ],
      ),
    );

    if (inRecoveryStep) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _goBack(signInLocation);
        },
        child: scaffold,
      );
    }
    return PageBackScope(fallback: signInLocation, child: scaffold);
  }

  Widget _primaryButton(String label, VoidCallback onPressed) {
    return AuthPrimaryButton(
      label: label,
      onPressed: onPressed,
      isLoading: _submitting,
    );
  }

  Widget _errorMessage() => _error == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(bottom: DsfSpacing.md),
          child: Text(
            tr(_error!),
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        );

  Widget _emailContent() {
    return Form(
      key: _emailForm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthTextField(
            label: tr('Email Address'),
            hint: 'name@example.com',
            prefixIcon: Icons.alternate_email,
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            validator: _validateEmail,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          const SizedBox(height: DsfSpacing.lg),
          _errorMessage(),
          _primaryButton('Send code', () => _requestCode()),
        ],
      ),
    );
  }

  Widget _codeContent() {
    return Form(
      key: _codeForm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _email.text.trim(),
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
            controller: _code,
            validator: _validateCode,
            serverError: _codeError,
            onChanged: (_) {
              if (_codeError != null) setState(() => _codeError = null);
            },
          ),
          const SizedBox(height: DsfSpacing.lg),
          _errorMessage(),
          _primaryButton('Next', _continueToPassword),
          const SizedBox(height: DsfSpacing.sm),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: DsfSpacing.sm,
            children: [
              TextButton(
                onPressed: _submitting || _secondsUntilResend > 0
                    ? null
                    : () => _requestCode(resend: true),
                child: Text(
                  _secondsUntilResend > 0
                      ? '${tr('Resend code')} ($_secondsUntilResend)'
                      : tr('Resend code'),
                ),
              ),
              TextButton(
                onPressed: _submitting ? null : _changeEmail,
                child: Text(tr('Change email')),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _passwordContent() {
    return Form(
      key: _resetForm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthTextField(
            label: tr('New password'),
            hint: tr('Create a password'),
            prefixIcon: Icons.lock_outline,
            controller: _password,
            textInputAction: TextInputAction.next,
            obscureText: _hidePassword,
            autofillHints: const [AutofillHints.newPassword],
            validator: _validatePassword,
            suffixIcon: IconButton(
              tooltip: _hidePassword
                  ? tr('Show password')
                  : tr('Hide password'),
              onPressed: () => setState(() => _hidePassword = !_hidePassword),
              icon: Icon(
                _hidePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
          const SizedBox(height: DsfSpacing.lg),
          AuthTextField(
            label: tr('Confirm new password'),
            hint: tr('Re-enter your password'),
            prefixIcon: Icons.lock_outline,
            controller: _confirmation,
            textInputAction: TextInputAction.done,
            obscureText: _hideConfirmation,
            autofillHints: const [AutofillHints.newPassword],
            validator: (value) =>
                value == _password.text ? null : tr('Passwords do not match'),
            suffixIcon: IconButton(
              tooltip: _hideConfirmation
                  ? tr('Show password')
                  : tr('Hide password'),
              onPressed: () =>
                  setState(() => _hideConfirmation = !_hideConfirmation),
              icon: Icon(
                _hideConfirmation
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
          const SizedBox(height: DsfSpacing.lg),
          _errorMessage(),
          _primaryButton('Reset password', _resetPassword),
        ],
      ),
    );
  }
}
