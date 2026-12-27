import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimu_app/core/network/dio_client.dart';
import 'package:minimu_app/core/storage/secure_storage.dart';

class _Server implements HttpClientAdapter {
  _Server(this.refreshStatus);
  final int refreshStatus;
  int refreshes = 0;

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    ResponseBody reply(int status, [String body = '{}']) =>
        ResponseBody.fromString(body, status, headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        });
    if (options.path.contains('refresh')) {
      refreshes++;
      return reply(refreshStatus, '{"access": "nuevo"}');
    }
    return reply(options.headers['Authorization'] == 'Bearer nuevo' ? 200 : 401);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => FlutterSecureStorage.setMockInitialValues(
      {'access_token': 'viejo', 'refresh_token': 'r'}));
  tearDown(() => onSessionExpired = null);

  test('renueva una sola vez y reintenta las peticiones en espera', () async {
    final server = _Server(200);
    final client = buildDio(adapter: server);
    final responses = await Future.wait([client.get('/a/'), client.get('/b/')])
        .timeout(const Duration(seconds: 3));
    expect(responses.map((r) => r.statusCode), [200, 200]);
    expect(server.refreshes, 1);
  });

  test('si el refresh está vencido falla y cierra la sesión', () async {
    var expired = 0;
    onSessionExpired = () => expired++;
    final client = buildDio(adapter: _Server(401));
    final requests = [client.get('/a/'), client.get('/b/')];
    for (final request in requests) {
      await expectLater(request.timeout(const Duration(seconds: 3)),
          throwsA(isA<DioException>()));
    }
    expect(expired, 1);
    expect(await SecureStorage.getRefreshToken(), isNull);
  });

  test('un fallo del servidor al renovar no cierra la sesión', () async {
    final client = buildDio(adapter: _Server(503));
    await expectLater(client.get('/a/'), throwsA(isA<DioException>()));
    expect(await SecureStorage.getRefreshToken(), 'r');
  });
}
