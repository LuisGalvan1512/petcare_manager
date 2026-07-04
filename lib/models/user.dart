import 'dart:convert';

/// Modelo de usuario autenticado.
///
/// Representa los datos del usuario que inicia sesión a través de DummyJSON.
/// Incluye métodos de serialización para almacenar en SharedPreferences.
class User {
  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String image;
  final String token;

  const User({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.image,
    required this.token,
  });

  /// Nombre completo del usuario
  String get fullName => '$firstName $lastName';

  /// Crea un [User] a partir del JSON de respuesta de login de DummyJSON.
  /// El endpoint /auth/login devuelve todos los campos del usuario + tokens.
  factory User.fromLoginJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      image: json['image'] ?? '',
      token: json['accessToken'] ?? json['token'] ?? '',
    );
  }

  /// Crea un [User] a partir del JSON del endpoint /auth/me
  factory User.fromJson(Map<String, dynamic> json, {String token = ''}) {
    return User(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      image: json['image'] ?? '',
      token: token,
    );
  }

  /// Serializa el usuario a JSON para almacenar en SharedPreferences
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'image': image,
      'token': token,
    };
  }

  /// Convierte a String JSON para SharedPreferences
  String toJsonString() => jsonEncode(toJson());

  /// Crea un [User] desde un String JSON almacenado en SharedPreferences
  factory User.fromJsonString(String jsonString) {
    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    return User(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      image: json['image'] ?? '',
      token: json['token'] ?? '',
    );
  }
}
