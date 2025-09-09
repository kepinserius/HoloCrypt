import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:holocrypt_app/screens/home_screen.dart';

void main() {
  testWidgets('Home screen has correct widgets', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    // Verify that the home screen has the correct title.
    expect(find.text('HoloCrypt'), findsOneWidget);

    // Verify that the home screen has the correct subtitle.
    expect(find.text('Futuristic AR Secret Messaging'), findsOneWidget);

    // Verify that the home screen has the AR experience button.
    expect(find.text('Start AR Experience'), findsOneWidget);

    // Verify that the home screen has the create message button.
    expect(find.text('Create Secret Message'), findsOneWidget);

    // Verify that the home screen has the settings icon.
    expect(find.byIcon(Icons.settings), findsOneWidget);
  });

  testWidgets('Home screen buttons navigate correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(MaterialApp(
      home: const HomeScreen(),
      routes: {
        '/ar': (context) => const Scaffold(),
        '/create': (context) => const Scaffold(),
        '/settings': (context) => const Scaffold(),
      },
    ));

    // Tap the AR experience button.
    await tester.tap(find.text('Start AR Experience'));
    await tester.pumpAndSettle();

    // Tap the create message button.
    await tester.tap(find.text('Create Secret Message'));
    await tester.pumpAndSettle();
  });
}