import '../models/models.dart';

enum PriceHintLevel { low, fair, high }

class PriceHintService {
  static const int minSimilarListings = 10;

  /// Returns Low / Fair / High compared to similar listings in the same category.
  /// Returns null if there are fewer than 10 similar listings (per product spec).
  static PriceHintLevel? evaluate(ListingItem target, List<ListingItem> allListings) {
    final similar = allListings
        .where((l) =>
            l.id != target.id &&
            l.status == 'approved' &&
            l.categoryId == target.categoryId &&
            l.priceTjs > 0)
        .map((l) => l.priceTjs)
        .toList()
      ..sort();

    if (similar.length < minSimilarListings) {
      return null;
    }

    final median = similar[similar.length ~/ 2];
    if (target.priceTjs < median * 0.85) return PriceHintLevel.low;
    if (target.priceTjs > median * 1.15) return PriceHintLevel.high;
    return PriceHintLevel.fair;
  }
}
