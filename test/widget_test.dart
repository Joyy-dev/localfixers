import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localfixers/app/app_providers.dart';
import 'package:localfixers/app/navigation/buyer_shell.dart';

void main() {
  testWidgets('BuyerShell renders Explore tab smoke test',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      AppProviders.wrap(
        child: const MaterialApp(home: BuyerShell()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Local Fixers'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
  });
}
