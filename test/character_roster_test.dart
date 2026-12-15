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

    test('contains the expanded roster across distinct African traditions', () {
      expect(characterRoster, hasLength(12));
      expect(characterRoster.map((character) => character.culture).toSet().length, greaterThan(5));
      expect(characterRoster.map((character) => character.id), containsAll([
        'sango', 'oshun', 'oya', 'anansi', 'mami-wata', 'nana-buluku',
      ]));
    });

    test('new fighters are explicitly marked as temporary visual placeholders', () {
      final newFighters = characterRoster.where((character) => [
        'sango', 'oshun', 'oya', 'anansi', 'mami-wata', 'nana-buluku',
      ].contains(character.id));
      expect(newFighters, hasLength(6));
      expect(newFighters.every((character) => character.usesPlaceholderModel), isTrue);
    });

    test('contains mythology and multiple African cultural references', () {
      expect(characterRoster.any((character) => character.id == 'horus'), isTrue);
      expect(characterRoster.any((character) => character.id == 'anubis'), isTrue);
      expect(characterRoster.map((character) => character.culture).toSet().length, greaterThan(2));
    });
  });
}
