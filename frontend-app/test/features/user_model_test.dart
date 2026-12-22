import 'package:flutter_test/flutter_test.dart';
import 'package:minimu_app/features/auth/domain/user_model.dart';

void main() {
  const json = {
    'id': 'u1',
    'name': 'Ana Pérez',
    'email': 'ana@test.com',
    'role': 'TEACHER',
    'language': 'fr',
    'theme': 'dark',
  };

  test('fromJson lee idioma y tema de la cuenta', () {
    final u = UserModel.fromJson(json);
    expect(u.role, UserRole.teacher);
    expect(u.language, 'fr');
    expect(u.theme, 'dark');
  });

  test('fromJson tolera respuestas sin preferencias (sesiones antiguas)', () {
    final u = UserModel.fromJson({...json}..remove('language')..remove('theme'));
    expect(u.language, isNull);
    expect(u.theme, isNull);
  });

  test('toJson/fromJsonString conservan las preferencias', () {
    final u = UserModel.fromJsonString(UserModel.fromJson(json).toJsonString());
    expect(u.language, 'fr');
    expect(u.theme, 'dark');
  });

  test('copyWith actualiza preferencias sin perder el avatar', () {
    final u = UserModel.fromJson({...json, 'avatar': 'x'})
        .copyWith(language: 'pt', theme: 'light');
    expect(u.language, 'pt');
    expect(u.theme, 'light');
    expect(u.avatarUrl, 'x');
  });

  test('UserRole.fromString es insensible a mayúsculas', () {
    expect(UserRole.fromString('rector'), UserRole.rector);
    expect(UserRole.fromString('SUPERADMIN'), UserRole.superadmin);
  });
}
