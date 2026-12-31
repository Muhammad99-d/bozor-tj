import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/bozor_service.dart';

class ListingDetailScreen extends StatelessWidget {
  final ListingItem item;
  final L10n l10n;
  final AppUser? currentUser;
  final bool isSaved;
  final BozorService service;
  final List<SellerReview> sellerReviews;
  final VoidCallback onToggleSave;
  final VoidCallback onMessage;
  final ValueChanged<int> onOfferPrice;
  final void Function(int rating, String comment) onAddReview;
  final VoidCallback onRequireLogin;

  const ListingDetailScreen({
    super.key,
    required this.item,
    required this.l10n,
    required this.currentUser,
    required this.isSaved,
    required this.service,
    required this.sellerReviews,
    required this.onToggleSave,
    required this.onMessage,
    required this.onOfferPrice,
    required this.onAddReview,
    required this.onRequireLogin,
  });

  void _promptOffer(BuildContext context) {
    if (currentUser == null) {
      onRequireLogin();
      return;
    }
    final ctrl = TextEditingController(text: (item.priceTjs * 0.9).round().toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.t('offer_btn')),
        content: TextField(
          key: const Key('offer_amount_field'),
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(hintText: l10n.t('price')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.t('back'))),
          FilledButton(
            key: const Key('offer_submit_btn'),
            onPressed: () {
              final amount = int.tryParse(ctrl.text.trim());
              if (amount != null && amount > 0) {
                Navigator.pop(ctx);
                onOfferPrice(amount);
              }
            },
            child: Text(l10n.t('send')),
          ),
        ],
      ),
    );
  }

  void _promptReview(BuildContext context) {
    if (currentUser == null) {
      onRequireLogin();
      return;
    }
    int rating = 5;
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(item.sellerName),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (i) => IconButton(
                    icon: Icon(
                      i < rating ? Icons.star : Icons.star_border,
                      color: BozorColors.lightAccent,
                    ),
                    onPressed: () => setD(() => rating = i + 1),
                  ),
                ),
              ),
              TextField(
                controller: ctrl,
                decoration: InputDecoration(hintText: l10n.t('description')),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.t('back'))),
            FilledButton(
              onPressed: () {
                onAddReview(rating, ctrl.text.trim());
                Navigator.pop(ctx);
              },
              child: Text(l10n.t('send')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final phone = service.visibleSellerPhone(isLoggedIn: currentUser != null);

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: 'https://bozor.tj/item/${item.id}'));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.t('link_copied'))),
              );
            },
            icon: const Icon(Icons.share_outlined),
            tooltip: l10n.t('share'),
          ),
          IconButton(
            onPressed: onToggleSave,
            icon: Icon(
              isSaved ? Icons.favorite : Icons.favorite_border,
              color: isSaved ? BozorColors.danger : null,
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (currentUser == null) {
                onRequireLogin();
                return;
              }
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    v == 'report' ? l10n.t('reported_ok') : l10n.t('blocked_ok'),
                  ),
                ),
              );
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'report', child: Text(l10n.t('report'))),
              PopupMenuItem(value: 'block', child: Text(l10n.t('block_user'))),
            ],
          ),
        ],
      ),
      body: ListView(
        children: [
          SizedBox(
            height: 260,
            child: PageView.builder(
              itemCount: item.photoUrls.isEmpty ? 1 : item.photoUrls.length,
              itemBuilder: (_, i) {
                if (item.photoUrls.isEmpty) {
                  return Container(
                    color: cs.surfaceContainerHighest,
                    child: Icon(Icons.image_outlined, size: 48, color: cs.onSurfaceVariant),
                  );
                }
                return CachedNetworkImage(imageUrl: item.photoUrls[i], fit: BoxFit.cover);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.price(item.priceTjs), style: tt.headlineSmall),
                const SizedBox(height: 8),
                Text(item.title, style: tt.titleLarge),
                const SizedBox(height: 8),
                Text(
                  '${l10n.t('city_${item.city}')}${item.district.isNotEmpty ? ', ${item.district}' : ''}',
                  style: tt.bodySmall,
                ),
                const SizedBox(height: 16),
                Text(item.description, style: tt.bodyLarge),
                const SizedBox(height: 20),
                // Seller trust card + reviews
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(BozorSpacing.cardRadius),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: cs.secondary.withValues(alpha: 0.15),
                        child: Icon(Icons.verified_user_outlined, color: cs.secondary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.sellerName, style: tt.titleLarge?.copyWith(fontSize: 15)),
                            Text(
                              '${l10n.t('verified_seller')} • ${sellerReviews.length} ★',
                              style: tt.bodySmall?.copyWith(color: cs.secondary),
                            ),
                            Text(phone ?? l10n.t('phone_hidden'), style: tt.bodySmall),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => _promptReview(context),
                        child: const Text('+ ★'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Safety tip
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cs.secondary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(BozorSpacing.cardRadius),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.shield_outlined, size: 20, color: cs.secondary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.t('safety_tip'),
                          style: tt.bodySmall?.copyWith(color: cs.secondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.surfaceContainerHighest,
                    foregroundColor: cs.onSurface,
                    elevation: 0,
                    minimumSize: const Size(48, 48),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () {
                    if (currentUser == null) {
                      onRequireLogin();
                      return;
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(phone ?? '')),
                    );
                  },
                  child: Text(l10n.t('call_btn')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  key: const Key('detail_offer_btn'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.surfaceContainerHighest,
                    foregroundColor: cs.onSurface,
                    elevation: 0,
                    minimumSize: const Size(48, 48),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () => _promptOffer(context),
                  child: Text(l10n.t('offer_btn'), maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: onMessage,
                  child: Text(l10n.t('message_btn')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
