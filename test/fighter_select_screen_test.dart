import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kombat/screens/fighter_select_screen.dart';

void main() {
  testWidgets('assigns a roster fighter to P1 then P2', (tester) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 2;
    await tester.pumpWidget(const MaterialApp(home: FighterSelectScreen(player1Id: 'horus', player2Id: 'anubis')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('fighter-zulu-warrior')));
    await tester.pumpAndSettle();
    expect(find.text('ZULU WARRIOR'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('fighter-sango')));
    await tester.pumpAndSettle();
    expect(find.text('SANGO'), findsWidgets);
    expect(find.text('SELECTING P1'), findsOneWidget);
  });

  testWidgets('random tile selects a roster fighter without overflow', (tester) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 2;
    await tester.pumpWidget(const MaterialApp(home: FighterSelectScreen(player1Id: 'horus', player2Id: 'anubis')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('RANDOM'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('SELECTING P2'), findsOneWidget);
  });

  testWidgets('fits a compact landscape viewport', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 2;
    await tester.pumpWidget(const MaterialApp(home: FighterSelectScreen(player1Id: 'horus', player2Id: 'anubis')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
