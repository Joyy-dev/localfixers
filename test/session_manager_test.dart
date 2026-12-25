import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localfixers/app/app_providers.dart';
import 'package:localfixers/features/auth/data/datasources/session_local_datasource.dart';
import 'package:localfixers/features/auth/domain/enums/user_role.dart';
import 'package:localfixers/features/auth/presentation/pages/auth_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Session is invalid when Keep me signed in is unchecked', () async {
    final now = DateTime(2026, 12, 25, 9, 0);
    final manager = SessionLocalDatasource(now: () => now);

    await manager.saveSession(
      keepSignedIn: false,
      role: UserRole.buyer.value,
    );

    expect(await manager.isKeepSignedInEnabled(), isFalse);
    expect(await manager.isSessionValid(), isFalse);
    expect(await manager.didExpireDueToInactivity(), isFalse);
  });

  test('Session stays valid while active within 7 days and extends on activity',
      () async {
    var currentTime = DateTime(2026, 12, 1, 9, 0);
    final manager = SessionLocalDatasource(now: () => currentTime);

    await manager.saveSession(
      keepSignedIn: true,
      role: UserRole.buyer.value,
    );
    expect(await manager.isSessionValid(), isTrue);

    // Active again on day 5 -> refreshes 7-day window.
    currentTime = DateTime(2026, 12, 6, 9, 0);
    expect(await manager.isSessionValid(), isTrue);
    await manager.recordActivity();

    // Day 10 (5 days after last activity, 10 days after initial login) -> still valid.
    currentTime = DateTime(2026, 12, 11, 9, 0);
    expect(await manager.isSessionValid(), isTrue);
    expect(await manager.getCachedRole(), equals(UserRole.buyer.value));
  });

  test('Session expires after 7 days of inactivity', () async {
    var currentTime = DateTime(2026, 12, 1, 9, 0);
    final manager = SessionLocalDatasource(now: () => currentTime);

    await manager.saveSession(
      keepSignedIn: true,
      role: UserRole.seller.value,
    );
    expect(await manager.isSessionValid(), isTrue);

    // Exactly 7 days later with no activity -> expired.
    currentTime = DateTime(2026, 12, 8, 9, 0);
    expect(await manager.isSessionValid(), isFalse);
    expect(await manager.didExpireDueToInactivity(), isTrue);

    await manager.clearSession();
    expect(await manager.isKeepSignedInEnabled(), isFalse);
    expect(await manager.didExpireDueToInactivity(), isFalse);
  });

  testWidgets('AuthPage displays Keep me signed in checkbox and expiry notice',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      AppProviders.wrap(
        child: const MaterialApp(
          home: AuthPage(sessionExpired: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Keep me signed in'), findsOneWidget);
    expect(
      find.text(
        'You were signed out after 7 days of inactivity. Please sign in again.',
      ),
      findsOneWidget,
    );

    final checkbox = tester.widget<CheckboxListTile>(
      find.byType(CheckboxListTile),
    );
    expect(checkbox.value, isFalse);

    await tester.tap(find.text('Keep me signed in'));
    await tester.pump();

    final updatedCheckbox = tester.widget<CheckboxListTile>(
      find.byType(CheckboxListTile),
    );
    expect(updatedCheckbox.value, isTrue);
  });
}
