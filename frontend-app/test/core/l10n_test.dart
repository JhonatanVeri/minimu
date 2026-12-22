import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _arb(String lang) =>
    jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _keys(Map<String, dynamic> m) =>
    m.keys.where((k) => !k.startsWith('@')).toSet();

void main() {
  const langs = ['es', 'en', 'fr', 'pt'];

  for (final l in langs) {
    test('app_$l.arb tiene las mismas claves que es', () {
      expect(_keys(_arb(l)), _keys(_arb('es')));
    });
    test('app_$l.arb declara su @@locale y no tiene textos vacíos', () {
      final arb = _arb(l);
      expect(arb['@@locale'], l);
      for (final k in _keys(arb)) {
        expect((arb[k] as String).trim(), isNotEmpty, reason: '$l/$k');
      }
    });
  }
}
