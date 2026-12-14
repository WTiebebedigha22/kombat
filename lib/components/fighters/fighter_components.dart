import 'package:flame_3d/components.dart';
import 'package:vector_math/vector_math.dart';
import '../../systems/super_meter.dart';
import 'fighter_state.dart';

/// Shared, frame-rate-independent fighter combat controller.
class FighterComponent extends Component3D {
  final FighterSide side;
  FighterState state = FighterState.idle;
  double health = 100;
  double maxHealth = 100;
  double punchDamage = 10;
  double kickDamage = 15;
  double specialDamage = 26;
  double specialRange = 2.4;
  double specialMeterCost = 50;
  double specialStartupFrames = 15;
  double specialActiveFrames = 6;
  double specialRecoveryFrames = 30;
  double specialHitboxHeight = 0.85;
  double specialVerticalOffset = 0.9;
  bool specialLaunches = false;
  bool infiniteHealth = false;
  double incomingDamageMultiplier = 1.0;
  double lastDamageTaken = 0;
  double speed = 2.5;
  double punchStartupMultiplier = 1.0;
  double kickStartupMultiplier = 1.0;
  double parryWindowDuration = 0.16;
  double counterDamage = 8;
  double _parryRemaining = 0;
  double _parryCooldownRemaining = 0;
  bool get canParry => _parryRemaining > 0;
  bool isBlocking = false;
  bool facingRight = true;
  final SuperMeter superMeter = SuperMeter();
  final List<Hitbox> hitboxes = [];
  Hitbox? bodyHitbox;

  double _stateElapsed = 0;
  double _jumpElapsed = 0;
  double _airborneElapsed = 0;
  bool _airRecoveryUsed = false;
  bool isAirRecovering = false;
  double _recoveryElapsed = 0;
  bool _attackHitboxSpawned = false;
  double _cancelWindowRemaining = 0;

  /// Hit-confirm cancels remain available briefly after a clean hit.
  bool get canCancelAttack => _cancelWindowRemaining > 0;

  /// Air-tech is available only during the early portion of a launch.
  bool get canAirRecover => state == FighterState.launched &&
      !_airRecoveryUsed && _airborneElapsed <= 0.48;

  bool performAirRecovery() {
    if (!canAirRecover || health <= 0) return false;
    _airRecoveryUsed = true;
    isAirRecovering = true;
    position.y = 0;
    position.x = (position.x + (facingRight ? -0.45 : 0.45))
        .clamp(-8.0, 8.0);
    _airborneElapsed = 0;
    _recoveryElapsed = 0;
    _stateElapsed = 0;
    state = FighterState.recovering;
    return true;
  }

  /// Compact live move-state readout for the training frame-data panel.
  String get debugFrameData {
    final attack = _pendingAttack;
    if (attack == null) return '${state.name.toUpperCase()}';
    final elapsedFrames = (_stateElapsed * 60).floor();
    final phase = _stateElapsed < attack.startup
        ? 'STARTUP'
        : _stateElapsed < attack.startup + attack.active
            ? 'ACTIVE'
            : 'RECOVERY';
    final cancel = canCancelAttack ? '  •  HIT-CANCEL READY' : '';
    return '${state.name.toUpperCase()}  •  F$elapsedFrames  •  $phase$cancel';
  }

  static const double _punchStartup = 5 / 60;
  static const double _punchActive = 3 / 60;
  static const double _punchRecovery = 12 / 60;
  static const double _kickStartup = 9 / 60;
  static const double _kickActive = 4 / 60;
  static const double _kickRecovery = 18 / 60;
  static const double _specialStartup = 15 / 60;
  static const double _specialActive = 6 / 60;
  static const double _specialRecovery = 30 / 60;
  static const double _jumpDuration = 0.55;
  static const double _launcherStartup = 10 / 60;
  static const double _launcherActive = 5 / 60;
  static const double _launcherRecovery = 24 / 60;
  static const double _throwRange = 1.45;

