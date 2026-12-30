import 'package:app/screens/tie_break.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> openTieBreak(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Text('Vote')));
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<String?>(
            builder: (_) => const TieBreakGame(tiedPlayers: ['Ana', 'Ben']),
          ),
        );
    await tester.pumpAndSettle();
  }

  testWidgets('going back does not end the tie-break', (tester) async {
    await openTieBreak(tester);
    expect(find.byType(BackButton), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(TieBreakGame), findsOneWidget);
  });

  testWidgets('names the player who tapped too early', (tester) async {
    await openTieBreak(tester);
    await tester.tap(find.text('Ready'));
    await tester.pump();
    await tester.tap(find.text('Wait for green...'));
    await tester.pump();

    expect(find.text('Ana tapped too early.'), findsOneWidget);
    expect(find.text('Ben'), findsOneWidget);

    await tester.tap(find.text('Ready'));
    await tester.pump();
    await tester.tap(find.text('Wait for green...'));
    await tester.pump();

    expect(find.text('Ben tapped too early.'), findsOneWidget);
    expect(find.text('Still a tie.'), findsOneWidget);
  });
}
