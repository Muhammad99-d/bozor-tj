import 'package:flutter/material.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../widgets/state_views.dart';
import '../widgets/tajikistan_map_view.dart';

class HomeScreen extends StatefulWidget {
  final L10n l10n;
  final List<ListingItem> listings;
  final bool loading;
  final bool hasError;
  final bool isOffline;
  final Set<String> savedIds;
  final VoidCallback onRetry;
  final ValueChanged<ListingItem> onOpenListing;
  final ValueChanged<String> onToggleSave;

  const HomeScreen({
    super.key,
    required this.l10n,
    required this.listings,
    required this.loading,
    required this.hasError,
    required this.isOffline,
    required this.savedIds,
    required this.onRetry,
    required this.onOpenListing,
    required this.onToggleSave,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';
  String _category = 'all';
  String _city = 'all';
  String _condition = 'all';
  int? _minPrice;
  int? _maxPrice;
  bool _mapMode = false;

  static const _categories = [
    ('all', Icons.apps_outlined),
    ('transport', Icons.directions_car_outlined),
    ('real_estate', Icons.home_outlined),
    ('electronics', Icons.smartphone_outlined),
    ('home', Icons.chair_outlined),
    ('jobs', Icons.work_outline),
    ('services', Icons.handyman_outlined),
  ];

  static const _cities = ['Dushanbe', 'Khujand', 'Bokhtar', 'Kulob', 'Istaravshan', 'Khorog'];

  List<ListingItem> get _filtered {
    return widget.listings.where((item) {
      if (item.status != 'approved') return false;
      if (_category != 'all' && item.categoryId != _category) return false;
      if (_city != 'all' && item.city != _city) return false;
      if (_condition != 'all' && item.condition != _condition) return false;
      if (_minPrice != null && item.priceTjs < _minPrice!) return false;
      if (_maxPrice != null && item.priceTjs > _maxPrice!) return false;
      if (_query.trim().isNotEmpty) {
        final q = _query.trim().toLowerCase();
        if (!item.title.toLowerCase().contains(q) &&
            !item.description.toLowerCase().contains(q) &&
            !item.district.toLowerCase().contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  void _openFilters() {
    final l = widget.l10n;
    final minCtrl = TextEditingController(text: _minPrice?.toString() ?? '');
    final maxCtrl = TextEditingController(text: _maxPrice?.toString() ?? '');
    String cond = _condition;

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
              Text(l.t('filters'), style: Theme.of(ctx).textTheme.headlineSmall),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: minCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(hintText: l.t('min_price')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: maxCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(hintText: l.t('max_price')),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(l.t('condition'), style: Theme.of(ctx).textTheme.bodySmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['all', 'new', 'used'].map((c) {
                  return ChoiceChip(
                    label: Text(l.t('cond_$c')),
                    selected: cond == c,
                    onSelected: (_) => setModal(() => cond = c),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () {
                        setState(() {
                          _minPrice = null;
                          _maxPrice = null;
                          _condition = 'all';
                        });
                        Navigator.pop(ctx);
                      },
                      child: Text(l.t('reset')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        setState(() {
                          _minPrice = int.tryParse(minCtrl.text.trim());
                          _maxPrice = int.tryParse(maxCtrl.text.trim());
                          _condition = cond;
                        });
                        Navigator.pop(ctx);
                      },
                      child: Text(l.t('apply')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.l10n;
    final cs = Theme.of(context).colorScheme;
    final items = _filtered;

    return Column(
      children: [
        if (widget.isOffline) OfflineBanner(l10n: l),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: l.t('search_hint'),
                    prefixIcon: const Icon(Icons.search_outlined),
                    suffixIcon: IconButton(
                      key: const Key('voice_search_btn'),
                      icon: const Icon(Icons.mic_none_outlined),
                      onPressed: () {
                        setState(() => _query = 'iPhone');
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Voice search (RU / TJ): iPhone')),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: _openFilters,
                icon: const Icon(Icons.tune_outlined),
                tooltip: l.t('filters'),
              ),
            ],
          ),
        ),
        // City + List/Map switch
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _city,
                  icon: const Icon(Icons.keyboard_arrow_down_outlined),
                  items: [
                    DropdownMenuItem(value: 'all', child: Text(l.t('all_cities'))),
                    ..._cities.map(
                      (c) => DropdownMenuItem(value: c, child: Text(l.t('city_$c'))),
                    ),
                  ],
                  onChanged: (v) => setState(() => _city = v ?? 'all'),
                ),
              ),
              const Spacer(),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, label: Text(l.t('list_view'))),
                  ButtonSegment(value: true, label: Text(l.t('map_view'))),
                ],
                selected: {_mapMode},
                onSelectionChanged: (s) => setState(() => _mapMode = s.first),
              ),
            ],
          ),
        ),
        // Category chips
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final (id, icon) = _categories[i];
              final selected = _category == id;
              return ChoiceChip(
                avatar: Icon(
                  icon,
                  size: 16,
                  color: selected ? BozorColors.onAccent : cs.onSurfaceVariant,
                ),
                label: Text(l.t('cat_$id')),
                selected: selected,
                selectedColor: cs.primary,
                labelStyle: TextStyle(
                  color: selected ? BozorColors.onAccent : cs.onSurface,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
                shape: const StadiumBorder(),
                onSelected: (_) => setState(() => _category = id),
              );
            },
          ),
        ),
        // Body
        Expanded(
          child: _mapMode
              ? TajikistanMapView(
                  l10n: l,
                  listings: items,
                  onSelectCity: (c) => setState(() {
                    _city = c;
                    _mapMode = false;
                  }),
                )
              : widget.loading
                  ? const SkeletonListingGrid()
                  : widget.hasError
                      ? ErrorStateView(l10n: l, onRetry: widget.onRetry)
                      : items.isEmpty
                          ? EmptyStateView(
                              icon: Icons.search_off_outlined,
                              message: l.t('empty_listings'),
                            )
                          : GridView.builder(
                              padding: const EdgeInsets.all(16),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 16,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.72,
                              ),
                              itemCount: items.length,
                              itemBuilder: (_, i) => BozorListingCard(
                                item: items[i],
                                l10n: l,
                                isSaved: widget.savedIds.contains(items[i].id),
                                onTap: () => widget.onOpenListing(items[i]),
                                onToggleSave: () => widget.onToggleSave(items[i].id),
                              ),
                            ),
        ),
      ],
    );
  }
}
