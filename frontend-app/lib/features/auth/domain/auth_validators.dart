// =============================================================================
// Archivo      : lib/features/auth/domain/auth_validators.dart
// Descripción  : Validadores puros de los formularios de autenticación.
//                Reflejan frontend-web/lib/auth/validators.ts (mismas reglas).
// =============================================================================

final _emailRe = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

bool isValidEmail(String value) => _emailRe.hasMatch(value.trim());

const int kPasswordMin = 8;

class PasswordChecks {
  final bool min;
  final bool mix;
  const PasswordChecks({required this.min, required this.mix});
}

PasswordChecks passwordChecks(String pw) => PasswordChecks(
      min: pw.length >= kPasswordMin,
      mix: RegExp('[A-Za-z]').hasMatch(pw) && RegExp(r'\d').hasMatch(pw),
    );

/// 0 (muy débil) … 4 (excelente). Solo orientativo: la regla dura es kPasswordMin.
int passwordStrength(String pw) {
  if (pw.isEmpty) return 0;
  var score = 0;
  if (pw.length >= kPasswordMin) score++;
  if (pw.length >= 12) score++;
  if (RegExp('[a-z]').hasMatch(pw) && RegExp('[A-Z]').hasMatch(pw)) score++;
  if (RegExp(r'\d').hasMatch(pw) && RegExp('[A-Za-z]').hasMatch(pw)) score++;
  if (RegExp('[^A-Za-z0-9]').hasMatch(pw)) score++;
  if (pw.length < kPasswordMin) return score > 1 ? 1 : 0;
  return score > 4 ? 4 : score;
}

/// Solo dígitos, recortado a [length].
String sanitizeOtp(String raw, [int length = 6]) {
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  return digits.length > length ? digits.substring(0, length) : digits;
}

/// 125 → "02:05"
String formatMmSs(int totalSeconds) {
  final s = totalSeconds < 0 ? 0 : totalSeconds;
  final m = (s ~/ 60).toString().padLeft(2, '0');
  final r = (s % 60).toString().padLeft(2, '0');
  return '$m:$r';
}
