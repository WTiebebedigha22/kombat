import 'dart:async';

import 'package:flutter/material.dart';
import '../game/kombat_game.dart';
import '../systems/combat_rules.dart';

/// Lightweight overlay HUD refreshed at 10 Hz instead of every render frame.
class CombatHud extends StatefulWidget {
  final KombatGame game;
  const CombatHud({super.key, required this.game});

  @override
  State<CombatHud> createState() => _CombatHudState();
}

class _CombatHudState extends State<CombatHud> {
  Timer? _timer;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted) return;
      try {
        final ready = widget.game.player1.health >= 0 &&
            widget.game.player2.health >= 0;
        setState(() => _ready = ready);
      } catch (_) {
        // Wait until the Flame world has loaded both fighters.
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _healthBar(String name, double health, double maxHealth,
      double meter, {bool reverse = false}) {
    final fraction = maxHealth <= 0 ? 0.0 : (health / maxHealth).clamp(0.0, 1.0);
    return Expanded(
      child: Column(
        crossAxisAlignment: reverse ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text('$name  ${health.ceil()}/${maxHealth.ceil()}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900,
                  fontSize: 12, letterSpacing: 1)),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: fraction, minHeight: 12,
              backgroundColor: const Color(0xFF392C2B),
              color: fraction < 0.25 ? const Color(0xFFE04F43) : const Color(0xFFE7B15B),
            ),
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: meter.clamp(0.0, 100.0) / 100, minHeight: 5,
              backgroundColor: const Color(0xFF292536),
              color: const Color(0xFF9D7BFF),
            ),
          ),
          const SizedBox(height: 2),
          const Text('SUPER', style: TextStyle(color: Color(0xFFBCA8FF),
              fontSize: 8, letterSpacing: 2)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const SizedBox.shrink();
    final p1 = widget.game.player1;
    final p2 = widget.game.player2;
    final practice = widget.game.rules.mode.name == 'practice';
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.game.arenaHazardStatus != 'NO STAGE HAZARD')
              Container(
                margin: const EdgeInsets.only(top: 7),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: widget.game.arenaHazardStatus == 'STAGE HAZARD ACTIVE'
                      ? const Color(0xCC8D2E27)
                      : const Color(0xCC25202E),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: widget.game.arenaHazardStatus == 'STAGE HAZARD ACTIVE'
                        ? const Color(0xFFE46B54)
                        : const Color(0xFF9D7BFF),
                  ),
                ),
                child: Text(
                  widget.game.arenaHazardStatus,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            if (widget.game.finisherStatus.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 8, bottom: 5),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                decoration: BoxDecoration(
                  color: const Color(0xEE21172E),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE7B15B), width: 1.4),
                ),
                child: Text(
                  widget.game.finisherStatus,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFFFD78A),
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
              ),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _healthBar(p1.character.name, p1.health, p1.maxHealth, p1.superMeter.value),
              const SizedBox(width: 18),
              _healthBar(p2.character.name, p2.health, p2.maxHealth, p2.superMeter.value, reverse: true),
            ]),
            if (widget.game.player1Combo.isActive && widget.game.player1Combo.hits >= 2)
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xE51A1422),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF9D7BFF)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${widget.game.player1Combo.hits} HIT COMBO',
                      style: const TextStyle(
                        color: Color(0xFFE7B15B),
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                    Text(
                      '${widget.game.player1Combo.damage.toStringAsFixed(0)} DAMAGE  •  BEST ${widget.game.player1Combo.bestCombo}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 9,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: 120,
                      child: LinearProgressIndicator(
                        value: widget.game.player1Combo.progress,
                        minHeight: 3,
                        backgroundColor: const Color(0xFF393044),
                        color: const Color(0xFF9D7BFF),
                      ),
                    ),
                  ],
                ),
              ),
            if (practice)
              Align(
                alignment: Alignment.center,
                child: Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xDD111018),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF76502E)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'TRAINING  •  DAMAGE ${widget.game.practiceDamageDealt.toStringAsFixed(0)}'
                        '  •  HITS ${widget.game.practiceHitsLanded}'
                        '  •  THROWS ${widget.game.practiceThrowsLanded}',
                        style: const TextStyle(color: Color(0xFFE7B15B),
                            fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
                      ),
                      if ((characterComboRoutes[p1.character.id] ?? []).isNotEmpty)
                        Text(
                          'ROUTE: ${characterComboRoutes[p1.character.id]!.first.name}  •  '
                          '${characterComboRoutes[p1.character.id]!.first.inputs.join(' → ')}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xFFBCA8FF),
                              fontSize: 9, fontWeight: FontWeight.w700),
                        ),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        runSpacing: 2,
                        children: [
                          DropdownButton<PracticeDummyGuardMode>(
                            value: widget.game.dummyGuardMode,
                            dropdownColor: const Color(0xFF1A1920),
                            style: const TextStyle(color: Colors.white, fontSize: 10),
                            underline: const SizedBox.shrink(),
                            items: const [
                              DropdownMenuItem(value: PracticeDummyGuardMode.passive, child: Text('DUMMY: PASSIVE')),
                              DropdownMenuItem(value: PracticeDummyGuardMode.alwaysGuard, child: Text('DUMMY: GUARD')),
                              DropdownMenuItem(value: PracticeDummyGuardMode.timedGuard, child: Text('DUMMY: TIMED')),
                            ],
                            onChanged: (value) {
                              if (value != null) setState(() => widget.game.dummyGuardMode = value);
                            },
                          ),
                          Row(mainAxisSize: MainAxisSize.min, children: [
                            const Text('INFINITE HP', style: TextStyle(color: Colors.white70, fontSize: 9)),
                            Switch.adaptive(
                              value: widget.game.dummyInfiniteHealth,
                              activeColor: const Color(0xFFE7B15B),
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              onChanged: (value) => setState(() => widget.game.dummyInfiniteHealth = value),
                            ),
                          ]),
                          SizedBox(
                            width: 150,
                            child: Row(children: [
                              Text('${(widget.game.practiceDamageScale * 100).round()}% DMG',
                                style: const TextStyle(color: Colors.white70, fontSize: 9)),
                              Expanded(
                                child: Slider(
                                  value: widget.game.practiceDamageScale,
                                  min: 0.25, max: 2.0, divisions: 7,
                                  activeColor: const Color(0xFF9D7BFF),
                                  onChanged: (value) => setState(() => widget.game.practiceDamageScale = value),
                                ),
                              ),
                            ]),
                          ),
                          TextButton(
                            onPressed: () => setState(widget.game.resetPracticeDummy),
                            child: const Text('RESET DUMMY', style: TextStyle(fontSize: 9, color: Color(0xFFE7B15B))),
                          ),
                          TextButton(
                            onPressed: () => setState(widget.game.clearPracticeStats),
                            child: const Text('CLEAR STATS', style: TextStyle(fontSize: 9, color: Colors.white70)),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton.icon(
                            onPressed: () => setState(() {
                              widget.game.showHitboxes = !widget.game.showHitboxes;
                            }),
                            icon: Icon(
                              Icons.grid_on,
                              size: 14,
                              color: widget.game.showHitboxes
                                  ? const Color(0xFF42D6FF)
                                  : Colors.white70,
                            ),
                            label: Text(
                              widget.game.showHitboxes ? 'HITBOXES ON' : 'HITBOXES OFF',
                              style: const TextStyle(fontSize: 9, letterSpacing: 0.8),
                            ),
                            style: TextButton.styleFrom(foregroundColor: Colors.white),
                          ),
                          TextButton.icon(
                            onPressed: () => setState(() {
                              widget.game.showFrameData = !widget.game.showFrameData;
                            }),
                            icon: const Icon(Icons.speed, size: 14),
                            label: Text(
                              widget.game.showFrameData ? 'FRAME DATA ON' : 'FRAME DATA OFF',
                              style: const TextStyle(fontSize: 9, letterSpacing: 0.8),
                            ),
                            style: TextButton.styleFrom(foregroundColor: Colors.white),
                          ),
                        ],
                      ),
                      if (widget.game.showFrameData)
                        Text(
                          'P1  ${p1.debugFrameData}\nP2  ${p2.debugFrameData}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFBCA8FF),
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
