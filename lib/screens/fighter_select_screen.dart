import 'package:flutter/material.dart';
import '../models/character_data.dart';

typedef FighterSelection = ({String player1Id, String player2Id});

class FighterSelectScreen extends StatefulWidget {
  const FighterSelectScreen({super.key, required this.player1Id, required this.player2Id});
  final String player1Id;
  final String player2Id;
  @override
  State<FighterSelectScreen> createState() => _FighterSelectScreenState();
}

class _FighterSelectScreenState extends State<FighterSelectScreen> {
  static const blue = Color(0xFF39A9FF), red = Color(0xFFE34C55), gold = Color(0xFFE7B15B);
  late String p1, p2;
  int activePlayer = 1;
  @override
  void initState() { super.initState(); p1 = widget.player1Id; p2 = widget.player2Id; }
  CharacterData get one => characterRoster.firstWhere((f) => f.id == p1, orElse: () => characterRoster.first);
  CharacterData get two => characterRoster.firstWhere((f) => f.id == p2, orElse: () => characterRoster[1]);
  void random() { final pool = characterRoster.where((f) => f.id != (activePlayer == 1 ? p2 : p1)).toList()..shuffle(); if (pool.isNotEmpty) setState(() { if (activePlayer == 1) { p1 = pool.first.id; } else { p2 = pool.first.id; } activePlayer = activePlayer == 1 ? 2 : 1; }); }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF08070B),
    body: DecoratedBox(
      decoration: const BoxDecoration(gradient: RadialGradient(colors: [Color(0xFF38202A), Color(0xFF160F16), Color(0xFF07070A)], radius: 1.2)),
      child: SafeArea(child: LayoutBuilder(builder: (context, c) {
        final compact = c.maxHeight < 520;
        final rosterHeight = (c.maxHeight * (compact ? .16 : .30)).clamp(compact ? 52.0 : 96.0, 240.0).toDouble();
        final rosterTileWidth = (c.maxWidth - 64) / 9;
        // Leave a small vertical safety margin for fractional-pixel rounding in
        // compact landscape layouts (especially the selected-player labels).
        final rosterAspectRatio = (rosterTileWidth / ((rosterHeight - 5) / 2)) * 1.04;
        return Padding(padding: EdgeInsets.symmetric(horizontal: 12, vertical: compact ? 3 : 8), child: Column(children: [
          Row(children: [
            IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back, color: Colors.white70)),
            const Spacer(), const Text('CHOOSE YOUR CHAMPION', style: TextStyle(color: gold, fontWeight: FontWeight.w900, letterSpacing: 2)), const Spacer(),
            TextButton(onPressed: () => Navigator.pop(context, (player1Id: p1, player2Id: p2)), child: const Text('CONFIRM ›', style: TextStyle(color: gold))),
          ]),
          Expanded(child: Row(children: [
            Expanded(child: _preview(one, 'P1', blue, compact)),
            const SizedBox(width: 12),
            Expanded(child: _preview(two, 'P2', red, compact)),
          ])),
          if (compact)
            Text('SELECTING P${activePlayer}', style: const TextStyle(color: Colors.white38, fontSize: 8, letterSpacing: 1.5, height: 1))
          else
            Row(children: [
              Text(one.name.toUpperCase(), style: const TextStyle(color: blue, fontWeight: FontWeight.w900)),
              const Spacer(), Text('SELECTING P${activePlayer}', style: TextStyle(color: Colors.white38, fontSize: 9, letterSpacing: 2)),
              const Spacer(), Text(two.name.toUpperCase(), style: const TextStyle(color: red, fontWeight: FontWeight.w900)),
            ]),
          SizedBox(height: compact ? 2 : 7),
          SizedBox(height: rosterHeight, child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(), itemCount: characterRoster.length + 1,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 9, crossAxisSpacing: 5, mainAxisSpacing: 5, childAspectRatio: rosterAspectRatio),
            itemBuilder: (context, i) => i == 13 ? _randomTile(compact: compact) : _tile(characterRoster[i > 13 ? i - 1 : i], compact: compact),
          )),
        ]));
      })),
    ),
  );
  Widget _preview(CharacterData f, String tag, Color accent, bool compact) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 240),
    child: Column(key: ValueKey(f.id), mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(width: compact ? 36 : 160, height: compact ? 36 : 160, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: accent, width: 2), boxShadow: [BoxShadow(color: accent.withValues(alpha: .3), blurRadius: 25)]), child: ClipOval(child: _portrait(f))),
      SizedBox(height: compact ? 1 : 4), Text(tag, style: TextStyle(color: accent, fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: compact ? 9 : 14, height: 1)),
      Text(f.name.toUpperCase(), style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: compact ? 10 : 18, height: compact ? 1 : null), textAlign: TextAlign.center),
      if (!compact) Text(f.culture.toUpperCase(), style: const TextStyle(color: Colors.white54, fontSize: 9), textAlign: TextAlign.center),
      if (!compact) Text(f.specialMoveName.toUpperCase(), style: const TextStyle(color: gold, fontSize: 9), textAlign: TextAlign.center),
    ]),
  );
  Widget _portrait(CharacterData f) => f.portraitPath.isEmpty
    ? Center(child: Text(f.name.characters.first.toUpperCase(), style: const TextStyle(color: gold, fontSize: 42, fontWeight: FontWeight.w900)))
    : Image.asset(f.portraitPath, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Center(child: Text(f.name.characters.first.toUpperCase(), style: const TextStyle(color: gold, fontSize: 42))));
  Widget _tile(CharacterData f, {bool compact = false}) {
    final a = f.id == p1, b = f.id == p2, dual = a && b;
    final color = dual ? gold : a ? blue : b ? red : Colors.white24;
    return InkWell(key: ValueKey('fighter-${f.id}'), onTap: () => setState(() { if (activePlayer == 1) { p1 = f.id; } else { p2 = f.id; } activePlayer = activePlayer == 1 ? 2 : 1; }),
      child: AnimatedContainer(duration: const Duration(milliseconds: 150), padding: EdgeInsets.zero,
        decoration: BoxDecoration(color: const Color(0xFF17131A), border: Border.all(color: color, width: a || b ? 2 : 1)),
        child: compact
          ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(f.name.characters.first.toUpperCase(), style: const TextStyle(color: gold, fontSize: 9, height: 1, fontWeight: FontWeight.w900)),
              Text(f.name.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 5, height: 1)),
              if (a || b) Text(dual ? 'P1/P2' : a ? 'P1' : 'P2', style: TextStyle(color: color, fontSize: 5, height: 1, fontWeight: FontWeight.w900)),
            ])
          : Column(children: [
              Expanded(child: ClipRect(child: FittedBox(fit: BoxFit.scaleDown, child: SizedBox(width: 56, height: 56, child: _portrait(f))))),
              Text(f.name.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 5)),
              if (a || b) Text(dual ? 'P1/P2' : a ? 'P1' : 'P2', style: TextStyle(color: color, fontSize: 5, height: 1, fontWeight: FontWeight.w900)),
            ]),
      ),
    );
  }
  Widget _randomTile({bool compact = false}) => InkWell(onTap: random, child: Container(decoration: BoxDecoration(color: const Color(0xFF21171A), border: Border.all(color: gold)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text('?', style: TextStyle(color: gold, fontSize: compact ? 10 : 28, height: 1, fontWeight: FontWeight.w900)), Text('RANDOM', style: TextStyle(color: Colors.white70, fontSize: compact ? 5 : 7, height: 1))])));
}
