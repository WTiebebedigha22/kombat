import 'dart:math';

import '../components/fighters/fighter_components.dart';
import '../components/fighters/fighter_state.dart';
import '../models/game_mode.dart';
import 'opponent_pattern_model.dart';

/// Utility-based, frame-rate-independent opponent controller.
class CombatAi {
  final FighterComponent self;
  final FighterComponent opponent;
  final AiDifficulty difficulty;
  final Random _random;
  double _decisionTimer = 0;
  double _actionCooldown = 0;
  bool enabled = true;
  final OpponentPatternModel patterns = OpponentPatternModel();
  String? _lastObservedAttackState;

  CombatAi({
    required this.self,
    required this.opponent,
    this.difficulty = AiDifficulty.adept,
    int? seed,
  }) : _random = Random(seed);

  double get _reactionDelay {
    switch (difficulty) {
      case AiDifficulty.novice: return 0.72;
      case AiDifficulty.adept: return 0.38;
      case AiDifficulty.champion: return 0.18;
    }
  }

  double get _aggression {
    switch (difficulty) {
      case AiDifficulty.novice: return 0.35;
      case AiDifficulty.adept: return 0.62;
      case AiDifficulty.champion: return 0.82;
    }
  }

  void update(double dt) {
    if (!enabled || self.health <= 0 || opponent.health <= 0) return;
    _decisionTimer -= dt;
    _actionCooldown = max(0, _actionCooldown - dt).toDouble();
    final dx = opponent.position.x - self.position.x;
    self.facingRight = dx >= 0;
    final distance = dx.abs();
    final opponentAttackState = opponent.state.name;
    if (opponentAttackState != _lastObservedAttackState) {
      patterns.record(opponentAttackState);
      _lastObservedAttackState = opponentAttackState;
    }

    if (self.state == FighterState.hit ||
        self.state == FighterState.knockedDown ||
        self.state == FighterState.jumping ||
        ((self.state == FighterState.punching ||
          self.state == FighterState.kicking ||
          self.state == FighterState.special ||
          self.state == FighterState.launching) &&
          !self.canCancelAttack)) {
      return;
    }
    if (self.canCancelAttack && distance < self.specialRange + 0.35) {
      if (self.superMeter.canSpend(self.specialMeterCost) && self.performSpecial()) {
        _actionCooldown = difficulty == AiDifficulty.champion ? 0.72 : 0.95;
        return;
      }
      if (distance < 1.8 && _random.nextDouble() < _aggression) {
        self.performKick();
        _actionCooldown = 0.55;
        return;
      }
    }
    if (_decisionTimer > 0) {
      _maintainSpacing(distance, dt);
      return;
    }
    _decisionTimer = _reactionDelay * (0.8 + _random.nextDouble() * 0.4);
    final threat = opponent.state == FighterState.punching ||
        opponent.state == FighterState.kicking ||
        opponent.state == FighterState.special;
    final lowHealth = self.health / self.maxHealth < 0.28;

    if (threat && distance < 2.1 &&
        (difficulty == AiDifficulty.champion || _random.nextDouble() < 0.7)) {
      final learnedResponse = patterns.recommendedResponse;
      final learnedChance = (patterns.repetitionPressure * 0.65).clamp(0.0, 0.65);
      final parryChance = learnedResponse == 'parry'
          ? max(0.62, difficulty == AiDifficulty.champion ? 0.62 : 0.28)
          : learnedResponse == 'block'
              ? 0.08
              : (difficulty == AiDifficulty.champion ? 0.62 : 0.28);
      final shouldCounter = learnedResponse == 'block'
          ? false
          : _random.nextDouble() <
              (learnedResponse == null ? parryChance : learnedChance + 0.2);
      if (shouldCounter && self.performParry()) {
        _actionCooldown = 0.24;
        return;
      } else {
        self.block();
      }
      _actionCooldown = 0.24;
      return;
    }
    self.unblock();
    if (_actionCooldown > 0) return;

    if (self.superMeter.canSpend(self.specialMeterCost) &&
        distance < self.specialRange + 0.5 &&
        _random.nextDouble() < _aggression * 0.55) {
      if (self.performSpecial()) {
        _actionCooldown = difficulty == AiDifficulty.champion ? 1.0 : 1.3;
        return;
      }
    }
    if (distance > 2.25) {
      self.moveForward(dt);
      return;
    }
    if (distance < 1.15 && lowHealth && _random.nextDouble() < 0.45) {
      self.moveBackward(dt);
      return;
    }
    final roll = _random.nextDouble();
    if (distance < 1.75 && roll < _aggression * 0.58) {
      self.performKick();
      _actionCooldown = difficulty == AiDifficulty.champion ? 0.62 : 0.82;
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

  void _maintainSpacing(double distance, double dt) {
    if (distance > 3.0) self.moveForward(dt);
    if (distance < 0.9 && _random.nextDouble() < 0.08) {
      self.moveBackward(dt);
    }
  }

  void reset() {
    _decisionTimer = 0;
    _actionCooldown = 0;
    _lastObservedAttackState = null;
    patterns.reset();
    self.unblock();
  }
}
