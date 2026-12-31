import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bozor_app/main.dart';
import 'package:bozor_app/models/models.dart';
import 'package:bozor_app/services/bozor_service.dart';
import 'package:bozor_app/services/scam_shield.dart';

void main() {
  test('Scam Shield detects links, SMS codes, card data, and prepayment requests', () {
    expect(ScamShield.inspect('Салом, нархаш чанд?'), isNull);
    expect(ScamShield.inspect('Гузаред ба https://pay-fake.tj'), ScamWarningKind.link);
    expect(ScamShield.inspect('Рамзи SMS-ро фиристед'), ScamWarningKind.smsCode);
    expect(ScamShield.inspect('Рақами карта ва CVV диҳед'), ScamWarningKind.cardData);
    expect(ScamShield.inspect('Пешакӣ пул фиристед барои бронь'), ScamWarningKind.prepayment);
  });

  testWidgets('Wanted board lets buyer post a new request', (tester) async {
    final service = BozorService();
    const user = AppUser(
      id: 'u-buyer',
      displayName: 'Ali B.',
      phoneE164: '+992 90 123 4567',
      city: 'Dushanbe',
    );

    await tester.pumpWidget(
      BozorApp(service: service, initialListings: const [], initialUser: user),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nav_wanted_btn')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('wanted_new_btn')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('wanted_title_field')), 'iPhone 13 то 3000 сомонӣ');
    await tester.enterText(find.byKey(const Key('wanted_price_field')), '3000');
    await tester.tap(find.byKey(const Key('wanted_submit_btn')));
    await tester.pumpAndSettle();

    expect(find.text('iPhone 13 то 3000 сомонӣ'), findsOneWidget);
  });

  testWidgets('Offer a price sends an interactive offer card to chat', (tester) async {
    final service = BozorService();
    const user = AppUser(
      id: 'u-buyer',
      displayName: 'Ali B.',
      phoneE164: '+992 90 123 4567',
      city: 'Dushanbe',
    );
    final listing = ListingItem(
      id: 'l-1',
      sellerName: 'Farhod R.',
      categoryId: 'electronics',
      title: 'iPhone 14 Pro',
      description: 'Original',
      priceTjs: 8000,
      condition: 'used',
      city: 'Dushanbe',
      district: 'Сино',
      photoUrls: const [],
      status: 'approved',
      views: 5,
      createdAt: DateTime(2026, 12, 31),
    );

    await tester.pumpWidget(
      BozorApp(service: service, initialListings: [listing], initialUser: user),
    );
    await tester.pumpAndSettle();

    final card = find.text('iPhone 14 Pro');
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('detail_offer_btn')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('offer_amount_field')), '7200');
    await tester.tap(find.byKey(const Key('offer_submit_btn')));
    await tester.pumpAndSettle();

    expect(find.textContaining('7 200'), findsOneWidget);
  });
}
