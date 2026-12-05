import '../../domain/entities/auth_user.dart';

class AuthUserModel {
  const AuthUserModel({
    required this.id,
    required this.name,
    required this.email,
  });

  final int id;
  final String name;
  final String email;

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final email = json['email'];
    if (id is! int || name is! String || email is! String) {
      throw const FormatException('The API user response is incomplete.');
    }

    return AuthUserModel(id: id, name: name, email: email);
  }

  AuthUser toEntity() => AuthUser(id: id, name: name, email: email);
}
