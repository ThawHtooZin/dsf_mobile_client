import '../../domain/entities/auth_user.dart';
import '../../domain/failures/auth_failure.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/google_auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository, GoogleAuthRepository {
  const AuthRepositoryImpl(this._remoteDataSource);

  final AuthRemoteDataSource _remoteDataSource;

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final response = await _remoteDataSource.login(
      email: email,
      password: password,
    );
    return response.user.toEntity();
  }

  @override
  Future<AuthUser> googleLogin({
    required String idToken,
    String? password,
  }) async {
    final response = await _remoteDataSource.googleLogin(
      idToken: idToken,
      password: password,
    );
    return response.user.toEntity();
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await _remoteDataSource.register(
      name: name,
      email: email,
      code: code,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
    return response.user.toEntity();
  }

  @override
  Future<AuthUser?> getCurrentUser() async {
    try {
      return (await _remoteDataSource.getCurrentUser()).toEntity();
    } on AuthFailure catch (failure) {
      if (failure.statusCode == 401) {
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<void> logout() => _remoteDataSource.logout();
}
