import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vinylstack/main.dart';

void main() {
  testWidgets('VinylStack opens Discover screen', (tester) async {
    await tester.pumpWidget(const VinylStackApp());
    await tester.pumpAndSettle();

    expect(find.text('Find your next favorite record.'), findsOneWidget);

    expect(find.byType(BottomNavigationBar), findsOneWidget);
  });

  testWidgets('Navigation opens collection screen', (tester) async {
    await tester.pumpWidget(const VinylStackApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Collection'));
    await tester.pumpAndSettle();

    expect(find.text('My Collection'), findsOneWidget);
  });

  testWidgets('Navigation opens roulette screen', (tester) async {
    await tester.pumpWidget(const VinylStackApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Roulette'));
    await tester.pumpAndSettle();

    expect(find.text('Vinyl Roulette'), findsOneWidget);
  });

  testWidgets('Navigation opens diary screen', (tester) async {
    await tester.pumpWidget(const VinylStackApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Diary'));
    await tester.pumpAndSettle();

    expect(find.text('Listening Diary'), findsOneWidget);
  });

  testWidgets('Navigation opens profile screen', (tester) async {
    await tester.pumpWidget(const VinylStackApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();

    expect(find.text('Your personal music journey.'), findsOneWidget);
  });
}
