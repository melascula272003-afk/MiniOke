import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:minioke/main.dart';

void main() {
  testWidgets('MiniOke app loads without errors', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MiniOkeApp()));
    await tester.pumpAndSettle();

    // Verify the app renders
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('Home page shows tabs', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MiniOkeApp()));
    await tester.pumpAndSettle();

    // Check for the 4 main tabs
    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Rank'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
