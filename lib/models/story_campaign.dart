import 'character_data.dart';

/// A fictional tournament narrative drawing inspiration from distinct
/// African histories and storytelling traditions. It is not a retelling of
/// sacred narratives or a claim about historical events.
class StoryChapter {
  final int number;
  final String title;
  final String setting;
  final String narration;
  final String opponentId;
  final String rivalDialogue;
  final String victoryLine;

  const StoryChapter({
    required this.number,
    required this.title,
    required this.setting,
    required this.narration,
    required this.opponentId,
    required this.rivalDialogue,
    required this.victoryLine,
  });

  StoryChapter renumber(int value) => StoryChapter(
    number: value,
    title: title,
    setting: setting,
    narration: narration,
    opponentId: opponentId,
    rivalDialogue: rivalDialogue,
    victoryLine: victoryLine,
  );
}

class StoryCampaign {
  static const title = 'THE SHATTERED CROWN';
  static const synopsis =
      'When the Crown of Accord fractures, rival champions are drawn into '
      'the Ancestral Convergence. A mysterious force turns old rivalries into '
      'a contest for the future of the realms. Choose a champion, uncover the '
      'conspiracy and decide what unity will mean.';
  static const chapters = <StoryChapter>[
    StoryChapter(number: 1, title: 'A Call Beneath the Baobab', setting: 'Ancestral Baobab', narration: 'A message carried by the old winds summons the champions. The first challenger guards a clue hidden among the roots.', opponentId: 'anansi', rivalDialogue: 'Stories change when the listener becomes the hero. Tell me, champion: whose story will your victory serve?', victoryLine: 'The trickster yields a fragment of the broken crown.'),
    StoryChapter(number: 2, title: 'The Scales Awaken', setting: 'Kingdom of Kush', narration: 'A guardian from the desert realm believes the fragments must never be reunited.', opponentId: 'anubis', rivalDialogue: 'A crown is not proof of worth. Show me the balance you claim to bring.', victoryLine: 'The guardian reveals that the fracture was deliberate.'),
    StoryChapter(number: 3, title: 'Tide of Memory', setting: 'The River Gate', narration: 'A powerful current carries a warning: someone is gathering the fragments to command the convergence.', opponentId: 'mami-wata', rivalDialogue: 'The river remembers every hand that tries to command it. Will you listen before you reach?', victoryLine: 'The river spirit points toward a hidden royal alliance.'),
    StoryChapter(number: 4, title: 'The Kandake’s Oath', setting: 'Meroë at Dusk', narration: 'A Kushite queen tests whether the chosen champion can carry the burden of the realms.', opponentId: 'amanirenas', rivalDialogue: 'A ruler protects more than a throne. Convince me that you understand the weight of a realm.', victoryLine: 'Amanirenas entrusts the champion with the next clue.'),
    StoryChapter(number: 5, title: 'The Storm Remembers', setting: 'The Storm Throne', narration: 'Thunder rolls across the throne as a force of the storm demands an answer for the broken accord.', opponentId: 'oya', rivalDialogue: 'Change arrives like a storm. Stand firm, and let us see what survives it.', victoryLine: 'The storm falls silent, revealing a name: the Pharaoh.'),
    StoryChapter(number: 6, title: 'The Golden Road', setting: 'The Great Rift', narration: 'A ruler of the western kingdoms challenges the champion to prove that power can serve more than one realm.', opponentId: 'mansa-musa', rivalDialogue: 'Wealth can build roads or walls. What will you build with the power you seek?', victoryLine: 'The final route to the convergence is revealed.'),
    StoryChapter(number: 7, title: 'The Sun’s Last Decree', setting: 'The Sun Temple', narration: 'The Pharaoh has gathered the fragments and intends to remake the accord by force.', opponentId: 'pharaoh', rivalDialogue: 'One crown. One command. No more uncertainty. Kneel, and I will end the struggle.', victoryLine: 'The crown is reclaimed, but its power is not yet settled.'),
    StoryChapter(number: 8, title: 'A New Accord', setting: 'The Ancestral Convergence', narration: 'The final champion stands before the fractured crown. The last battle will decide whether the realms are ruled by one will or bound by a freely chosen accord.', opponentId: 'sango', rivalDialogue: 'The crown is broken, but its fire remains. Will you rule through fear or stand with the realms?', victoryLine: 'The champions choose a new accord, and the realms begin to rebuild.'),
  ];

  /// Removes a mirror match and keeps chapter numbering contiguous.
  static List<StoryChapter> chaptersFor(String protagonistId) {
    final selected = chapters
        .where((chapter) => chapter.opponentId != protagonistId)
        .toList();
    return [
      for (var index = 0; index < selected.length; index++)
        selected[index].renumber(index + 1),
    ];
  }

  static List<String> opponentIdsFor(String protagonistId) =>
      chaptersFor(protagonistId).map((chapter) => chapter.opponentId).toList();

  static String opponentName(String id) => characterRoster
      .firstWhere((character) => character.id == id,
          orElse: () => characterRoster.first)
      .name;
}