  FighterComponent({required this.side}) {
    facingRight = side == FighterSide.left;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    bodyHitbox = Hitbox(
      position: position,
      size: Vector3(1.0, 2.0, 0.8),
      damage: 0,
      activeDuration: double.infinity,
      owner: this,
    );
  }

  bool get _isLocked =>
      state == FighterState.hit ||
      state == FighterState.knockedDown ||
      state == FighterState.punching ||
      state == FighterState.kicking ||
      state == FighterState.special ||
      state == FighterState.launching ||
      state == FighterState.throwing ||
      state == FighterState.parrying ||
      state == FighterState.launched ||
      state == FighterState.recovering ||
      state == FighterState.jumping;

  void moveForward([double dt = 1 / 60]) {
    if (_isLocked || isBlocking) return;
    state = FighterState.walking;
    position.x = (position.x + (facingRight ? 1 : -1) * speed * dt)
        .clamp(-8.0, 8.0);
  }

  void moveBackward([double dt = 1 / 60]) {
    if (_isLocked || isBlocking) return;
    state = FighterState.walking;
    position.x = (position.x - (facingRight ? 1 : -1) * speed * dt)
        .clamp(-8.0, 8.0);
  }

  void stopMoving() {
    if (state == FighterState.walking) state = FighterState.idle;
  }

  void jump() {
    if (_isLocked || isBlocking) return;
    _stateElapsed = 0;
    _jumpElapsed = 0;
    state = FighterState.jumping;
  }

  void performPunch() => _startAttack(
        state: FighterState.punching,
        damage: punchDamage,
        startup: _punchStartup * punchStartupMultiplier,
        active: _punchActive,
        recovery: _punchRecovery,
        offset: Vector3(facingRight ? 1.05 : -1.05, 0.85, 0),
        size: Vector3(0.85, 0.5, 0.65),
      );

  void performKick() => _startAttack(
        state: FighterState.kicking,
        damage: kickDamage,
        startup: _kickStartup * kickStartupMultiplier,
        active: _kickActive,
        recovery: _kickRecovery,
        offset: Vector3(facingRight ? 1.25 : -1.25, 0.35, 0),
        size: Vector3(0.95, 0.65, 0.7),
      );

  /// Uses meter for a character-tuned special attack. Returns false when the
  /// fighter is locked, defeated, or does not have enough meter.
  bool performSpecial() {
    if ((_isLocked && !canCancelAttack) || isBlocking || health <= 0 ||
        !superMeter.spend(specialMeterCost)) {
      return false;
    }
    _startAttack(
      state: FighterState.special,
      damage: specialDamage,
      startup: specialStartupFrames / 60,
      active: specialActiveFrames / 60,
      recovery: specialRecoveryFrames / 60,
      offset: Vector3(facingRight ? specialRange * 0.58 : -specialRange * 0.58, specialVerticalOffset, 0),
      size: Vector3(specialRange, specialHitboxHeight, 0.9),
      launches: specialLaunches,
    );
    return true;
  }

  /// A slower, high-reaching strike that launches an opponent on hit.
  void performLauncher() => _startAttack(
        state: FighterState.launching,
        damage: kickDamage * 1.15,
        startup: _launcherStartup,
        active: _launcherActive,
        recovery: _launcherRecovery,
        offset: Vector3(facingRight ? 1.0 : -1.0, 0.75, 0),
        size: Vector3(1.0, 1.15, 0.75),
        launches: true,
      );

  /// Opens a short, character-tuned parry window.
  bool performParry() {
    if (_isLocked || isBlocking || health <= 0 || _parryCooldownRemaining > 0) {
      return false;
    }
    _pendingAttack = null;
    hitboxes.clear();
    _cancelWindowRemaining = 0;
    _parryRemaining = parryWindowDuration;
    _parryCooldownRemaining = 0.65;
    _stateElapsed = 0;
    state = FighterState.parrying;
    return true;
  }

  bool tryParry() {
    if (!canParry) return false;
    _parryRemaining = 0;
    state = FighterState.idle;
    _stateElapsed = 0;
    return true;
  }

