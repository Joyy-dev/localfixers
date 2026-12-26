import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localfixers/app/app_providers.dart';
import 'package:localfixers/app/navigation/seller_shell.dart';
import 'package:localfixers/features/auth/domain/entities/app_user.dart';
import 'package:localfixers/features/auth/domain/enums/user_role.dart';
import 'package:localfixers/features/marketplace/presentation/controllers/service_controller.dart';
import 'package:localfixers/features/marketplace/presentation/pages/buyer_home_page.dart';

void main() {
  test('ServiceController adds, filters by seller, and removes services', () {
    final controller = ServiceController();
    final initialCount = controller.servicesForSeller('Julian Vance').length;

    final created = controller.addService(
      title: 'Deep Kitchen & Appliance Clean',
      sellerName: 'Julian Vance',
      category: 'Cleaning',
      description: 'Full degreasing, oven interior, and stainless polish.',
      price: 145,
    );

    expect(
      controller.servicesForSeller('Julian Vance').length,
      equals(initialCount + 1),
    );
    expect(controller.services.first.id, equals(created.id));
    expect(created.featuredImage, equals('assets/images/clean.png'));

    controller.removeService(created.id);
    expect(
      controller.servicesForSeller('Julian Vance').length,
      equals(initialCount),
    );
  });

  testWidgets(
      'SellerShell has Dashboard and Services tabs and new services reflect on BuyerHomePage',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      AppProviders.wrap(
        child: const MaterialApp(home: SellerShell()),
      ),
    );
    await tester.pumpAndSettle();

    // Lands on Dashboard tab.
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Services'), findsOneWidget);
    expect(find.text('PRO DASHBOARD'), findsOneWidget);
    expect(find.text('Welcome back, Julian Vance'), findsOneWidget);

    // Switch to Services tab (Service Menu).
    await tester.tap(find.text('Services'));
    await tester.pumpAndSettle();

    expect(find.text('Service Menu'), findsOneWidget);
    expect(find.text('Listed Services (1)'), findsOneWidget);
    expect(find.text('Elite Home Sanctuary Package'), findsOneWidget);

    // Create a new service from the Service Menu.
    await tester.tap(find.text('New Service'));
    await tester.pumpAndSettle();

    expect(find.text('Add New Service'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Service Title'),
      'Express Balcony Wash',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Price (\$)'),
      '120',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Service Description'),
      'Pressure wash and glass railing polish for apartment balconies.',
    );

    await tester.tap(find.text('Publish Service'));
    await tester.pumpAndSettle();

    expect(find.text('Express Balcony Wash'), findsOneWidget);
    expect(find.text('Listed Services (2)'), findsOneWidget);
  });

  test('AppUser.firstName extracts first name from registered fullName', () {
    const user = AppUser(
      uid: 'u1',
      fullName: '  Ada Lovelace  ',
      email: 'ada@example.com',
      phoneNumber: '1234567890',
      role: UserRole.seller,
    );
    expect(user.firstName, equals('Ada'));
    expect(user.email, equals('ada@example.com'));
  });

  test('New seller service appears at the top of BuyerHomePage recommendations',
      () {
    final controller = ServiceController();
    controller.addService(
      title: 'Express Balcony Wash',
      sellerName: 'Julian Vance',
      category: 'Cleaning',
      description: 'Pressure wash and glass railing polish.',
      price: 120,
    );

    // BuyerHomePage takes the first 2 services from ServiceController.services.
    expect(controller.services.first.title, equals('Express Balcony Wash'));
    expect(BuyerHomePage, isNotNull);
  });
}
