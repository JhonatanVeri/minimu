// =============================================================================
// Archivo      : lib/core/network/dio_client.dart
// Descripción  : Singleton Dio con interceptor JWT automático. El interceptor
//                adjunta el Bearer token en cada request y reintenta
//                transparentemente tras renovar el refresh token en caso de 401.
//                Las peticiones en cola durante el refresh se procesan al terminar.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : dio, api_constants, secure_storage
// =============================================================================

import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../storage/secure_storage.dart';

/// Instancia global de Dio configurada con baseUrl y el interceptor JWT.
final dio = buildDio();

/// Se llama cuando el servidor rechaza el refresh token y la sesión ya no sirve.
void Function()? onSessionExpired;

/// Crea el cliente. `adapter` permite sustituir la red en las pruebas.
Dio buildDio({HttpClientAdapter? adapter}) {
  Dio base() {
    final client = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );
    if (adapter != null) client.httpClientAdapter = adapter;
    return client;
  }

  // El segundo cliente no lleva interceptores: si el refresh o un reintento
  // volvieran a pasar por aquí, un 401 se quedaría esperándose a sí mismo.
  return base()..interceptors.add(_AuthInterceptor(base()));
}

/// Adjunta el access token y, ante un 401, lo renueva una sola vez para todas
/// las peticiones que estén esperando.
class _AuthInterceptor extends Interceptor {
  final Dio _plain;
  Future<String?>? _refreshing;

  _AuthInterceptor(this._plain);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await SecureStorage.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Un 401 al iniciar sesión es una credencial errada, no una sesión vencida
    final path = err.requestOptions.path;
    final isSignIn = path.startsWith('/auth/login') ||
        path.startsWith('/auth/2fa') ||
        path.startsWith('/auth/password');
    if (err.response?.statusCode != 401 || isSignIn) return handler.next(err);

    final access = await (_refreshing ??=
        _refresh().whenComplete(() => _refreshing = null));
    if (access == null) return handler.next(err);

    final options = err.requestOptions;
    options.headers['Authorization'] = 'Bearer $access';
    try {
      handler.resolve(await _plain.fetch(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  /// Devuelve el nuevo access token, o null si no se pudo renovar. Solo se
  /// cierra la sesión cuando el servidor rechaza el token, no si falla la red.
  Future<String?> _refresh() async {
    try {
      final refresh = await SecureStorage.getRefreshToken();
      if (refresh == null) return null;
      final response = await _plain.post(
        ApiConstants.refresh,
        data: {'refresh': refresh},
      );
      final access = response.data['access'] as String;
      await SecureStorage.saveTokens(
        access: access,
        refresh: response.data['refresh'] as String? ?? refresh,
      );
      return access;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 400 || status == 401) {
        await SecureStorage.clear();
        onSessionExpired?.call();
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
