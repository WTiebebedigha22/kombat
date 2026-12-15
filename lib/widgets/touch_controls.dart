import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../game/kombat_game.dart';

/// On-screen Player 1 controls for phones and tablets.
class TouchControls extends StatefulWidget {
  final KombatGame game;
  const TouchControls({super.key, required this.game});

  @override
  State<TouchControls> createState() => _TouchControlsState();
}

class _TouchControlsState extends State<TouchControls> {
  Timer? _timer;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 150), (_) {
      if (!mounted) return;
      try {
        final ready = widget.game.player1.health >= 0 &&
            widget.game.inputHandler.pressedKeys.isEmpty;
        if (ready != _ready) setState(() => _ready = ready);
      } catch (_) {
        // Do not expose controls until the fighters and input handler exist.
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _held(String label, LogicalKeyboardKey key, {double size = 48}) {
    return Listener(
      onPointerDown: (_) => widget.game.inputHandler.pressKey(key),
      onPointerUp: (_) => widget.game.inputHandler.releaseKey(key),
      onPointerCancel: (_) => widget.game.inputHandler.releaseKey(key),
      child: _surface(label, size),
    );
  }

  Widget _tap(String label, VoidCallback action, {double size = 48}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: action,
      child: _surface(label, size),
    );
  }

  Widget _surface(String label, double size) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xD91B1820),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE7B15B), width: 1.2),
          boxShadow: const [
            BoxShadow(color: Color(0x55000000), blurRadius: 8, offset: Offset(0, 3)),
          ],
        ),
        child: Text(label, style: const TextStyle(
          color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
        )),
      );

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const SizedBox.shrink();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Column(mainAxisSize: MainAxisSize.min, children: [
              _held('JUMP', LogicalKeyboardKey.keyW, size: 44),
              const SizedBox(height: 5),
              Row(mainAxisSize: MainAxisSize.min, children: [
                _held('BACK', LogicalKeyboardKey.keyA, size: 50),
                const SizedBox(width: 5),
                _held('FWD', LogicalKeyboardKey.keyD, size: 50),
              ]),
            ]),
            Column(mainAxisSize: MainAxisSize.min, children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                _tap('PUNCH', () => widget.game.player1.performPunch()),
                const SizedBox(width: 6),
                _tap('KICK', () => widget.game.player1.performKick()),
              ]),
              const SizedBox(height: 6),
              Row(mainAxisSize: MainAxisSize.min, children: [
                _held('BLOCK', LogicalKeyboardKey.keyL),
                const SizedBox(width: 6),
                _tap('SPECIAL', () => widget.game.player1.performSpecial()),
              ]),
              const SizedBox(height: 6),
              Row(mainAxisSize: MainAxisSize.min, children: [
                _tap('FINISH', () => widget.game.tryPlayer1Finisher()),
                const SizedBox(width: 6),
                _tap('AIR TECH', () => widget.game.performPlayer1AirRecovery()),
                const SizedBox(width: 6),
                _tap('PARRY', () => widget.game.player1.performParry()),
                const SizedBox(width: 6),
                _tap('LAUNCH', () => widget.game.player1.performLauncher()),
                const SizedBox(width: 6),
                _tap('THROW', () {
                  if (widget.game.player1.performThrow(widget.game.player2)) {
                    widget.game.recordPracticeThrow();
                  }
                }),
              ]),
            ]),
          ],
        ),
      ),
    );
  }
}
