import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bozor_app/main.dart';
import 'package:bozor_app/models/models.dart';
import 'package:bozor_app/services/bozor_service.dart';

void main() {
  final sampleListings = [
    ListingItem(
      id: 'item-1',
      sellerName: 'Farhod R.',
      categoryId: 'electronics',
      title: 'iPhone 14 Pro 256GB',
      description: 'Дар ҳолати аъло',
      priceTjs: 7900,
      condition: 'used',
      city: 'Dushanbe',
      district: 'Исмоили Сомонӣ',
      photoUrls: const [],
      status: 'approved',
      views: 10,
      createdAt: DateTime(2026, 12, 31),
    ),
  ];

  testWidgets('1. Login with +992 phone and SMS code works & masks phone for guests', (tester) async {
    final service = BozorService();
    // Guest cannot see phone number
    expect(service.visibleSellerPhone(isLoggedIn: false), isNull);
    expect(service.visibleSellerPhone(isLoggedIn: true), isNotNull);

    await tester.pumpWidget(BozorApp(service: service, initialListings: sampleListings));
    await tester.pumpAndSettle();

    // Tap Me tab
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();

    // Send SMS code
    await tester.tap(find.byKey(const Key('login_send_btn')));
    await tester.pumpAndSettle();

    // Enter dev OTP 123456 and verify
    await tester.enterText(find.byKey(const Key('login_code_field')), '123456');
    await tester.tap(find.byKey(const Key('login_verify_btn')));
    await tester.pumpAndSettle();

    expect(find.text('+992 90 123 4567'), findsOneWidget);
  });

  testWidgets('2. Posting a listing step-by-step adds it to Home feed', (tester) async {
    final service = BozorService();
    const user = AppUser(
      id: 'u-test',
      displayName: 'Test Seller',
      phoneE164: '+992 90 123 4567',
      city: 'Dushanbe',
    );

    await tester.pumpWidget(
      BozorApp(service: service, initialListings: sampleListings, initialUser: user),
    );
    await tester.pumpAndSettle();

    // Open Post tab
    await tester.tap(find.byKey(const Key('nav_post_btn')));
    await tester.pumpAndSettle();

    // Step 1 -> Step 2
    await tester.tap(find.byKey(const Key('post_next_btn')));
    await tester.pumpAndSettle();

    // Fill title and price
    await tester.enterText(find.byKey(const Key('post_title_field')), 'MacBook Air M2');
    await tester.enterText(find.byKey(const Key('post_price_field')), '11500');

    // Step 2 -> Step 3 -> Publish
    await tester.tap(find.byKey(const Key('post_next_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('post_publish_btn')));
    await tester.pumpAndSettle();

    expect(find.text('MacBook Air M2'), findsOneWidget);
  });

  testWidgets('3. Chatting with a seller sends and displays a message', (tester) async {
    final service = BozorService();
    const user = AppUser(
      id: 'u-test',
      displayName: 'Test Buyer',
      phoneE164: '+992 90 123 4567',
      city: 'Dushanbe',
    );

    await tester.pumpWidget(
      BozorApp(service: service, initialListings: sampleListings, initialUser: user),
    );
    await tester.pumpAndSettle();

    // Open listing detail
    final cardFinder = find.text('iPhone 14 Pro 256GB');
    await tester.ensureVisible(cardFinder);
    await tester.pumpAndSettle();
    await tester.tap(cardFinder);
    await tester.pumpAndSettle();

    // Tap Message button
    await tester.tap(find.byType(FilledButton).first);
    await tester.pumpAndSettle();

    // Send a message
    await tester.enterText(find.byKey(const Key('chat_input_field')), 'Салом! Ҳанӯз ҳаст?');
    await tester.tap(find.byKey(const Key('chat_send_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Салом! Ҳанӯз ҳаст?'), findsOneWidget);
  });
}
