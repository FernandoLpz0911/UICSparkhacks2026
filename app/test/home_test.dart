import 'package:app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  testWidgets('How to play opens the tutorial', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    tester.takeException();
    await tester.tap(find.text('How to play'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.textContaining('One player is the Impostor'), findsOneWidget);
  });
}
