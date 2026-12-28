// =============================================================================
// Archivo      : lib/features/auth/data/auth_repository.dart
// Descripción  : Capa de datos para autenticación. Encapsula todas las llamadas
//                al API de auth: login (con detección de 2FA), verificación OTP,
//                logout, refresh de tokens y recuperación de contraseña.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : dio, api_constants, dio_client, secure_storage, user_model,
//                institution_model
// =============================================================================
import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/secure_storage.dart';
import '../domain/institution_model.dart';
import '../domain/user_model.dart';

// -----------------------------------------------------------------------------
// Clase        : AuthException
// Tipo         : Exception
// Descripción  : Excepción tipada para errores de autenticación. Transporta el
//                mensaje de error extraído de la respuesta del API para
//                mostrarlo directamente en la UI.
// Atributos    : message — descripción legible del error
// Uso          : throw AuthException('Credenciales inválidas');
// -----------------------------------------------------------------------------
class AuthException implements Exception {
  final String message;

  /// Código estable del backend: INVALID_CREDENTIALS, ACCOUNT_LOCKED,
  /// ACCOUNT_INACTIVE, INVALID_OTP…
  final String? code;
  final int? statusCode;
  final int? attemptsLeft;
  final int? lockoutMinutes;

  /// Segundos que faltan para poder reintentar (cuenta bloqueada).
  final int? retryAfter;

  /// Sin respuesta del servidor (red caída, timeout).
  final bool isNetwork;

  const AuthException(
    this.message, {
    this.code,
    this.statusCode,
    this.attemptsLeft,
    this.lockoutMinutes,
    this.retryAfter,
    this.isNetwork = false,
  });

  @override
  String toString() => message;
}

class TwoFactorRequired {
  final String userId;
  final String emailHint;
  final int retryAfter;
  const TwoFactorRequired({
    required this.userId,
    required this.emailHint,
    required this.retryAfter,
  });
}

class LoginResult {
  final UserModel user;
  final InstitutionModel? institution;
  const LoginResult({required this.user, this.institution});
}

// -----------------------------------------------------------------------------
// Clase        : AuthRepository
// Tipo         : Repository (capa de datos)
// Descripción  : Repositorio de autenticación. Expone métodos async que se
//                comunican con el API Django y retornan modelos de dominio.
//                Lanza AuthException ante cualquier error de red o de negocio.
// Atributos    : (sin estado — usa la instancia global `dio`)
// Uso          : final repo = AuthRepository();
//                final result = await repo.login('user@mail.com', 'pass');
//                if (result is LoginResult) { ... }
//                if (result is TwoFactorRequired) { ... }
// -----------------------------------------------------------------------------
class AuthRepository {
  Future<Object> login(String email, String password) async {
    try {
      final res = await dio.post(ApiConstants.login, data: {
        'email': email,
        'password': password,
      });

      final data = res.data as Map<String, dynamic>;

      if (data['requires_2fa'] == true) {
        return TwoFactorRequired(
          userId: data['user_id'] as String,
          emailHint: data['email_hint'] as String,
          retryAfter: data['retry_after'] as int,
        );
      }

      return _buildLoginResult(data);
    } on DioException catch (e) {
      throw _authException(e);
    }
  }

