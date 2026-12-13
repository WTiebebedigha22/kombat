import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/models/character_data.dart';

void main() {
  group('Character roster', () {
    test('has unique character identifiers', () {
      expect(
        characterRoster.map((character) => character.id).toSet().length,
        characterRoster.length,
      );
    });

    test('every roster entry has a model asset path', () {
      for (final character in characterRoster) {
        expect(character.modelPath, startsWith('assets/models/generic/'));
        expect(character.modelPath, endsWith('.glb'));
      }
    });

    test('contains mythology and multiple African cultural references', () {
      expect(characterRoster.any((character) => character.id == 'horus'), isTrue);
      expect(characterRoster.any((character) => character.id == 'anubis'), isTrue);
      expect(characterRoster.map((character) => character.culture).toSet().length, greaterThan(2));
    });
  });
}
