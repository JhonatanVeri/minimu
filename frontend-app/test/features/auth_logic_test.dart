import 'package:flutter_test/flutter_test.dart';
import 'package:minimu_app/features/auth/data/auth_repository.dart';
import 'package:minimu_app/features/auth/domain/auth_error.dart';
import 'package:minimu_app/features/auth/domain/auth_validators.dart';
import 'package:minimu_app/l10n/app_localizations_en.dart';
import 'package:minimu_app/l10n/app_localizations_es.dart';
import 'package:minimu_app/l10n/app_localizations_fr.dart';
import 'package:minimu_app/l10n/app_localizations_pt.dart';

void main() {
  group('isValidEmail', () {
    for (final ok in ['a@b.co', 'nombre.apellido@colegio.edu.co', ' x@y.org ']) {
      test('acepta "$ok"', () => expect(isValidEmail(ok), isTrue));
    }
    for (final bad in ['', 'a', 'a@b', 'a@b.', '@b.co', 'a b@c.co', 'a@b.c']) {
      test('rechaza "$bad"', () => expect(isValidEmail(bad), isFalse));
    }
  });

  group('contraseña (misma regla que la web)', () {
    test('checks: longitud y mezcla', () {
      expect(passwordChecks('abc').min, isFalse);
      expect(passwordChecks('abcdefgh').min, isTrue);
      expect(passwordChecks('abcdefgh').mix, isFalse);
      expect(passwordChecks('abcd1234').mix, isTrue);
    });
    test('strength monótona y acotada', () {
      expect(passwordStrength(''), 0);
      expect(passwordStrength('abc'), 0);
      expect(passwordStrength('Abcdefg1'), greaterThan(passwordStrength('abcdefgh')));
      expect(passwordStrength('Abcdefgh1234!'), 4);
      expect(passwordStrength('Ab1!'), lessThanOrEqualTo(1));
    });
  });

  group('sanitizeOtp / formatMmSs', () {
    test('solo dígitos, recortado a 6', () {
      expect(sanitizeOtp('12a 34-5678'), '123456');
      expect(sanitizeOtp('abc'), '');
      expect(sanitizeOtp('99', 4), '99');
    });
    test('mm:ss', () {
      expect(formatMmSs(0), '00:00');
      expect(formatMmSs(125), '02:05');
      expect(formatMmSs(600), '10:00');
      expect(formatMmSs(-5), '00:00');
    });
  });

  group('authErrorView', () {
    final es = AppLocalizationsEs();
    AuthException ex({
      String? code,
      int? status,
      int? left,
      int? lock,
      int? retry,
      bool network = false,
      String message = 'x',
    }) =>
        AuthException(message,
            code: code,
            statusCode: status,
            attemptsLeft: left,
            lockoutMinutes: lock,
            retryAfter: retry,
            isNetwork: network);

    test('error que no es AuthException → genérico', () {
      expect(authErrorView(es, StateError('x')).message, es.authErrorsGeneric);
    });
    test('sin respuesta → red', () {
      expect(authErrorView(es, ex(network: true)).message, es.authErrorsNetwork);
    });
    test('intentos restantes', () {
      expect(authErrorView(es, ex(code: 'INVALID_CREDENTIALS', left: 3)).message,
          es.authErrorsAttemptsLeft(3));
      expect(authErrorView(es, ex(code: 'INVALID_CREDENTIALS', left: 1)).message,
          es.authErrorsAttemptsLeftOne);
      expect(authErrorView(es, ex(code: 'INVALID_CREDENTIALS', left: 4)).message,
          es.authErrorsInvalidCredentials);
    });
    test('el quinto intento avisa del bloqueo de 15 minutos', () {
      final v = authErrorView(
          es, ex(code: 'INVALID_CREDENTIALS', left: 0, lock: 15));
      expect(v.locked, isTrue);
      expect(v.message, es.authErrorsLocked(15));
    });
    test('cuenta bloqueada conserva retry_after', () {
      final v = authErrorView(es, ex(code: 'ACCOUNT_LOCKED', retry: 540));
      expect(v.locked, isTrue);
      expect(v.retryAfter, 540);
    });
    test('inactiva y OTP inválido', () {
      expect(authErrorView(es, ex(code: 'ACCOUNT_INACTIVE')).message,
          es.authErrorsInactive);
      expect(authErrorView(es, ex(code: 'INVALID_OTP')).message,
          es.authErrorsInvalidOtp);
    });
    test('respaldo por estado HTTP (servidor antiguo)', () {
      expect(authErrorView(es, ex(status: 401)).message,
          es.authErrorsInvalidCredentials);
      expect(
          authErrorView(es, ex(status: 403, message: 'Cuenta bloqueada temporalmente'))
              .locked,
          isTrue);
      expect(authErrorView(es, ex(status: 403, message: 'Usuario inactivo')).message,
          es.authErrorsInactive);
    });
    test('respaldo según el contexto', () {
      expect(
          authErrorView(es, ex(status: 500),
                  context: AuthErrorContext.resetRequest)
              .message,
          es.authErrorsResetSend);
      expect(
          authErrorView(es, ex(status: 400),
                  context: AuthErrorContext.resetConfirm)
              .message,
          es.authErrorsResetInvalid);
      expect(authErrorView(es, ex(status: 401), context: AuthErrorContext.otp).message,
          es.authErrorsInvalidOtp);
    });
    test('los 4 idiomas producen mensajes distintos y no vacíos', () {
      final msgs = {
        AppLocalizationsEs().authErrorsInvalidOtp,
        AppLocalizationsEn().authErrorsInvalidOtp,
        AppLocalizationsFr().authErrorsInvalidOtp,
        AppLocalizationsPt().authErrorsInvalidOtp,
      };
      expect(msgs.length, 4);
      expect(msgs.every((m) => m.trim().isNotEmpty), isTrue);
    });
  });
}
