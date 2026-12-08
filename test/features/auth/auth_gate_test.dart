import 'package:flutter_test/flutter_test.dart';
import 'package:vinylstack/main.dart';
import 'package:vinylstack/features/auth/fake_auth_repository.dart';

void main() {
  testWidgets('shows login when no session exists', (tester) async {
    await tester.pumpWidget(
      VinylStackApp(authRepository: FakeAuthRepository()),
    );

    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('opens app after demo login', (tester) async {
    await tester.pumpWidget(
      VinylStackApp(authRepository: FakeAuthRepository()),
    );

    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Use Demo Account'));

    await tester.tap(find.text('Use Demo Account'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));

    await tester.pumpAndSettle();

    expect(find.text('Find your next favorite record.'), findsOneWidget);
  });
}
