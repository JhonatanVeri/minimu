// =============================================================================
// Archivo      : lib/core/config/app_config.dart
// Descripción  : Configuración estática de la aplicación. Expone la URL base
//                del API, que puede sobrescribirse en tiempo de compilación
//                mediante --dart-define=API_BASE_URL=... sin modificar el código.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : (ninguna)
// =============================================================================

// -----------------------------------------------------------------------------
// Clase        : AppConfig
// Tipo         : Clase estática / configuración
// Descripción  : Centraliza las constantes de configuración de build. El valor
//                de apiBaseUrl se inyecta con --dart-define en CI/CD o al
//                compilar manualmente; si no se suministra usa localhost:8000.
// Atributos    : apiBaseUrl — URL base del API REST (con /api al final)
// Uso          : AppConfig.apiBaseUrl  →  'http://10.0.2.2:8000/api'
// -----------------------------------------------------------------------------
class AppConfig {
  // Overridden at build time with: --dart-define=API_BASE_URL=https://api.example.com/api
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000/api',
  );

  // Override for Android emulator: --dart-define=API_BASE_URL=http://10.0.2.2:8000/api
}
