import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/models/character_data.dart';
import 'package:kombat/models/story_campaign.dart';

void main() {
  group('Story campaign', () {
    test('contains eight chapters with valid roster opponents', () {
      expect(StoryCampaign.chapters, hasLength(8));
      final ids = characterRoster.map((fighter) => fighter.id).toSet();
      expect(StoryCampaign.chapters.every((chapter) => ids.contains(chapter.opponentId)), isTrue);
    });

    test('does not schedule the selected protagonist as their own opponent', () {
      for (final fighter in characterRoster) {
        final opponents = StoryCampaign.opponentIdsFor(fighter.id);
        expect(opponents, isNotEmpty);
        expect(opponents, isNot(contains(fighter.id)));
      }
    });

    test('expanded roster has sixteen unique fighters', () {
      expect(characterRoster, hasLength(16));
      expect(characterRoster.map((fighter) => fighter.id).toSet(), hasLength(16));
    });
  });
}
