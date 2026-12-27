// =============================================================================
// Archivo      : lib/features/auth/domain/auth_cubit.dart
// Descripción  : Cubit global de sesión. Maneja los estados de autenticación:
//                Initial (cargando), Loading, Authenticated, Unauthenticated y
//                AwaitingOtp (esperando verificación 2FA).
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, auth_repository, secure_storage, user_model,
//                institution_model
// =============================================================================

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/storage/secure_storage.dart';
import '../data/auth_repository.dart';
import 'institution_model.dart';
import 'user_model.dart';

// ── Estados ───────────────────────────────────────────────────────────────────

sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final UserModel user;
  final InstitutionModel? institution;
  const AuthAuthenticated({required this.user, this.institution});

  bool get isAuthenticated => true;
  String? get institutionId => institution?.id;

  AuthAuthenticated copyWith({UserModel? user, InstitutionModel? institution}) =>
      AuthAuthenticated(
        user: user ?? this.user,
        institution: institution ?? this.institution,
      );
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthAwaitingOtp extends AuthState {
  final String userId;
  final String emailHint;
  final int retryAfter;
  const AuthAwaitingOtp({
    required this.userId,
    required this.emailHint,
    required this.retryAfter,
  });
}

// ── Cubit ─────────────────────────────────────────────────────────────────────

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repo;

  AuthCubit(this._repo) : super(const AuthInitial()) {
    _init();
  }

  /// La sesión venció en el servidor: el router devuelve al inicio.
  void sessionExpired() => emit(const AuthUnauthenticated());

  Future<void> _init() async {
    try {
      final userJson = await SecureStorage.getUserJson();
      final instJson = await SecureStorage.getInstitutionJson();
      if (userJson != null) {
        final user = UserModel.fromJsonString(userJson);
        final institution =
            instJson != null ? InstitutionModel.fromJsonString(instJson) : null;
        emit(AuthAuthenticated(user: user, institution: institution));
      } else {
        emit(const AuthUnauthenticated());
      }
    } catch (_) {
      await SecureStorage.clear();
      emit(const AuthUnauthenticated());
    }
  }

  Future<Object> login(String email, String password) async {
    emit(const AuthLoading());
    try {
      final result = await _repo.login(email, password);
      if (result is LoginResult) {
        emit(AuthAuthenticated(user: result.user, institution: result.institution));
      } else {
        final otp = result as TwoFactorRequired;
        emit(AuthAwaitingOtp(
          userId: otp.userId,
          emailHint: otp.emailHint,
          retryAfter: otp.retryAfter,
        ));
      }
      return result;
    } on AuthException {
      emit(const AuthUnauthenticated());
      rethrow;
    }
  }

  Future<void> verify2fa(String userId, String code) async {
    emit(const AuthLoading());
    try {
      final result = await _repo.verify2fa(userId, code);
      emit(AuthAuthenticated(user: result.user, institution: result.institution));
    } on AuthException {
      emit(AuthAwaitingOtp(userId: userId, emailHint: '', retryAfter: 0));
      rethrow;
    }
  }

  void switchInstitution(InstitutionModel institution) {
    final s = state;
    if (s is AuthAuthenticated) {
      emit(s.copyWith(institution: institution));
      SecureStorage.saveInstitutionJson(institution.toJsonString());
    }
  }

  void cancelOtp() => emit(const AuthUnauthenticated());

  Future<void> updateAvatar(String avatarBase64) async {
    final s = state;
    if (s is! AuthAuthenticated) return;
    final updated = await _repo.updateAvatar(avatarBase64);
    emit(s.copyWith(user: updated));
    await SecureStorage.saveUserJson(updated.toJsonString());
  }

  /// Guarda idioma/tema en la cuenta; devuelve false si no se pudo (queda solo
  /// en el dispositivo).
  Future<bool> savePreferences({String? language, String? theme}) async {
    final s = state;
    if (s is! AuthAuthenticated) return true;
    try {
      final saved = await _repo.savePreferences(language: language, theme: theme);
      final updated = s.user.copyWith(language: saved.language, theme: saved.theme);
      emit(s.copyWith(user: updated));
      await SecureStorage.saveUserJson(updated.toJsonString());
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    await _repo.changePassword(currentPassword, newPassword);
  }

  Future<void> logout() async {
    await _repo.logout();
    emit(const AuthUnauthenticated());
  }
}
