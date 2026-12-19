import '../entities/auth_user.dart';

abstract class GoogleAuthRepository {
  Future<AuthUser> googleLogin({required String idToken, String? password});
}