  Future<LoginResult> verify2fa(String userId, String code) async {
    try {
      final res = await dio.post(ApiConstants.verify2fa, data: {
        'user_id': userId,
        'code': code,
      });
      return _buildLoginResult(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _authException(e);
    } catch (e) {
      throw AuthException('Error al procesar la verificación: $e');
    }
  }

  Future<void> requestPasswordReset(String email) async {
    try {
      await dio.post(ApiConstants.passwordResetRequest, data: {'email': email});
    } on DioException catch (e) {
      throw _authException(e);
    }
  }

  Future<void> confirmPasswordReset(String token, String newPassword) async {
    try {
      await dio.post(ApiConstants.passwordResetConfirm, data: {
        'token': token,
        'password': newPassword,
      });
    } on DioException catch (e) {
      throw _authException(e);
    }
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    try {
      final res = await dio.post(ApiConstants.passwordChange, data: {
        'current_password': currentPassword,
        'new_password': newPassword,
      });
      // El cambio cierra las demás sesiones; esta sigue con los tokens nuevos
      final data = res.data;
      if (data is Map && data['access'] is String && data['refresh'] is String) {
        await SecureStorage.saveTokens(
          access: data['access'] as String,
          refresh: data['refresh'] as String,
        );
      }
    } on DioException catch (e) {
      throw _authException(e);
    }
  }

  Future<UserModel> updateAvatar(String avatarBase64) async {
    try {
      final res = await dio.patch('/auth/me/', data: {'avatar': avatarBase64});
      return UserModel.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _authException(e);
    }
  }

  /// Guarda idioma/tema en la cuenta (PATCH /auth/me/).
  Future<UserModel> savePreferences({String? language, String? theme}) async {
    try {
      final res = await dio.patch('/auth/me/', data: {
        if (language != null) 'language': language,
        if (theme != null) 'theme': theme,
      });
      return UserModel.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _authException(e);
    }
  }

  Future<void> logout() async {
    try {
      final refresh = await SecureStorage.getRefreshToken();
      if (refresh != null) {
        await dio.post(ApiConstants.logout, data: {'refresh': refresh});
      }
    } catch (_) {}
    await SecureStorage.clear();
  }

  // ── Obtener institución según el rol ─────────────────────────────────────────
  Future<InstitutionModel?> fetchInstitutionForUser(UserModel user) async {
    try {
      if (user.role == UserRole.superadmin) return null;

      if (user.role == UserRole.student) {
        final res = await dio.get('/students/me/');
        final data = res.data as Map<String, dynamic>;
        final instData = data['institution'] as Map<String, dynamic>?;
        if (instData == null) return null;
        return InstitutionModel.fromJson(instData);
      }

      if (user.role == UserRole.parent) {
        final res = await dio.get('/students/my-children/');
        final list = res.data is List
            ? res.data as List
            : (res.data as Map)['value'] as List? ?? [];
        if (list.isEmpty) return null;
        final first = list[0] as Map<String, dynamic>;
        final institutionId = first['institution_id'] as String?;
        if (institutionId == null) return null;
        final inst = await dio.get('${ApiConstants.institutions}$institutionId/');
        return InstitutionModel.fromJson(inst.data as Map<String, dynamic>);
      }

      // Staff: RECTOR, ADMIN, DIRECTOR, TEACHER
      final res = await dio.get(ApiConstants.staff);
      final list = res.data is List
          ? res.data as List
          : (res.data as Map)['value'] as List? ?? [];

      final myEntry = list
          .cast<Map<String, dynamic>>()
          .where((e) => e['user'] == user.id)
          .firstOrNull;

      if (myEntry == null) return null;
      final institutionId = myEntry['institution'] as String;
      final inst = await dio.get('${ApiConstants.institutions}$institutionId/');
      return InstitutionModel.fromJson(inst.data as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<LoginResult> _buildLoginResult(Map<String, dynamic> data) async {
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);

    await SecureStorage.saveTokens(
      access: data['access'] as String,
      refresh: data['refresh'] as String,
    );
    await SecureStorage.saveUserJson(user.toJsonString());

    final institution = await fetchInstitutionForUser(user);
    if (institution != null) {
      await SecureStorage.saveInstitutionJson(institution.toJsonString());
    }

    return LoginResult(user: user, institution: institution);
  }

  AuthException _authException(DioException e) {
    final data = e.response?.data;
    final map = data is Map ? data : const {};
    int? asInt(Object? v) => v is num ? v.toInt() : null;
    return AuthException(
      _extractError(e),
      code: map['code']?.toString(),
      statusCode: e.response?.statusCode,
      attemptsLeft: asInt(map['attempts_left']),
      lockoutMinutes: asInt(map['lockout_minutes']),
      retryAfter: asInt(map['retry_after']),
      isNetwork: e.response == null,
    );
  }

  String _extractError(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      // DRF field: {"error": "..."}
      if (data['error'] != null) return data['error'].toString();
      // DRF detail: {"detail": "..."}
      if (data['detail'] != null) return data['detail'].toString();
      // DRF field errors: {"email": ["msg"]}
      for (final v in data.values) {
        if (v is List && v.isNotEmpty) return v.first.toString();
        if (v is String) return v;
      }
    }
    if (data is String && data.isNotEmpty) return data;
    return switch (e.response?.statusCode) {
      400 => 'Datos inválidos. Verifica el correo ingresado.',
      401 => 'Credenciales inválidas',
      403 => 'Cuenta bloqueada temporalmente',
      404 => 'No existe una cuenta con ese correo',
      429 => 'Demasiados intentos. Espera unos minutos.',
      500 => 'Error en el servidor. Intenta más tarde.',
      _ => e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.receiveTimeout
          ? 'Tiempo de espera agotado. Verifica tu red.'
          : 'Error de conexión. Verifica tu red.',
    };
  }
}
