import 'package:flutter/material.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../models/models.dart';

class TajikistanMapView extends StatelessWidget {
  final L10n l10n;
  final List<ListingItem> listings;
  final ValueChanged<String> onSelectCity;

  const TajikistanMapView({
    super.key,
    required this.l10n,
    required this.listings,
    required this.onSelectCity,
  });

  // Relative coordinates on a Tajikistan regional map canvas
  static const Map<String, Offset> _cityPositions = {
    'Khujand': Offset(0.32, 0.16),
    'Istaravshan': Offset(0.28, 0.28),
    'Dushanbe': Offset(0.26, 0.50),
    'Bokhtar': Offset(0.27, 0.72),
    'Kulob': Offset(0.42, 0.74),
    'Khorog': Offset(0.72, 0.76),
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (ctx, constraints) {
          return Container(
            key: const Key('tajikistan_map_canvas'),
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(BozorSpacing.cardRadius),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 12,
                  left: 12,
                  child: Text(
                    'Tajikistan (${listings.length})',
                    style: tt.bodySmall,
                  ),
                ),
                ..._cityPositions.entries.map((entry) {
                  final city = entry.key;
                  final pos = entry.value;
                  final count = listings.where((l) => l.city == city).length;
                  return Positioned(
                    left: (constraints.maxWidth - 110) * pos.dx,
                    top: (constraints.maxHeight - 56) * pos.dy,
                    child: InkWell(
                      onTap: () => onSelectCity(city),
                      borderRadius: BorderRadius.circular(BozorSpacing.pillRadius),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: count > 0 ? cs.primary : cs.surface,
                          borderRadius: BorderRadius.circular(BozorSpacing.pillRadius),
                        ),
                        child: Text(
                          '${l10n.t('city_$city')} ($count)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: count > 0 ? BozorColors.onAccent : cs.onSurface,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}
