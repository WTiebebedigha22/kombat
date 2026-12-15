import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import '../components/fighters/fighter_components.dart';
import '../components/fighters/fighter_state.dart';
import 'combat_rules.dart';

/// Keyboard adapter. Attacks are edge-triggered; block and movement are held.
class InputHandler {
  final FighterComponent player1;
  FighterComponent player2;
  final bool player2Human;
  final void Function()? onThrowLanded;
  final void Function(FighterSide side)? onAirRecovery;
  final void Function(FighterSide side)? onFinisher;

  static const p1Up = LogicalKeyboardKey.keyW;
  static const p1Down = LogicalKeyboardKey.keyS;
  static const p1Left = LogicalKeyboardKey.keyA;
  static const p1Right = LogicalKeyboardKey.keyD;
  static const p1Punch = LogicalKeyboardKey.keyJ;
  static const p1Kick = LogicalKeyboardKey.keyK;
  static const p1Block = LogicalKeyboardKey.keyL;
  static const p1Special = LogicalKeyboardKey.keyH;
  static const p1Launcher = LogicalKeyboardKey.keyY;
  static const p1Throw = LogicalKeyboardKey.keyU;
  static const p1Parry = LogicalKeyboardKey.keyI;
  static const p1Finisher = LogicalKeyboardKey.keyO;

  static const p2Up = LogicalKeyboardKey.arrowUp;
  static const p2Down = LogicalKeyboardKey.arrowDown;
  static const p2Left = LogicalKeyboardKey.arrowLeft;
  static const p2Right = LogicalKeyboardKey.arrowRight;
  static const p2Punch = LogicalKeyboardKey.numpad1;
  static const p2Kick = LogicalKeyboardKey.numpad2;
  static const p2Block = LogicalKeyboardKey.numpad3;
  static const p2Special = LogicalKeyboardKey.numpad4;
  static const p2Launcher = LogicalKeyboardKey.numpad6;
  static const p2Throw = LogicalKeyboardKey.numpad5;
  static const p2Parry = LogicalKeyboardKey.numpad7;
  static const p2Finisher = LogicalKeyboardKey.numpad8;

  final Set<LogicalKeyboardKey> pressedKeys = {};
  final Set<LogicalKeyboardKey> _virtualKeys = {};
  final Set<LogicalKeyboardKey> _previousKeys = {};
  bool _p1ThrowPending = false;
  bool _p2ThrowPending = false;
  double _p1ThrowAge = 0;
  double _p2ThrowAge = 0;
  Set<LogicalKeyboardKey> get _activeKeys => {...pressedKeys, ..._virtualKeys};

  InputHandler({
    required this.player1,
    required this.player2,
    this.player2Human = true,
    this.onThrowLanded,
    this.onAirRecovery,
    this.onFinisher,
  });

  void update(double dt) {
    if (_justPressed(p1Throw)) {
      _p1ThrowPending = true;
      _p1ThrowAge = 0;
    }
    if (_justPressed(p2Throw)) {
      _p2ThrowPending = true;
      _p2ThrowAge = 0;
    }
    if (_p1ThrowPending) _p1ThrowAge += dt;
    if (_p2ThrowPending) _p2ThrowAge += dt;

    final closeEnoughToTech =
        (player1.position.x - player2.position.x).abs() <= 1.45;
    if (_p1ThrowPending &&
        _p2ThrowPending &&
        CombatRules.isThrowTech(_p1ThrowAge, _p2ThrowAge) &&
        closeEnoughToTech) {
      player1.performThrowTech();
      player2.performThrowTech();
      _p1ThrowPending = false;
      _p2ThrowPending = false;
    } else {
      if (_p1ThrowPending && _p1ThrowAge > CombatRules.throwTechWindow) {
        if (player1.performThrow(player2)) onThrowLanded?.call();
        _p1ThrowPending = false;
      }
      if (_p2ThrowPending && _p2ThrowAge > CombatRules.throwTechWindow) {
        player2.performThrow(player1);
        _p2ThrowPending = false;
      }
    }
    _handlePlayer1(dt);
    if (player2Human) _handlePlayer2(dt);
    _previousKeys
      ..clear()
      ..addAll(_activeKeys);
  }

  void pressKey(LogicalKeyboardKey key) => _virtualKeys.add(key);
  void releaseKey(LogicalKeyboardKey key) => _virtualKeys.remove(key);

  bool _justPressed(LogicalKeyboardKey key) =>
      _activeKeys.contains(key) && !_previousKeys.contains(key);

  void _handlePlayer1(double dt) {
    if (_justPressed(p1Finisher)) onFinisher?.call(FighterSide.left);
    if (_justPressed(p1Down) && player1.performAirRecovery()) {
      onAirRecovery?.call(FighterSide.left);
    }
    if (_justPressed(p1Parry)) player1.performParry();
    if (_justPressed(p1Launcher)) {
      player1.performLauncher();
    } else if (_justPressed(p1Special)) {
      player1.performSpecial();
    } else if (_justPressed(p1Punch)) {
      player1.performPunch();
    } else if (_justPressed(p1Kick)) {
      player1.performKick();
    }
    if (_activeKeys.contains(p1Block)) {
      player1.block();
    } else {
      player1.unblock();
    }
    if (_activeKeys.contains(p1Up)) {
      if (!_previousKeys.contains(p1Up)) player1.jump();
    } else if (_activeKeys.contains(p1Right)) {
      player1.moveForward(dt);
    } else if (_activeKeys.contains(p1Left)) {
      player1.moveBackward(dt);
    } else {
      player1.stopMoving();
    }
  }

  void _handlePlayer2(double dt) {
    if (_justPressed(p2Finisher)) onFinisher?.call(FighterSide.right);
    if (_justPressed(p2Down) && player2.performAirRecovery()) {
      onAirRecovery?.call(FighterSide.right);
    }
    if (_justPressed(p2Parry)) player2.performParry();
    if (_justPressed(p2Launcher)) {
      player2.performLauncher();
    } else if (_justPressed(p2Special)) {
      player2.performSpecial();
    } else if (_justPressed(p2Punch)) {
      player2.performPunch();
    } else if (_justPressed(p2Kick)) {
      player2.performKick();
    }
    if (_activeKeys.contains(p2Block)) {
      player2.block();
    } else {
      player2.unblock();
    }
    if (_activeKeys.contains(p2Up)) {
      if (!_previousKeys.contains(p2Up)) player2.jump();
    } else if (_activeKeys.contains(p2Right)) {
      player2.moveBackward(dt);
    } else if (_activeKeys.contains(p2Left)) {
      player2.moveForward(dt);
    } else {
      player2.stopMoving();
    }
  }

  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    pressedKeys
      ..clear()
      ..addAll(keysPressed);
    return KeyEventResult.handled;
  }
}
