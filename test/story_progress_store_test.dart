import 'dart::convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/game/story_progress_store.dart';

void main() {
  group('StoryProgress persistence model', () {
    test('round-trips an active campaign through JSON', () {
      const progress = StoryProgress(
        protagonistId: 'yemoja',
        arenaId: 'ile-ife-courtyard',
        difficulty: 'adept',
        nextChapterIndex: 3,
        victories: 3,
      );
      final decoded = StoryProgress.fromJson(
        jsonDecode(jsonEncode(progress.toJson())) as Map<String, dynamic>,
      );
      expect(decoded.protagonistId, progress.protagonistId);
      expect(decoded.arenaId, progress.arenaId);
      expect(decoded.difficulty, progress.difficulty);
      expect(decoded.nextChapterIndex, 3);
      expect(decoded.victories, 3);
      expect(decoded.failed, isFalse);
      expect(decoded.completed, isFalse);
    });

    test('stores terminal state and ending text', () {
      const progress = StoryProgress(
        protagonistId: 'queen-amina',
        arenaId: 'ile-ife-courtyard',
        difficulty: 'champion',
        nextChapterIndex: 7,
        victories: 7,
        completed: true,
        ending: 'A federation of equals is formed.',
      );
      final decoded = StoryProgress.fromJson(progress.toJson());
      expect(decoded.completed, isTrue);
      expect(decoded.ending, contains('federation'));
    });
  });
}
