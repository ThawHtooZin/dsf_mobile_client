import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  final _resetForm = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  Timer? _cooldownTimer;
  DateTime? _resendAfter;
  bool _codeSent = false;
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
        _codeSent = true;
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
      _error = null;
      _codeError = null;
    });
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
    return AuthPageScaffold(
      title: 'Reset password',
      backLocation: signInLocation,
      child: Column(
        children: [
          AuthBrandHeader(heading: tr('Dhamma School Foundation')),
          const SizedBox(height: DsfSpacing.lg),
          AuthFormPanel(
            child: _complete
                ? Column(
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        color: DsfColors.primary,
                        size: 40,
                      ),
                      const SizedBox(height: DsfSpacing.md),
                      Text(
                        tr('Your password has been reset.'),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: DsfSpacing.md),
                      ElevatedButton(
                        onPressed: () => PageBack.go(context, signInLocation),
                        child: Text(tr('Sign In')),
                      ),
                    ],
                  )
                : Form(
                    key: _codeSent ? _resetForm : _emailForm,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!_codeSent)
                          AuthTextField(
                            label: tr('Email Address'),
                            hint: 'name@example.com',
                            prefixIcon: Icons.alternate_email,
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.email],
                            validator: _validateEmail,
                          )
                        else ...[
                          Text(
                            tr(
                              'If an account exists, a code will be sent to this email.',
                            ),
                          ),
                          const SizedBox(height: DsfSpacing.xs),
                          Text(
                            _email.text.trim(),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: DsfSpacing.md),
                          AuthTextField(
                            label: tr('Reset code'),
                            hint: '000000',
                            prefixIcon: Icons.pin_outlined,
                            controller: _code,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.oneTimeCode],
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                            validator: _validateCode,
                            serverErrorText: _codeError,
                            onChanged: (_) {
                              if (_codeError != null) {
                                setState(() => _codeError = null);
                              }
                            },
                          ),
                          const SizedBox(height: DsfSpacing.md),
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
                              onPressed: () => setState(
                                () => _hidePassword = !_hidePassword,
                              ),
                              icon: Icon(
                                _hidePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                          const SizedBox(height: DsfSpacing.md),
                          AuthTextField(
                            label: tr('Confirm new password'),
                            hint: tr('Re-enter your password'),
                            prefixIcon: Icons.lock_outline,
                            controller: _confirmation,
                            textInputAction: TextInputAction.done,
                            obscureText: _hideConfirmation,
                            validator: (value) => value == _password.text
                                ? null
                                : tr('Passwords do not match'),
                            suffixIcon: IconButton(
                              tooltip: _hideConfirmation
                                  ? tr('Show password')
                                  : tr('Hide password'),
                              onPressed: () => setState(
                                () => _hideConfirmation = !_hideConfirmation,
                              ),
                              icon: Icon(
                                _hideConfirmation
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                        ],
                        if (_error != null) ...[
                          const SizedBox(height: DsfSpacing.xs),
                          Text(
                            tr(_error!),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ],
                        const SizedBox(height: DsfSpacing.md),
                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _submitting
                                ? null
                                : _codeSent
                                ? _resetPassword
                                : () => _requestCode(),
                            child: _submitting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    tr(
                                      _codeSent
                                          ? 'Reset password'
                                          : 'Send code',
                                    ),
                                  ),
                          ),
                        ),
                        if (_codeSent)
                          Wrap(
                            alignment: WrapAlignment.center,
                            children: [
                              TextButton(
                                onPressed:
                                    _submitting || _secondsUntilResend > 0
                                    ? null
                                    : () => _requestCode(resend: true),
                                child: Text(
                                  '${tr('Resend code')}${_secondsUntilResend > 0 ? ' ($_secondsUntilResend)' : ''}',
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
                  ),
          ),
        ],
      ),
    );
  }
}
