import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/models/character_data.dart';
import 'package:kombat/models/story_campaign.dart';

void main() {
  group('Story campaign', () {
    test('contains eight chapters with valid opponents and authored dialogue', () {
      expect(StoryCampaign.chapters, hasLength(8));
      final ids = characterRoster.map((fighter) => fighter.id).toSet();
      expect(StoryCampaign.chapters.every((chapter) => ids.contains(chapter.opponentId)), isTrue);
      for (final chapter in StoryCampaign.chapters) {
        expect(chapter.rivalDialogue, isNotEmpty, reason: chapter.title);
        expect(chapter.victoryLine, isNotEmpty, reason: chapter.title);
      }
    });

    test('does not schedule the selected protagonist as their own opponent and renumbers chapters', () {
      for (final fighter in characterRoster) {
        final chapters = StoryCampaign.chaptersFor(fighter.id);
        final opponents = chapters.map((chapter) => chapter.opponentId).toList();
        expect(chapters, hasLength(8), reason: fighter.id);
        expect(opponents, hasLength(8), reason: fighter.id);
        expect(opponents, isNot(contains(fighter.id)));
        expect(chapters.map((chapter) => chapter.number).toList(),
            List<int>.generate(chapters.length, (index) => index + 1));
      }
    });

    test('each playable champion receives a distinct campaign ending', () {
      final endings = characterRoster
          .map((fighter) => StoryCampaign.endingFor(fighter.id))
          .toSet();
      expect(endings, hasLength(characterRoster.length));
    });

    test('expanded roster has sixteen unique fighters', () {
      expect(characterRoster, hasLength(16));
      expect(characterRoster.map((fighter) => fighter.id).toSet(), hasLength(16));
    });
  });
}
