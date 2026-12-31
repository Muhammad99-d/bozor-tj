import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bozor_app/main.dart';
import 'package:bozor_app/models/models.dart';
import 'package:bozor_app/services/bozor_service.dart';
import 'package:bozor_app/services/price_hint.dart';

ListingItem _makeListing(String id, int price, {String category = 'electronics', String city = 'Dushanbe'}) {
  return ListingItem(
    id: id,
    sellerName: 'Seller',
    categoryId: category,
    title: 'Item $id',
    description: '',
    priceTjs: price,
    condition: 'used',
    city: city,
    district: '',
    photoUrls: const [],
    status: 'approved',
    views: 1,
    createdAt: DateTime(2026, 12, 31),
  );
}

void main() {
  test('PriceHintService returns null when fewer than 10 similar listings exist', () {
    final target = _makeListing('target', 5000);
    final nineSimilar = List.generate(9, (i) => _makeListing('s-$i', 5000));
    expect(PriceHintService.evaluate(target, [target, ...nineSimilar]), isNull);
  });

  test('PriceHintService returns Low / Fair / High when 10+ similar listings exist', () {
    final tenSimilar = List.generate(10, (i) => _makeListing('s-$i', 5000));
    expect(
      PriceHintService.evaluate(_makeListing('low', 3500), tenSimilar),
      PriceHintLevel.low,
    );
    expect(
      PriceHintService.evaluate(_makeListing('fair', 5000), tenSimilar),
      PriceHintLevel.fair,
    );
    expect(
      PriceHintService.evaluate(_makeListing('high', 6500), tenSimilar),
      PriceHintLevel.high,
    );
  });

  testWidgets('Map view toggle renders Tajikistan map and voice search button works', (tester) async {
    final service = BozorService();
    await tester.pumpWidget(
      BozorApp(
        service: service,
        initialListings: [_makeListing('1', 5000, city: 'Dushanbe')],
      ),
    );
    await tester.pumpAndSettle();

    // Switch to Map view
    await tester.tap(find.text('Харита'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tajikistan_map_canvas')), findsOneWidget);

    // Voice search button exists
    expect(find.byKey(const Key('voice_search_btn')), findsOneWidget);
  });
}
