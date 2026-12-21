import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/loading_deadline.dart';
import '../../auth_dependencies.dart';
import '../../domain/entities/auth_user.dart';

final authStateProvider = AsyncNotifierProvider<AuthStateController, AuthUser?>(
  AuthStateController.new,
);

class AuthStateController extends AsyncNotifier<AuthUser?> {
  @override
  Future<AuthUser?> build() async {
    return await withLoadingDeadlineFor(
      ref,
      () => ref.watch(getCurrentUserUseCaseProvider).call(),
    );
  }

  Future<void> signIn({required String email, required String password}) {
    return _run(
      () =>
          ref.read(loginUseCaseProvider).call(email: email, password: password),
    );
  }

  Future<void> signInWithGoogle({required String idToken, String? password}) {
    return _run(
      () => ref
          .read(googleAuthRepositoryProvider)
          .googleLogin(idToken: idToken, password: password),
    );
  }

  Future<void> register({
    required String name,
    required String email,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) {
    return _run(
      () => ref
          .read(registerUseCaseProvider)
          .call(
            name: name,
            email: email,
            code: code,
            password: password,
            passwordConfirmation: passwordConfirmation,
          ),
    );
  }

  Future<void> signOut() {
    return _run(() async {
      await ref.read(logoutUseCaseProvider).call();
      return null;
    });
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => withLoadingDeadlineFor(
        ref,
        () => ref.read(getCurrentUserUseCaseProvider).call(),
      ),
    );
  }

  Future<void> _run(Future<AuthUser?> Function() action) async {
    final previousState = state;
    state = const AsyncLoading();
    try {
      state = AsyncData(await withLoadingDeadlineFor(ref, action));
    } catch (_) {
      state = previousState;
      rethrow;
    }
  }
}