  void applyCounterStun() {
    _pendingAttack = null;
    hitboxes.clear();
    _cancelWindowRemaining = 0;
    _parryRemaining = 0;
    state = FighterState.hit;
    _stateElapsed = 0;
  }

  /// A simultaneous close-range throw input breaks both attempts without damage.
  void performThrowTech() {
    _cancelWindowRemaining = 0;
    _pendingAttack = null;
    hitboxes.clear();
    isBlocking = false;
    state = FighterState.hit;
    _stateElapsed = 0;
  }

  /// Close-range throw. Throws bypass guard and cause knockdown recovery.
  bool performThrow(FighterComponent target) {
    if ((_isLocked && !canCancelAttack) || isBlocking || health <= 0 || target.health <= 0 ||
        (target.position.x - position.x).abs() > _throwRange ||
        target.state == FighterState.knockedDown ||
        target.state == FighterState.launched ||
        target.state == FighterState.recovering) {
      return false;
    }
    _cancelWindowRemaining = 0;
    state = FighterState.throwing;
    _stateElapsed = 0;
    target.takeDamage(kickDamage * 1.35, knockdown: true);
    target.position.x = (target.position.x + (facingRight ? 0.65 : -0.65))
        .clamp(-8.0, 8.0);
    return true;
  }

  void gainMeter(double amount) => superMeter.add(amount);

  /// Called by collision resolution only when an attack deals unblocked damage.
  void confirmAttackHit() {
    if (_pendingAttack != null && health > 0) {
      _cancelWindowRemaining = 0.28;
    }
  }

  void _startAttack({
    required FighterState state,
    required double damage,
    required double startup,
    required double active,
    required double recovery,
    required Vector3 offset,
    required Vector3 size,
    bool launches = false,
  }) {
    if ((_isLocked && !canCancelAttack) || isBlocking || health <= 0) return;
    _cancelWindowRemaining = 0;
    this.state = state;
    _stateElapsed = 0;
    _attackHitboxSpawned = false;
    _pendingAttack = _PendingAttack(
      damage: damage,
      startup: startup,
      active: active,
      recovery: recovery,
      offset: offset,
      size: size,
      launches: launches,
    );
  }

  _PendingAttack? _pendingAttack;

  void block() {
    if (_isLocked || health <= 0) return;
    isBlocking = true;
    state = FighterState.blocking;
  }

  void unblock() {
    isBlocking = false;
    if (state == FighterState.blocking) state = FighterState.idle;
  }

  void takeDamage(double damage, {bool launch = false, bool knockdown = false}) {
    lastDamageTaken = 0;
    if (health <= 0) return;
    _parryRemaining = 0;
    if (launch) {
      _airRecoveryUsed = false;
      isAirRecovering = false;
    }
    final scaledDamage = damage * incomingDamageMultiplier.clamp(0.0, 5.0).toDouble();
    final actualDamage = isBlocking && !knockdown ? scaledDamage * 0.2 : scaledDamage;
    lastDamageTaken = actualDamage;
    if (!infiniteHealth) {
      health = (health - actualDamage).clamp(0.0, maxHealth);
    }
    if (!isBlocking || knockdown) {
      state = health <= 0 ? FighterState.knockedDown : launch ? FighterState.launched : knockdown ? FighterState.knockedDown : FighterState.hit;
      _stateElapsed = 0;
      _airborneElapsed = 0;
      _recoveryElapsed = 0;
      _pendingAttack = null;
      _cancelWindowRemaining = 0;
      hitboxes.clear();
      position.x = (position.x + (facingRight ? -0.3 : 0.3))
          .clamp(-8.0, 8.0);
    }
  }

