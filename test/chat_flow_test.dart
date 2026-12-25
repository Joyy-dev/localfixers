import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localfixers/models/chat_models.dart';
import 'package:localfixers/provider/chat_provider.dart';
import 'package:localfixers/provider/local_services.dart';
import 'package:localfixers/screens/service_listing_detail_screen.dart';
import 'package:localfixers/screens/widget/buyer_bottom_bar.dart';
import 'package:localfixers/screens/widget/seller_bottom_bar.dart';
import 'package:provider/provider.dart';

Widget _wrapWithProviders(Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => LocalServices()),
      ChangeNotifierProvider(create: (_) => ChatProvider()),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  testWidgets('Buyer can open Chat tab and start a conversation with a seller',
      (WidgetTester tester) async {
    await tester.pumpWidget(_wrapWithProviders(const BuyerBottomBar()));
    await tester.pumpAndSettle();

    // Tap the Chat tab in BuyerBottomBar.
    await tester.tap(find.text('Chat'));
    await tester.pumpAndSettle();

    expect(find.text('Messages'), findsOneWidget);
    expect(find.text('Message Seller'), findsOneWidget);

    // Open the seller picker sheet.
    await tester.tap(find.text('Message Seller'));
    await tester.pumpAndSettle();

    expect(find.text('Start a Conversation'), findsOneWidget);
    expect(find.text('Tim Robbins'), findsOneWidget);

    // Pick Tim Robbins to start a new conversation.
    await tester.tap(find.text('Tim Robbins'));
    await tester.pumpAndSettle();

    expect(find.text('Start chatting with Tim Robbins'), findsOneWidget);
    expect(find.text('Artisan Garden Design'), findsOneWidget);

    // Send a message to the seller.
    await tester.enterText(
      find.byType(TextField),
      'Hi Tim, are you available this Saturday?',
    );
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();

    expect(
      find.text('Hi Tim, are you available this Saturday?'),
      findsOneWidget,
    );
  });

  testWidgets('Seller Chat screen displays client overview and quick replies',
      (WidgetTester tester) async {
    await tester.pumpWidget(_wrapWithProviders(const SellerBottomBar()));
    await tester.pumpAndSettle();

    // Tap the Chat tab in SellerBottomBar.
    await tester.tap(find.text('Chat'));
    await tester.pumpAndSettle();

    expect(find.text('Client Messages'), findsOneWidget);
    expect(find.text('Open Threads'), findsOneWidget);
    expect(find.text('Active Jobs'), findsOneWidget);

    // Open Marcus Chen's conversation.
    await tester.tap(find.text('Marcus Chen'));
    await tester.pumpAndSettle();

    expect(find.text('JOB-3109'), findsOneWidget);
    expect(find.text('I can do that time slot.'), findsOneWidget);

    // Tap a seller quick reply and send it.
    await tester.tap(find.text('I can do that time slot.'));
    await tester.pump();
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();

    expect(find.text('I can do that time slot.'), findsAtLeastNWidgets(1));
  });

  testWidgets('Buyer can start a chat from ServiceListingDetailScreen',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _wrapWithProviders(const ServiceListingDetailScreen(0)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Contact Julian'), findsOneWidget);

    await tester.tap(find.text('Contact Julian'));
    await tester.pumpAndSettle();

    expect(find.text('Julian Vance'), findsOneWidget);
    expect(find.text('Elite Home Sanctuary Package'), findsOneWidget);
  });

  test('ChatProvider startOrGetConversation reuses existing buyer-seller thread',
      () {
    final provider = ChatProvider();
    final first = provider.startOrGetConversation(
      sellerName: 'Tim Robbins',
      serviceTitle: 'Artisan Garden Design',
      category: 'Gardening',
    );
    final second = provider.startOrGetConversation(
      sellerName: 'Tim Robbins',
      serviceTitle: 'Artisan Garden Design',
      category: 'Gardening',
    );

    expect(first.id, equals(second.id));
    expect(
      provider.conversationsFor(ChatRole.buyer).any((c) => c.id == first.id),
      isTrue,
    );
  });
}
