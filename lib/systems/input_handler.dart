import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:gamepads/gamepads.dart';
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
  final void Function(String status)? onGamepadStatus;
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
  final Map<String, Set<LogicalKeyboardKey>> _gamepadKeys = {};
  final Map<String, String> _gamepadNames = {};
  final List<StreamSubscription<dynamic>> _gamepadSubscriptions = [];
  bool _p1ThrowPending = false;
  bool _p2ThrowPending = false;
  double _p1ThrowAge = 0;
  double _p2ThrowAge = 0;
  Set<LogicalKeyboardKey> get _activeKeys => {...pressedKeys, ..._virtualKeys, ..._gamepadKeys.values.expand((keys) => keys)};

  InputHandler({
    required this.player1,
    required this.player2,
    this.player2Human = true,
    this.onThrowLanded,
    this.onAirRecovery,
    this.onGamepadStatus,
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

  Future<void> initializeGamepads() async {
    try {
      final pads = await Gamepads.list();
      for (final pad in pads) {
        _registerGamepad(pad.id, pad.name);
      }
      _gamepadSubscriptions.add(Gamepads.onConnected.listen(
        (event) => _registerGamepad(event.gamepadId, event.name),
      ));
      _gamepadSubscriptions.add(Gamepads.onDisconnected.listen(
        (event) => _unregisterGamepad(event.gamepadId),
      ));
      _gamepadSubscriptions.add(Gamepads.normalizedEvents.listen(_handleGamepadEvent));
      _publishGamepadStatus();
    } catch (_) {
      onGamepadStatus?.call('GAMEPAD INPUT UNAVAILABLE');
    }
  }

  void _registerGamepad(String id, String name) {
    if (_gamepadNames.containsKey(id)) return;
    if (_gamepadNames.isNotEmpty && !player2Human) return;
    _gamepadNames[id] = name;
    _gamepadKeys[id] = <LogicalKeyboardKey>{};
    _publishGamepadStatus();
  }

  void _unregisterGamepad(String id) {
    _gamepadNames.remove(id);
    _gamepadKeys.remove(id);
    _publishGamepadStatus();
  }

  void _publishGamepadStatus() {
    onGamepadStatus?.call(_gamepadNames.isEmpty
        ? 'NO CONTROLLER CONNECTED'
        : _gamepadNames.values.join('  •  '));
  }

  void _setPadKey(String id, LogicalKeyboardKey key, bool pressed) {
    final keys = _gamepadKeys[id];
    if (keys == null) return;
    if (pressed) {
      keys.add(key);
    } else {
      keys.remove(key);
    }
  }

  void _handleGamepadEvent(NormalizedGamepadEvent event) {
    final id = event.gamepadId;
    if (!_gamepadKeys.containsKey(id)) return;
    final p1 = _gamepadNames.keys.first == id;
    if (event.button != null) {
      final bindings = p1
          ? <GamepadButton, LogicalKeyboardKey>{
              GamepadButton.a: p1Punch,
              GamepadButton.b: p1Kick,
              GamepadButton.x: p1Block,
              GamepadButton.y: p1Special,
              GamepadButton.leftBumper: p1Launcher,
              GamepadButton.rightBumper: p1Throw,
              GamepadButton.leftTrigger: p1Parry,
              GamepadButton.rightTrigger: p1Finisher,
              GamepadButton.dpadUp: p1Up,
              GamepadButton.dpadDown: p1Down,
              GamepadButton.dpadLeft: p1Left,
              GamepadButton.dpadRight: p1Right,
            }
          : <GamepadButton, LogicalKeyboardKey>{
              GamepadButton.a: p2Punch,
              GamepadButton.b: p2Kick,
              GamepadButton.x: p2Block,
              GamepadButton.y: p2Special,
              GamepadButton.leftBumper: p2Launcher,
              GamepadButton.rightBumper: p2Throw,
              GamepadButton.leftTrigger: p2Parry,
              GamepadButton.rightTrigger: p2Finisher,
              GamepadButton.dpadUp: p2Up,
              GamepadButton.dpadDown: p2Down,
              GamepadButton.dpadLeft: p2Left,
              GamepadButton.dpadRight: p2Right,
            };
      final mapped = bindings[event.button];
      if (mapped != null) _setPadKey(id, mapped, event.value >= 0.5);
    }
    if (event.axis == GamepadAxis.leftStickX) {
      _setPadKey(id, p1 ? p1Left : p2Left, event.value < -0.25);
      _setPadKey(id, p1 ? p1Right : p2Right, event.value > 0.25);
    } else if (event.axis == GamepadAxis.leftStickY) {
      _setPadKey(id, p1 ? p1Up : p2Up, event.value > 0.55);
      _setPadKey(id, p1 ? p1Down : p2Down, event.value < -0.55);
    }
  }

  Future<void> dispose() async {
    for (final subscription in _gamepadSubscriptions) {
      await subscription.cancel();
    }
    _gamepadSubscriptions.clear();
    _gamepadKeys.clear();
    _gamepadNames.clear();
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