  void resetForRound({required double x}) {
    health = maxHealth;
    lastDamageTaken = 0;
    position = Vector3(x, 0, 0);
    state = FighterState.idle;
    isBlocking = false;
    _stateElapsed = 0;
    _jumpElapsed = 0;
    _airborneElapsed = 0;
    _recoveryElapsed = 0;
    superMeter.reset();
    _pendingAttack = null;
    _attackHitboxSpawned = false;
    _cancelWindowRemaining = 0;
    _parryRemaining = 0;
    _parryCooldownRemaining = 0;
    _airRecoveryUsed = false;
    isAirRecovering = false;
    hitboxes.clear();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (dt <= 0) return;
    _stateElapsed += dt;
    if (_parryCooldownRemaining > 0) {
      _parryCooldownRemaining = (_parryCooldownRemaining - dt).clamp(0.0, 0.65).toDouble();
    }
    if (state == FighterState.parrying) {
      _parryRemaining = (_parryRemaining - dt).clamp(0.0, parryWindowDuration).toDouble();
      if (_parryRemaining <= 0) {
        state = FighterState.idle;
        _stateElapsed = 0;
      }
    }
    if (_cancelWindowRemaining > 0) {
      _cancelWindowRemaining = (_cancelWindowRemaining - dt).clamp(0.0, 0.28).toDouble();
    }

    if (state == FighterState.jumping) {
      _jumpElapsed += dt;
      final progress = (_jumpElapsed / _jumpDuration).clamp(0.0, 1.0);
      position.y = 2.0 * 4 * progress * (1 - progress);
      if (_jumpElapsed >= _jumpDuration) {
        position.y = 0;
        state = FighterState.idle;
        _stateElapsed = 0;
      }
    } else if (state == FighterState.launched) {
      _airborneElapsed += dt;
      final progress = (_airborneElapsed / 0.62).clamp(0.0, 1.0);
      position.y = 1.8 * 4 * progress * (1 - progress);
      if (_airborneElapsed >= 0.62) {
        position.y = 0;
        state = FighterState.knockedDown;
        _recoveryElapsed = 0;
      }
    } else if (state == FighterState.knockedDown && health > 0) {
      _recoveryElapsed += dt;
      if (_recoveryElapsed >= 0.72) {
        state = FighterState.recovering;
        _recoveryElapsed = 0;
      }
    } else if (state == FighterState.recovering && health > 0) {
      _recoveryElapsed += dt;
      if (_recoveryElapsed >= 0.28) {
        isAirRecovering = false;
        state = FighterState.idle;
        _stateElapsed = 0;
      }
    } else if (state == FighterState.throwing && _stateElapsed >= 0.42) {
      state = FighterState.idle;
      _stateElapsed = 0;
    } else if (state == FighterState.hit && _stateElapsed >= 0.2) {
      state = FighterState.idle;
      _stateElapsed = 0;
    } else if (state == FighterState.launching ||
        state == FighterState.punching ||
        state == FighterState.kicking ||
        state == FighterState.special) {
      _updateAttack();
    }

    for (final hitbox in hitboxes) {
      hitbox.position = position + hitbox.localOffset;
      hitbox.update(dt);
    }
    hitboxes.removeWhere((hitbox) => !hitbox.isActive);
    if (bodyHitbox != null) bodyHitbox!.position = position;
  }

  void _updateAttack() {
    final attack = _pendingAttack;
    if (attack == null) return;
    if (!_attackHitboxSpawned && _stateElapsed >= attack.startup) {
      _attackHitboxSpawned = true;
      hitboxes.add(Hitbox(
        position: position + attack.offset,
        localOffset: attack.offset,
        size: attack.size,
        damage: attack.damage,
        activeDuration: attack.active,
        owner: this,
        launches: attack.launches,
      ));
    }
    if (_stateElapsed >= attack.startup + attack.active + attack.recovery) {
      _pendingAttack = null;
      _attackHitboxSpawned = false;
      state = FighterState.idle;
      _stateElapsed = 0;
    }
  }
}

class _PendingAttack {
  final double damage;
  final double startup;
  final double active;
  final double recovery;
  final Vector3 offset;
  final Vector3 size;
  final bool launches;
  const _PendingAttack({
    required this.damage,
    required this.startup,
    required this.active,
    required this.recovery,
    required this.offset,
    required this.size,
    this.launches = false,
  });
}
