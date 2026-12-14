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
  double speed = 2.5;
  bool isBlocking = false;
  bool facingRight = true;
  final SuperMeter superMeter = SuperMeter();
  final List<Hitbox> hitboxes = [];
  Hitbox? bodyHitbox;

  double _stateElapsed = 0;
  double _jumpElapsed = 0;
  bool _attackHitboxSpawned = false;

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
        startup: _punchStartup,
        active: _punchActive,
        recovery: _punchRecovery,
        offset: Vector3(facingRight ? 1.05 : -1.05, 0.85, 0),
        size: Vector3(0.85, 0.5, 0.65),
      );

  void performKick() => _startAttack(
        state: FighterState.kicking,
        damage: kickDamage,
        startup: _kickStartup,
        active: _kickActive,
        recovery: _kickRecovery,
        offset: Vector3(facingRight ? 1.25 : -1.25, 0.35, 0),
        size: Vector3(0.95, 0.65, 0.7),
      );

  /// Uses meter for a character-tuned special attack. Returns false when the
  /// fighter is locked, defeated, or does not have enough meter.
  bool performSpecial() {
    if (_isLocked || isBlocking || health <= 0 ||
        !superMeter.spend(specialMeterCost)) {
      return false;
    }
    _startAttack(
      state: FighterState.special,
      damage: specialDamage,
      startup: _specialStartup,
      active: _specialActive,
      recovery: _specialRecovery,
      offset: Vector3(facingRight ? specialRange * 0.58 : -specialRange * 0.58, 0.9, 0),
      size: Vector3(specialRange, 0.85, 0.9),
    );
    return true;
  }

  void gainMeter(double amount) => superMeter.add(amount);

  void _startAttack({
    required FighterState state,
    required double damage,
    required double startup,
    required double active,
    required double recovery,
    required Vector3 offset,
    required Vector3 size,
  }) {
    if (_isLocked || isBlocking || health <= 0) return;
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

  void takeDamage(double damage) {
    if (health <= 0) return;
    final actualDamage = isBlocking ? damage * 0.2 : damage;
    health = (health - actualDamage).clamp(0.0, maxHealth);
    if (!isBlocking) {
      state = health <= 0 ? FighterState.knockedDown : FighterState.hit;
      _stateElapsed = 0;
      _pendingAttack = null;
      hitboxes.clear();
      position.x = (position.x + (facingRight ? -0.3 : 0.3))
          .clamp(-8.0, 8.0);
    }
  }

  void resetForRound({required double x}) {
    health = maxHealth;
    position = Vector3(x, 0, 0);
    state = FighterState.idle;
    isBlocking = false;
    _stateElapsed = 0;
    _jumpElapsed = 0;
    _pendingAttack = null;
    _attackHitboxSpawned = false;
    hitboxes.clear();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (dt <= 0) return;
    _stateElapsed += dt;

    if (state == FighterState.jumping) {
      _jumpElapsed += dt;
      final progress = (_jumpElapsed / _jumpDuration).clamp(0.0, 1.0);
      position.y = 2.0 * 4 * progress * (1 - progress);
      if (_jumpElapsed >= _jumpDuration) {
        position.y = 0;
        state = FighterState.idle;
        _stateElapsed = 0;
      }
    } else if (state == FighterState.hit && _stateElapsed >= 0.2) {
      state = FighterState.idle;
      _stateElapsed = 0;
    } else if (state == FighterState.punching ||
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
  const _PendingAttack({
    required this.damage,
    required this.startup,
    required this.active,
    required this.recovery,
    required this.offset,
    required this.size,
  });
}
