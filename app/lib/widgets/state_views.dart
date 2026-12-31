import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../models/models.dart';

class OfflineBanner extends StatelessWidget {
  final L10n l10n;
  const OfflineBanner({super.key, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: cs.surfaceContainerHighest,
      child: Row(
        children: [
          Icon(Icons.wifi_off_outlined, size: 16, color: cs.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.t('offline_banner'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class SkeletonListingGrid extends StatelessWidget {
  const SkeletonListingGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surfaceContainerHighest;
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.74,
      ),
      itemCount: 6,
      itemBuilder: (_, __) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(BozorSpacing.cardRadius),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(height: 16, width: 90, color: surface),
          const SizedBox(height: 6),
          Container(height: 14, width: 130, color: surface),
        ],
      ),
    );
  }
}

class EmptyStateView extends StatelessWidget {
  final IconData icon;
  final String message;
  const EmptyStateView({super.key, required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: cs.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class ErrorStateView extends StatelessWidget {
  final L10n l10n;
  final VoidCallback onRetry;
  const ErrorStateView({super.key, required this.l10n, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 44, color: cs.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(l10n.t('error_retry'), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: Text(l10n.t('retry'))),
          ],
        ),
      ),
    );
  }
}

class BozorListingCard extends StatelessWidget {
  final ListingItem item;
  final L10n l10n;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;

  const BozorListingCard({
    super.key,
    required this.item,
    required this.l10n,
    required this.isSaved,
    required this.onTap,
    required this.onToggleSave,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final photo = item.photoUrls.isNotEmpty ? item.photoUrls.first : null;

    return InkWell(
      borderRadius: BorderRadius.circular(BozorSpacing.cardRadius),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(BozorSpacing.cardRadius),
                  child: Container(
                    width: double.infinity,
                    color: cs.surfaceContainerHighest,
                    child: photo != null
                        ? CachedNetworkImage(
                            imageUrl: photo,
                            fit: BoxFit.cover,
                            memCacheWidth: 400,
                            placeholder: (_, __) => Container(color: cs.surfaceContainerHighest),
                            errorWidget: (_, __, ___) =>
                                Icon(Icons.image_outlined, color: cs.onSurfaceVariant),
                          )
                        : Icon(Icons.image_outlined, color: cs.onSurfaceVariant),
                  ),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: Material(
                    color: cs.surface.withValues(alpha: 0.85),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onToggleSave,
                      child: SizedBox(
                        width: 36,
                        height: 36,
                        child: Icon(
                          isSaved ? Icons.favorite : Icons.favorite_border,
                          size: 18,
                          color: isSaved ? BozorColors.danger : cs.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(l10n.price(item.priceTjs), style: tt.titleLarge, maxLines: 1),
          const SizedBox(height: 2),
          Text(
            item.title,
            style: tt.bodyMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            item.district.isNotEmpty
                ? '${l10n.t('city_${item.city}')}, ${item.district}'
                : l10n.t('city_${item.city}'),
            style: tt.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
