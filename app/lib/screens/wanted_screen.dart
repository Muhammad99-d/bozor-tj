import 'package:flutter/material.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../widgets/state_views.dart';

class WantedScreen extends StatelessWidget {
  final L10n l10n;
  final AppUser? currentUser;
  final List<WantedRequest> requests;
  final VoidCallback onRequireLogin;
  final ValueChanged<WantedRequest> onCreateRequest;
  final ValueChanged<WantedRequest> onReplyToRequest;

  const WantedScreen({
    super.key,
    required this.l10n,
    required this.currentUser,
    required this.requests,
    required this.onRequireLogin,
    required this.onCreateRequest,
    required this.onReplyToRequest,
  });

  void _openComposer(BuildContext context) {
    if (currentUser == null) {
      onRequireLogin();
      return;
    }
    final titleCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    String category = 'electronics';
    String city = currentUser!.city;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.t('tab_wanted'), style: Theme.of(ctx).textTheme.headlineSmall),
              const SizedBox(height: 12),
              TextField(
                key: const Key('wanted_title_field'),
                controller: titleCtrl,
                decoration: InputDecoration(hintText: l10n.t('title')),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('wanted_price_field'),
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(hintText: l10n.t('max_price')),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: category,
                items: ['transport', 'real_estate', 'electronics', 'home', 'jobs', 'services']
                    .map((c) => DropdownMenuItem(value: c, child: Text(l10n.t('cat_$c'))))
                    .toList(),
                onChanged: (v) => setModal(() => category = v ?? 'electronics'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: city,
                items: ['Dushanbe', 'Khujand', 'Bokhtar', 'Kulob', 'Istaravshan', 'Khorog']
                    .map((c) => DropdownMenuItem(value: c, child: Text(l10n.t('city_$c'))))
                    .toList(),
                onChanged: (v) => setModal(() => city = v ?? 'Dushanbe'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('wanted_submit_btn'),
                  onPressed: () {
                    final maxPrice = int.tryParse(priceCtrl.text.trim()) ?? 0;
                    if (titleCtrl.text.trim().isEmpty || maxPrice <= 0) return;
                    onCreateRequest(
                      WantedRequest(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        buyerName: currentUser!.displayName,
                        categoryId: category,
                        title: titleCtrl.text.trim(),
                        maxPriceTjs: maxPrice,
                        city: city,
                        createdAt: DateTime.now(),
                      ),
                    );
                    Navigator.pop(ctx);
                  },
                  child: Text(l10n.t('publish')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.t('tab_wanted'), style: tt.headlineSmall),
              const SizedBox(height: 4),
              Text(l10n.t('wanted_title'), style: tt.bodySmall),
            ],
          ),
        ),
        Expanded(
          child: requests.isEmpty
              ? EmptyStateView(icon: Icons.campaign_outlined, message: l10n.t('wanted_title'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: requests.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final req = requests[i];
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(BozorSpacing.cardRadius),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(req.title, style: tt.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(
                            '${l10n.t('max_price')} ${l10n.price(req.maxPriceTjs)}',
                            style: tt.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${l10n.t('city_${req.city}')} • ${req.buyerName}',
                            style: tt.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: cs.surface,
                                foregroundColor: cs.onSurface,
                                elevation: 0,
                                minimumSize: const Size(48, 48),
                                shape: const StadiumBorder(),
                              ),
                              onPressed: () => onReplyToRequest(req),
                              child: Text(l10n.t('message_btn')),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const Key('wanted_new_btn'),
              onPressed: () => _openComposer(context),
              child: Text('${l10n.t('tab_wanted')}...'),
            ),
          ),
        ),
      ],
    );
  }
}
