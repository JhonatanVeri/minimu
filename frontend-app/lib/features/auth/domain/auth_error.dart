// =============================================================================
// Archivo      : lib/features/auth/domain/auth_error.dart
// Descripción  : Traduce una AuthException del backend a un mensaje localizado.
//                Usa el `code` estable y, como respaldo, el estado HTTP; nunca
//                muestra el texto crudo del servidor. Refleja
//                frontend-web/lib/auth/errors.ts.
// =============================================================================

import '../../../l10n/app_localizations.dart';
import '../data/auth_repository.dart';

class AuthErrorView {
  final String message;

  /// Cuenta bloqueada: la UI debe mostrar el aviso destacado de bloqueo.
  final bool locked;

  /// Segundos restantes del bloqueo si el servidor los informó.
  final int? retryAfter;
  const AuthErrorView(this.message, {this.locked = false, this.retryAfter});
}

enum AuthErrorContext { login, otp, resetRequest, resetConfirm, resend }

AuthErrorView authErrorView(
  AppLocalizations l10n,
  Object error, {
  AuthErrorContext context = AuthErrorContext.login,
}) {
  if (error is! AuthException) return AuthErrorView(l10n.authErrorsGeneric);
  if (error.isNetwork) return AuthErrorView(l10n.authErrorsNetwork);

  final minutes = error.lockoutMinutes ?? 15;
  AuthErrorView lockedView(int? retryAfter) => AuthErrorView(
        l10n.authErrorsLocked(minutes),
        locked: true,
        retryAfter: retryAfter,
      );

  switch (error.code) {
    case 'ACCOUNT_LOCKED':
      return lockedView(error.retryAfter);
    case 'ACCOUNT_INACTIVE':
      return AuthErrorView(l10n.authErrorsInactive);
    case 'INVALID_OTP':
      return AuthErrorView(l10n.authErrorsInvalidOtp);
    case 'INVALID_CREDENTIALS':
      final left = error.attemptsLeft;
      if (left == 0) return lockedView(null);
      if (left != null && left <= 3) {
        return AuthErrorView(left == 1
            ? l10n.authErrorsAttemptsLeftOne
            : l10n.authErrorsAttemptsLeft(left));
      }
      return AuthErrorView(l10n.authErrorsInvalidCredentials);
  }

  // Respaldo por contexto/estado HTTP (servidor sin códigos).
  if (error.statusCode == 401 && context == AuthErrorContext.login) {
    return AuthErrorView(l10n.authErrorsInvalidCredentials);
  }
  if (error.statusCode == 403) {
    return RegExp('bloquead', caseSensitive: false).hasMatch(error.message)
        ? lockedView(error.retryAfter)
        : AuthErrorView(l10n.authErrorsInactive);
  }
  return AuthErrorView(switch (context) {
    AuthErrorContext.otp => l10n.authErrorsInvalidOtp,
    AuthErrorContext.resetRequest => l10n.authErrorsResetSend,
    AuthErrorContext.resetConfirm => l10n.authErrorsResetInvalid,
    AuthErrorContext.resend => l10n.authErrorsResendFailed,
    AuthErrorContext.login => l10n.authErrorsGeneric,
  });
}
