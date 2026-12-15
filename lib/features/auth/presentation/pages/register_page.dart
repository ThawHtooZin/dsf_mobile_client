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
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _serverError(String field) {
    final errors = _fieldErrors[field];
    return errors == null || errors.isEmpty ? null : errors.first;
  }

  @override
  Widget build(BuildContext context) {
    return AuthPageScaffold(
      title: 'Create Account',
      child: Column(
        children: [
          const AuthBrandHeader(heading: 'Join Dhamma School Foundation'),
          const SizedBox(height: DsfSpacing.lg),
          AuthFormPanel(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthTextField(
                    fieldKey: const ValueKey('register-name-field'),
                    label: 'Full Name',
                    hint: 'Enter your full name',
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
                    label: 'Email Address',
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
                    label: 'Password',
                    hint: 'Create a password',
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
                        return 'Use at least 8 characters';
                      }
                      return null;
                    },
                    serverErrorText: _serverError('password'),
                    suffixIcon: IconButton(
                      tooltip: _obscurePassword
                          ? 'Show password'
                          : 'Hide password',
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
                    label: 'Confirm Password',
                    hint: 'Re-enter your password',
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
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                    serverErrorText: _serverError('password_confirmation'),
                    suffixIcon: IconButton(
                      tooltip: _obscureConfirmation
                          ? 'Show password'
                          : 'Hide password',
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
                      _formError!,
                      key: const ValueKey('register-error'),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12,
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
                          : const Text('Create Account'),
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
              const Text('Already have an account?'),
              TextButton(
                key: const ValueKey('open-sign-in-button'),
                onPressed: () => context.push(
                  authRouteWithNext(
                    '/sign-in',
                    GoRouterState.of(context).uri.queryParameters['next'],
                  ),
                ),
                child: const Text('Sign In'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _errorMessage(Object error) {
  if (error is AuthFailure) {
    return error.message;
  }
  if (error is FormatException) {
    return error.message.toString();
  }
  return error.toString();
}
