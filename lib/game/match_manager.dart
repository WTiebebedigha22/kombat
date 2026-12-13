import 'package:flame/components.dart';
import '../components/fighters/fighter_components.dart';
import '../components/fighters/fighter_state.dart';

enum MatchState { ready, fighting, roundEnd, matchEnd }

class MatchManager extends Component {
  final FighterComponent fighter1;
  final FighterComponent fighter2;
  MatchState state = MatchState.ready;
  int round = 1;
  int maxRounds = 3;
  int player1Wins = 0;
  int player2Wins = 0;
  double _roundTransition = 0;

  MatchManager({required this.fighter1, required this.fighter2});

  @override
  void update(double dt) {
    super.update(dt);
    if (state == MatchState.fighting) {
      if (fighter1.health <= 0 || fighter2.health <= 0) _finishRound();
    } else if (state == MatchState.roundEnd) {
      _roundTransition -= dt;
      if (_roundTransition <= 0) {
        round++;
        startRound();
      }
    }
  }

  void startMatch() {
    round = 1;
    player1Wins = 0;
    player2Wins = 0;
    startRound();
  }

  void startRound() {
    state = MatchState.fighting;
    fighter1.resetForRound(x: -3);
    fighter2.resetForRound(x: 3);
  }

  void _finishRound() {
    state = MatchState.roundEnd;
    if (fighter1.health <= 0 && fighter2.health <= 0) {
      // Double knockout: draw.
    } else if (fighter1.health <= 0) {
      player2Wins++;
    } else {
      player1Wins++;
    }
    final winsNeeded = (maxRounds ~/ 2) + 1;
    if (player1Wins >= winsNeeded || player2Wins >= winsNeeded) {
      state = MatchState.matchEnd;
    } else {
      _roundTransition = 2.0;
    }
  }
}
