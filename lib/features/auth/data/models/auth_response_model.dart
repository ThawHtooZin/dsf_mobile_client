import 'auth_user_model.dart';

class AuthResponseModel {
  const AuthResponseModel({required this.message, required this.user});

  final String message;
  final AuthUserModel user;

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    final message = json['message'];
    final userData = json['user'];
    if (message is! String || userData is! Map) {
      throw const FormatException(
        'The API authentication response is invalid.',
      );
    }

    return AuthResponseModel(
      message: message,
      user: AuthUserModel.fromJson(Map<String, dynamic>.from(userData)),
    );
  }
}
