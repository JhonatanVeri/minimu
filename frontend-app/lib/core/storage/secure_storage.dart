// =============================================================================
// Archivo      : lib/core/storage/secure_storage.dart
// Descripción  : Abstracción de almacenamiento seguro para tokens JWT y datos
//                de sesión. Usa flutter_secure_storage en Android/iOS y
//                en Web los tokens quedan en memoria (sin Keychain/Keystore).
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_secure_storage, shared_preferences
// =============================================================================

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

// -----------------------------------------------------------------------------
// Clase        : SecureStorage
// Tipo         : Servicio de almacenamiento (métodos estáticos)
// Descripción  : Capa de abstracción sobre flutter_secure_storage y
//                shared_preferences. Detecta la plataforma con kIsWeb para
//                elegir el backend correcto. Provee métodos estáticos para
//                guardar, leer y borrar tokens JWT y datos de sesión JSON.
// Atributos    : _storage     — instancia FlutterSecureStorage con cifrado AES
//                _keyAccess   — clave del access token
//                _keyRefresh  — clave del refresh token
//                _keyUser     — clave del JSON de UserModel
//                _keyInstitution — clave del JSON de InstitutionModel
// Uso          : await SecureStorage.saveTokens(access: '...', refresh: '...');
//                final token = await SecureStorage.getAccessToken();
// -----------------------------------------------------------------------------
class SecureStorage {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  // En web no hay almacén cifrado: los tokens viven solo mientras la pestaña está abierta
  static String? _webAccess;
  static String? _webRefresh;

  static const _keyAccess = 'access_token';
  static const _keyRefresh = 'refresh_token';
  static const _keyUser = 'user_json';
  static const _keyInstitution = 'institution_json';

  // ── write ──────────────────────────────────────────────────────────────────

  static Future<void> saveTokens({
    required String access,
    required String refresh,
  }) async {
    if (kIsWeb) {
      _webAccess = access;
      _webRefresh = refresh;
      // Borra los que hayan guardado versiones anteriores
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyAccess);
      await prefs.remove(_keyRefresh);
    } else {
      await Future.wait([
        _storage.write(key: _keyAccess, value: access),
        _storage.write(key: _keyRefresh, value: refresh),
      ]);
    }
  }

  static Future<void> saveUserJson(String json) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyUser, json);
    } else {
      await _storage.write(key: _keyUser, value: json);
    }
  }

  static Future<void> saveInstitutionJson(String json) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyInstitution, json);
    } else {
      await _storage.write(key: _keyInstitution, value: json);
    }
  }

  // ── read ───────────────────────────────────────────────────────────────────

  static Future<String?> getAccessToken() async {
    if (kIsWeb) return _webAccess;
    return _storage.read(key: _keyAccess);
  }

  static Future<String?> getRefreshToken() async {
    if (kIsWeb) return _webRefresh;
    return _storage.read(key: _keyRefresh);
  }

  static Future<String?> getUserJson() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyUser);
    }
    return _storage.read(key: _keyUser);
  }

  static Future<String?> getInstitutionJson() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyInstitution);
    }
    return _storage.read(key: _keyInstitution);
  }

  // ── clear ──────────────────────────────────────────────────────────────────

  static Future<void> clear() async {
    if (kIsWeb) {
      _webAccess = _webRefresh = null;
      final prefs = await SharedPreferences.getInstance();
      await Future.wait([
        prefs.remove(_keyAccess),
        prefs.remove(_keyRefresh),
        prefs.remove(_keyUser),
        prefs.remove(_keyInstitution),
      ]);
    } else {
      await Future.wait([
        _storage.delete(key: _keyAccess),
        _storage.delete(key: _keyRefresh),
        _storage.delete(key: _keyUser),
        _storage.delete(key: _keyInstitution),
      ]);
    }
  }
}
