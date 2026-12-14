import 'dart:async';

import 'package:flutter/material.dart';
import '../game/kombat_game.dart';
import '../components/fighters/fighter_components.dart';
import '../components/fighters/fighter_state.dart';
import '../models/game_mode.dart';

/// Side-view schematic of live hurtboxes and active attack hitboxes.
class HitboxDebugOverlay extends StatefulWidget {
  final KombatGame game;

  const HitboxDebugOverlay({super.key, required this.game});

  @override
  State<HitboxDebugOverlay> createState() => _HitboxDebugOverlayState();
}

class _HitboxDebugOverlayState extends State<HitboxDebugOverlay> {
  Timer? _timer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    if (widget.game.rules.mode == GameMode.practice) {
      _timer = Timer.periodic(const Duration(milliseconds: 33), (_) {
        if (!mounted) return;
        final visible = widget.game.showHitboxes;
        if (visible || visible != _visible) {
          setState(() => _visible = visible);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    return IgnorePointer(
      child: CustomPaint(
        painter: _HitboxPainter(widget.game),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _HitboxPainter extends CustomPainter {
  final KombatGame game;

  _HitboxPainter(this.game);

  @override
  void paint(Canvas canvas, Size size) {
    const worldWidth = 16.0;
    final scale = size.height / 4.2;
    final floor = size.height * 0.84;

    double screenX(double x) => ((x + 8) / worldWidth) * size.width;
    Rect worldRect(Hitbox box) {
      final left = screenX(box.position.x);
      final top = floor - (box.position.y + box.size.y) * scale;
      return Rect.fromLTWH(
        left,
        top,
        box.size.x * scale,
        box.size.y * scale,
      );
    }

    final floorPaint = Paint()
      ..color = const Color(0x99FFFFFF)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, floor), Offset(size.width, floor), floorPaint);

    _drawFighter(canvas, game.player1, worldRect, const Color(0xFF42D6FF));
    _drawFighter(canvas, game.player2, worldRect, const Color(0xFFFF6B75));

    final label = TextPainter(
      text: const TextSpan(
        text: 'HITBOX DEBUG  •  SIDE VIEW',
        style: TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.4,
          shadows: [Shadow(color: Colors.black, blurRadius: 4)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, const Offset(12, 92));
  }

  void _drawFighter(
    Canvas canvas,
    FighterComponent fighter,
    Rect Function(Hitbox) worldRect,
    Color color,
  ) {
    final body = fighter.bodyHitbox;
    if (body != null) {
      final rect = worldRect(body);
      canvas.drawRect(rect, Paint()..color = color.withAlpha(34));
      canvas.drawRect(
        rect,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    for (final hitbox in fighter.hitboxes) {
      if (!hitbox.isActive) continue;
      final rect = worldRect(hitbox);
      canvas.drawRect(rect, Paint()..color = const Color(0x66FFCA66));
      canvas.drawRect(
        rect,
        Paint()
          ..color = const Color(0xFFFFCA66)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HitboxPainter oldDelegate) => true;
}
