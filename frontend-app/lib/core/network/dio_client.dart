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
final dio = _buildDio();

// ···············································································
// Función      : _buildDio
// Descripción  : Crea y configura la instancia Dio con timeouts de 15 s,
//                Content-Type JSON y el interceptor de autenticación.
// Retorna      : Dio — instancia lista para uso global.
// ···············································································
Dio _buildDio() {
  final client = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  client.interceptors.add(_AuthInterceptor(client));
  return client;
}

// -----------------------------------------------------------------------------
// Clase        : _AuthInterceptor
// Tipo         : Interceptor (Dio)
// Descripción  : Interceptor privado que adjunta el Bearer token en cada
//                request y maneja la renovación automática del access token
//                cuando el servidor responde 401. Las peticiones que llegan
//                durante un refresh activo se encolan y se procesan al terminar.
// Atributos    : _dio          — cliente Dio reutilizado para el request de refresh
//                _isRefreshing — flag para evitar refreshes concurrentes
//                _queue        — cola de (options, handler) pendientes
// Uso          : Se agrega automáticamente al cliente en _buildDio().
// -----------------------------------------------------------------------------
class _AuthInterceptor extends Interceptor {
  final Dio _dio;
  bool _isRefreshing = false;
  final _queue = <({RequestOptions options, ErrorInterceptorHandler handler})>[];

  _AuthInterceptor(this._dio);

  // ···········································································
  // Método       : onRequest
  // Descripción  : Adjunta el Bearer token al header Authorization de cada
  //                request saliente, si existe un access token almacenado.
  // Parámetros   : options — opciones del request en curso
  //                handler — manejador del interceptor Dio
  // ···········································································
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

  // ···········································································
  // Método       : onError
  // Descripción  : Captura respuestas 401. Si no hay refresh en curso, intenta
  //                renovar el token y reintenta el request original. Si el
  //                refresh falla, limpia el storage y propaga el error.
  // Parámetros   : err     — excepción Dio con la respuesta 401
  //                handler — manejador para resolver o propagar el error
  // ···········································································
  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    // Si ya hay un refresh en curso, encolar este request
    if (_isRefreshing) {
      _queue.add((options: err.requestOptions, handler: handler));
      return;
    }

    _isRefreshing = true;
    try {
      final refresh = await SecureStorage.getRefreshToken();
      if (refresh == null) {
        await SecureStorage.clear();
        _flushQueue(null, err);
        return handler.next(err);
      }

      final response = await _dio.post(
        ApiConstants.refresh,
        data: {'refresh': refresh},
        options: Options(headers: {'Authorization': null}),
      );

      final newAccess  = response.data['access'] as String;
      final newRefresh = response.data['refresh'] as String? ?? refresh;
      await SecureStorage.saveTokens(access: newAccess, refresh: newRefresh);

      // Reintentar request original con nuevo token
      final retryOptions = err.requestOptions;
      retryOptions.headers['Authorization'] = 'Bearer $newAccess';
      final retryResponse = await _dio.fetch(retryOptions);

      _flushQueue(newAccess, err);
      return handler.resolve(retryResponse);
    } catch (_) {
      await SecureStorage.clear();
      _flushQueue(null, err);
      handler.next(err);
    } finally {
      _isRefreshing = false;
    }
  }

  // ···········································································
  // Método       : _flushQueue
  // Descripción  : Procesa todas las peticiones encoladas durante el refresh.
  //                Si newToken != null las reintenta; si es null las rechaza.
  // Parámetros   : newToken    — nuevo access token o null si el refresh falló
  //                originalErr — error original para rechazar peticiones en cola
  // ···········································································
  Future<void> _flushQueue(String? newToken, DioException originalErr) async {
    final pending = List.of(_queue);
    _queue.clear();
    for (final item in pending) {
      if (newToken != null) {
        item.options.headers['Authorization'] = 'Bearer $newToken';
        try {
          final res = await _dio.fetch(item.options);
          item.handler.resolve(res);
        } catch (e) {
          item.handler.next(e is DioException ? e : originalErr);
        }
      } else {
        item.handler.next(DioException(
          requestOptions: item.options,
          type: DioExceptionType.unknown,
        ));
      }
    }
  }
}
