import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class StoryProgress {
  final String protagonistId;
  final String arenaId;
  final String difficulty;
  final int nextChapterIndex;
  final int victories;
  final bool failed;
  final bool completed;
  final String? ending;

  const StoryProgress({
    required this.protagonistId,
    required this.arenaId,
    required this.difficulty,
    required this.nextChapterIndex,
    required this.victories,
    this.failed = false,
    this.completed = false,
    this.ending,
  });

  Map<String, Object?> toJson() => {
    'protagonistId': protagonistId,
    'arenaId': arenaId,
    'difficulty': difficulty,
    'nextChapterIndex': nextChapterIndex,
    'victories': victories,
    'failed': failed,
    'completed': completed,
    'ending': ending,
  };

  factory StoryProgress.fromJson(Map<String, dynamic> json) => StoryProgress(
    protagonistId: json['protagonistId'] as String,
    arenaId: json['arenaId'] as String,
    difficulty: json['difficulty'] as String,
    nextChapterIndex: (json['nextChapterIndex'] as num).toInt(),
    victories: (json['victories'] as num).toInt(),
    failed: json['failed'] as bool? ?? false,
    completed: json['completed'] as bool? ?? false,
    ending: json['ending'] as String?,
  );

  factory StoryProgress.fromOpponentIndex({
    required String protagonistId,
    required String arenaId,
    required String difficulty,
    required int nextChapterIndex,
    required int victories,
    bool failed = false,
    bool completed = false,
    String? ending,
  }) => StoryProgress(
    protagonistId: protagonistId,
    arenaId: arenaId,
    difficulty: difficulty,
    nextChapterIndex: nextChapterIndex,
    victories: victories,
    failed: failed,
    completed: completed,
    ending: ending,
  );
}

class StoryProgressStore {
  static const _key = 'kombat.story_progress.v1';

  Future<StoryProgress?> load() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_key);
    if (encoded == null) return null;
    try {
      return StoryProgress.fromJson(jsonDecode(encoded) as Map<String, dynamic>);
    } on FormatException {
      await preferences.remove(_key);
      return null;
    } on TypeError {
      await preferences.remove(_key);
      return null;
    }
  }

  Future<void> save(StoryProgress progress) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, jsonEncode(progress.toJson()));
  }

  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_key);
  }
}
