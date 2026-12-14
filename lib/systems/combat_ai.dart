import 'dart:math';

import '../components/fighters/fighter_components.dart';
import '../components/fighters/fighter_state.dart';
import '../models/game_mode.dart';

/// Learns the opponent's preferred attack from observed attack-state changes.
class OpponentMoveProfile {
  int punches = 0;
  int kicks = 0;
  FighterState? _lastObservedAttack;

  int get totalAttacks => punches + kicks;

  void observe(FighterState state) {
    if (state == _lastObservedAttack) return;
    if (state == FighterState.punching) {
      punches++;
      _lastObservedAttack = state;
    } else if (state == FighterState.kicking) {
      kicks++;
      _lastObservedAttack = state;
    } else {
      _lastObservedAttack = null;
    }
  }

  /// Returns a probability between 0.42 and 0.87 for blocking [incoming].
  /// With no history, the model uses a neutral baseline.
  double blockProbability(FighterState incoming) {
    if (incoming != FighterState.punching &&
        incoming != FighterState.kicking) {
      return 0;
    }
    if (totalAttacks == 0) return 0.55;
    final preferredCount =
        incoming == FighterState.punching ? punches : kicks;
    final frequency = preferredCount / totalAttacks;
    return (0.42 + frequency * 0.45).clamp(0.42, 0.87).toDouble();
  }

  void reset() {
    punches = 0;
    kicks = 0;
    _lastObservedAttack = null;
  }
}

/// Utility-based opponent controller with adaptive defense and frame-scaled
/// movement. Reaction and aggression are tuned by the selected difficulty.
class CombatAi {
  final FighterComponent self;
  final FighterComponent opponent;
  final AiDifficulty difficulty;
  final Random _random;
  final OpponentMoveProfile opponentProfile = OpponentMoveProfile();
  double _decisionTimer = 0;
  double _actionCooldown = 0;
  bool enabled = true;

  CombatAi({
    required this.self,
    required this.opponent,
    this.difficulty = AiDifficulty.adept,
    int? seed,
  }) : _random = Random(seed);

  double get _reactionDelay {
    switch (difficulty) {
      case AiDifficulty.novice:
        return 0.72;
      case AiDifficulty.adept:
        return 0.38;
      case AiDifficulty.champion:
        return 0.18;
    }
  }

  double get _aggression {
    switch (difficulty) {
      case AiDifficulty.novice:
        return 0.35;
      case AiDifficulty.adept:
        return 0.62;
      case AiDifficulty.champion:
        return 0.82;
    }
  }

  void update(double dt) {
    if (!enabled || self.health <= 0 || opponent.health <= 0 || dt <= 0) {
      return;
    }

    opponentProfile.observe(opponent.state);
    _decisionTimer -= dt;
    _actionCooldown = max(0, _actionCooldown - dt).toDouble();

    final dx = opponent.position.x - self.position.x;
    self.facingRight = dx >= 0;
    final distance = dx.abs();

    if (self.state == FighterState.hit ||
        self.state == FighterState.knockedDown ||
        self.state == FighterState.punching ||
        self.state == FighterState.kicking ||
        self.state == FighterState.jumping) {
      return;
    }

    if (_decisionTimer > 0) {
      _maintainSpacing(distance, dt);
      return;
    }

    _decisionTimer = _reactionDelay * (0.8 + _random.nextDouble() * 0.4);
    final incomingAttack = opponent.state;
    final threat = incomingAttack == FighterState.punching ||
        incomingAttack == FighterState.kicking;
    final lowHealth = self.health / self.maxHealth < 0.28;

    if (threat && distance < 2.1 && _shouldBlock(incomingAttack)) {
      self.block();
      _actionCooldown = 0.24;
      return;
    }

    self.unblock();
    if (_actionCooldown > 0) return;

    if (distance > 2.25) {
      self.moveForward(dt);
      return;
    }
    if (distance < 1.15 &&
        lowHealth &&
        _random.nextDouble() < 0.45) {
      self.moveBackward(dt);
      return;
    }

    final roll = _random.nextDouble();
    if (distance < 1.75 && roll < _aggression * 0.58) {
      self.performKick();
      _actionCooldown =
          difficulty == AiDifficulty.champion ? 0.62 : 0.82;
    } else if (distance < 1.45 && roll < _aggression) {
      self.performPunch();
      _actionCooldown = 0.58;
    } else if (roll < 0.18) {
      self.block();
      _actionCooldown = 0.3;
    } else {
      _maintainSpacing(distance, dt);
    }
  }

  bool _shouldBlock(FighterState incomingAttack) {
    var probability = opponentProfile.blockProbability(incomingAttack);
    switch (difficulty) {
      case AiDifficulty.novice:
        probability -= 0.15;
      case AiDifficulty.adept:
        break;
      case AiDifficulty.champion:
        probability += 0.1;
    }
    probability = probability.clamp(0.2, 0.95).toDouble();
    return _random.nextDouble() < probability;
  }

  void _maintainSpacing(double distance, double dt) {
    if (distance > 3.0) {
      self.moveForward(dt);
    } else if (distance < 0.9 && _random.nextDouble() < 0.08) {
      self.moveBackward(dt);
    } else {
      self.stopMoving();
    }
  }

  void reset() {
    _decisionTimer = 0;
    _actionCooldown = 0;
    opponentProfile.reset();
    self.unblock();
    self.stopMoving();
  }
}
