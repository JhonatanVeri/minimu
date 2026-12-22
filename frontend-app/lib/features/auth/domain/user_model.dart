// =============================================================================
// Archivo      : lib/features/auth/domain/user_model.dart
// Descripción  : Define el enum UserRole y el modelo de dominio UserModel.
//                UserRole enumera los 7 roles del sistema y provee helpers
//                de conversión y clasificación. UserModel representa al usuario
//                autenticado con serialización JSON y persistencia en storage.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : dart:convert
// =============================================================================

import 'dart:convert';

// -----------------------------------------------------------------------------
// Enum         : UserRole
// Tipo         : enum con métodos
// Descripción  : Enumera los 7 roles posibles en el sistema. Incluye
//                conversión case-insensitive desde String y la propiedad
//                isStaff para distinguir personal de la institución.
// Valores      : superadmin, rector, admin, director, teacher, student, parent
// Uso          : UserRole.fromString('TEACHER')  →  UserRole.teacher
//                role.isStaff  →  true para todo excepto student y parent
// -----------------------------------------------------------------------------
enum UserRole {
  superadmin,
  rector,
  admin,
  director,
  teacher,
  student,
  parent;

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (r) => r.name.toUpperCase() == value.toUpperCase(),
      orElse: () => UserRole.student,
    );
  }

  bool get isStaff => switch (this) {
    UserRole.superadmin ||
    UserRole.rector ||
    UserRole.admin ||
    UserRole.director ||
    UserRole.teacher => true,
    _ => false,
  };
}

// -----------------------------------------------------------------------------
// Clase        : UserModel
// Tipo         : Modelo de dominio (inmutable)
// Descripción  : Representa al usuario autenticado. Se construye desde la
//                respuesta del API de login, se persiste como JSON en
//                SecureStorage y se restaura al iniciar la app.
// Atributos    : id        — UUID del usuario
//                name      — nombre completo
//                email     — correo electrónico
//                role      — UserRole del usuario
//                avatarUrl — URL o base64 del avatar (opcional)
// Uso          : UserModel.fromJson(data['user'])
//                ref.read(authProvider).user
// -----------------------------------------------------------------------------
class UserModel {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? avatarUrl;
  final String? language;
  final String? theme;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.avatarUrl,
    this.language,
    this.theme,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    role: UserRole.fromString(json['role'] as String),
    avatarUrl: json['avatar'] as String?,
    language: json['language'] as String?,
    theme: json['theme'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role.name.toUpperCase(),
    if (avatarUrl != null) 'avatar': avatarUrl,
    if (language != null) 'language': language,
    if (theme != null) 'theme': theme,
  };

  UserModel copyWith({String? avatarUrl, String? language, String? theme}) =>
      UserModel(
        id: id, name: name, email: email, role: role,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        language: language ?? this.language,
        theme: theme ?? this.theme,
      );

  String toJsonString() => jsonEncode(toJson());
  static UserModel fromJsonString(String s) =>
      UserModel.fromJson(jsonDecode(s) as Map<String, dynamic>);
}
