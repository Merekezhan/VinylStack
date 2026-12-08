import 'package:flutter_test/flutter_test.dart';
import 'package:vinylstack/main.dart';
import 'package:vinylstack/features/auth/fake_auth_repository.dart';
import 'package:provider/provider.dart';
import 'package:vinylstack/features/auth/auth_notifier.dart';
import 'package:vinylstack/features/catalogue/discover_screen.dart';

void main() {
  testWidgets('expired session returns user to login', (tester) async {
    await tester.pumpWidget(
      VinylStackApp(authRepository: FakeAuthRepository(signedIn: true)),
    );

    await tester.pumpAndSettle();

    expect(find.byType(DiscoverScreen), findsOneWidget);

    final context = tester.element(find.byType(DiscoverScreen));

    final auth = context.read<AuthNotifier>();

    await auth.handleUnauthorized();

    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.byType(DiscoverScreen), findsNothing);
  });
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
