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

  void _showDemoNotice() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('This option is not connected in the local demo.'),
      ),
    );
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
      title: 'Sign In',
      child: Column(
        children: [
          const AuthBrandHeader(heading: 'Dhamma School Foundation'),
          const SizedBox(height: DsfSpacing.lg),
          AuthFormPanel(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthTextField(
                    fieldKey: const ValueKey('sign-in-email-field'),
                    label: 'Email Address',
                    hint: 'Enter your email address',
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
                    label: 'Password',
                    hint: 'Enter your password',
                    prefixIcon: Icons.lock_outline,
                    controller: _passwordController,
                    textInputAction: TextInputAction.done,
                    obscureText: _obscurePassword,
                    validator: requiredAuthField,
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
                  if (_formError != null) ...[
                    const SizedBox(height: DsfSpacing.xs),
                    Text(
                      _formError!,
                      key: const ValueKey('sign-in-error'),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      key: const ValueKey('forgot-password-button'),
                      onPressed: _showDemoNotice,
                      child: const Text('Forgot Password?'),
                    ),
                  ),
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
                          : const Text('Sign In'),
                    ),
                  ),
                  const SizedBox(height: DsfSpacing.md),
                  const AuthDivider(),
                  const SizedBox(height: DsfSpacing.md),
                  OutlinedButton.icon(
                    key: const ValueKey('google-sign-in-button'),
                    onPressed: _showDemoNotice,
                    icon: const Text(
                      'G',
                      style: TextStyle(
                        color: Color(0xFF4285F4),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    label: const Text('Continue with Google'),
                  ),
                  const SizedBox(height: DsfSpacing.sm),
                  OutlinedButton.icon(
                    key: const ValueKey('apple-sign-in-button'),
                    onPressed: _showDemoNotice,
                    icon: const Icon(Icons.apple, size: 18),
                    label: const Text('Continue with Apple'),
                  ),
                  const SizedBox(height: DsfSpacing.md),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text("Don't have an account?"),
                      TextButton(
                        key: const ValueKey('open-register-button'),
                        onPressed: () => context.push(
                          authRouteWithNext(
                            '/register',
                            GoRouterState.of(
                              context,
                            ).uri.queryParameters['next'],
                          ),
                        ),
                        child: const Text('Register'),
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
  if (error is AuthFailure) {
    return error.message;
  }
  if (error is FormatException) {
    return error.message.toString();
  }
  return error.toString();
}
