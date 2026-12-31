import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config.dart';
import 'core/l10n.dart';
import 'core/theme.dart';
import 'models/models.dart';
import 'screens/chats_screen.dart';
import 'screens/home_screen.dart';
import 'screens/listing_detail_screen.dart';
import 'screens/me_screen.dart';
import 'screens/post_wizard_screen.dart';
import 'screens/wanted_screen.dart';
import 'services/bozor_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SupabaseClient? client;
  try {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
    client = Supabase.instance.client;
  } catch (_) {}
  runApp(BozorApp(service: BozorService(client: client)));
}

class BozorApp extends StatefulWidget {
  final BozorService service;
  final List<ListingItem>? initialListings;
  final AppUser? initialUser;

  const BozorApp({
    super.key,
    required this.service,
    this.initialListings,
    this.initialUser,
  });

  @override
  State<BozorApp> createState() => _BozorAppState();
}

class _BozorAppState extends State<BozorApp> {
  int _tab = 0;
  AppLang _lang = AppLang.tg;
  bool _darkMode = false;
  AppUser? _user;
  List<ListingItem> _listings = [];
  bool _loading = true;
  bool _hasError = false;
  bool _isOffline = false;
  final Set<String> _savedIds = {};
  final List<ChatMessageModel> _messages = [];
  final List<WantedRequest> _wantedRequests = [
    WantedRequest(
      id: 'w-1',
      buyerName: 'Rustam T.',
      categoryId: 'electronics',
      title: 'Меҷӯям iPhone 13 128GB, ҳолати хуб',
      maxPriceTjs: 4500,
      city: 'Dushanbe',
      createdAt: DateTime(2026, 12, 31),
    ),
    WantedRequest(
      id: 'w-2',
      buyerName: 'Nigina S.',
      categoryId: 'real_estate',
      title: 'Иҷораи хонаи 1-хонагӣ дар Сино',
      maxPriceTjs: 2500,
      city: 'Dushanbe',
      createdAt: DateTime(2026, 12, 31),
    ),
  ];
  final List<SellerReview> _reviews = [];
  String? _chatListingId;
  String? _chatListingTitle;
  String? _chatPeerName;

  @override
  void initState() {
    super.initState();
    _user = widget.initialUser;
    if (widget.initialListings != null) {
      _listings = List.of(widget.initialListings!);
      _loading = false;
    } else {
      _loadListings();
    }
  }

  Future<void> _loadListings() async {
    setState(() {
      _loading = true;
      _hasError = false;
    });
    try {
      final res = await widget.service.fetchListings(includeAll: _user?.isAdmin ?? false);
      setState(() {
        _listings = res.items;
        _isOffline = res.fromCache;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _hasError = true;
        _loading = false;
      });
    }
  }

  void _requireLogin() => setState(() => _tab = 4);

  void _toggleSave(String id) {
    if (_user == null) {
      _requireLogin();
      return;
    }
    setState(() {
      if (!_savedIds.add(id)) _savedIds.remove(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n(_lang);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: l10n.t('app_name'),
      theme: BozorTheme.light(),
      darkTheme: BozorTheme.dark(),
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      home: Builder(
        builder: (ctx) => Scaffold(
          appBar: AppBar(
            title: Text(l10n.t('app_name'), style: Theme.of(ctx).textTheme.headlineSmall),
            actions: [
              TextButton(
                onPressed: () {
                  const order = AppLang.values;
                  setState(() => _lang = order[(_lang.index + 1) % order.length]);
                },
                child: Text(_lang.name.toUpperCase()),
              ),
              IconButton(
                onPressed: () => setState(() => _darkMode = !_darkMode),
                icon: Icon(_darkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
              ),
            ],
          ),
          body: IndexedStack(
            index: _tab,
            children: [
              HomeScreen(
                l10n: l10n,
                listings: _listings,
                loading: _loading,
                hasError: _hasError,
                isOffline: _isOffline,
                savedIds: _savedIds,
                onRetry: _loadListings,
                onToggleSave: _toggleSave,
                onOpenListing: (item) {
                  Navigator.push(
                    ctx,
                    MaterialPageRoute(
                      builder: (_) => ListingDetailScreen(
                        item: item,
                        l10n: l10n,
                        currentUser: _user,
                        isSaved: _savedIds.contains(item.id),
                        service: widget.service,
                        sellerReviews: _reviews.where((r) => r.sellerName == item.sellerName).toList(),
                        onToggleSave: () => _toggleSave(item.id),
                        onRequireLogin: () {
                          Navigator.pop(ctx);
                          _requireLogin();
                        },
                        onAddReview: (rating, comment) {
                          setState(() {
                            _reviews.add(
                              SellerReview(
                                id: DateTime.now().microsecondsSinceEpoch.toString(),
                                sellerName: item.sellerName,
                                reviewerName: _user!.displayName,
                                rating: rating,
                                comment: comment,
                                createdAt: DateTime.now(),
                              ),
                            );
                          });
                        },
                        onOfferPrice: (amount) {
                          Navigator.pop(ctx);
                          setState(() {
                            _chatListingId = item.id;
                            _chatListingTitle = item.title;
                            _chatPeerName = item.sellerName;
                            _messages.add(
                              ChatMessageModel(
                                id: DateTime.now().microsecondsSinceEpoch.toString(),
                                listingId: item.id,
                                listingTitle: item.title,
                                peerName: item.sellerName,
                                senderId: _user!.id,
                                type: 'offer',
                                body: l10n.price(amount),
                                offerAmountTjs: amount,
                                offerStatus: 'pending',
                                createdAt: DateTime.now(),
                              ),
                            );
                            _tab = 3;
                          });
                        },
                        onMessage: () {
                          Navigator.pop(ctx);
                          if (_user == null) {
                            _requireLogin();
                            return;
                          }
                          setState(() {
                            _chatListingId = item.id;
                            _chatListingTitle = item.title;
                            _chatPeerName = item.sellerName;
                            _tab = 3;
                          });
                        },
                      ),
                    ),
                  );
                },
              ),
              WantedScreen(
                l10n: l10n,
                currentUser: _user,
                requests: _wantedRequests,
                onRequireLogin: _requireLogin,
                onCreateRequest: (req) => setState(() => _wantedRequests.insert(0, req)),
                onReplyToRequest: (req) {
                  if (_user == null) {
                    _requireLogin();
                    return;
                  }
                  setState(() {
                    _chatListingId = req.id;
                    _chatListingTitle = req.title;
                    _chatPeerName = req.buyerName;
                    _tab = 3;
                  });
                },
              ),
              PostWizardScreen(
                l10n: l10n,
                currentUser: _user,
                onRequireLogin: _requireLogin,
                onPublished: (item) {
                  setState(() {
                    _listings.insert(0, item);
                    _tab = 0;
                  });
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(content: Text(l10n.t('published_ok'))),
                  );
                },
              ),
              ChatsScreen(
                l10n: l10n,
                currentUser: _user,
                messages: _messages,
                activeListingId: _chatListingId,
                activeListingTitle: _chatListingTitle,
                activePeerName: _chatPeerName,
                onRequireLogin: _requireLogin,
                onRespondOffer: (msgId, newStatus) {
                  setState(() {
                    final idx = _messages.indexWhere((m) => m.id == msgId);
                    if (idx != -1) {
                      _messages[idx] = _messages[idx].copyWith(offerStatus: newStatus);
                    }
                  });
                },
                onSendMessage: (listingId, listingTitle, peerName, text, type, {int? offerAmountTjs}) {
                  setState(() {
                    _messages.add(
                      ChatMessageModel(
                        id: DateTime.now().microsecondsSinceEpoch.toString(),
                        listingId: listingId,
                        listingTitle: listingTitle,
                        peerName: peerName,
                        senderId: _user!.id,
                        type: type,
                        body: text,
                        offerAmountTjs: offerAmountTjs,
                        offerStatus: type == 'offer' ? 'pending' : null,
                        createdAt: DateTime.now(),
                      ),
                    );
                  });
                },
              ),
              MeScreen(
                l10n: l10n,
                lang: _lang,
                onChangeLang: (l) => setState(() => _lang = l),
                darkMode: _darkMode,
                onToggleDarkMode: (v) => setState(() => _darkMode = v),
                currentUser: _user,
                service: widget.service,
                listings: _listings,
                savedIds: _savedIds,
                onLoggedIn: (u) {
                  setState(() => _user = u);
                  _loadListings();
                },
                onLogout: () => setState(() {
                  _user = null;
                  _savedIds.clear();
                }),
                onModerate: (id, status) async {
                  await widget.service.updateListingStatus(id, status);
                  setState(() {
                    _listings = _listings
                        .map((e) => e.id == id
                            ? ListingItem(
                                id: e.id,
                                sellerId: e.sellerId,
                                sellerName: e.sellerName,
                                categoryId: e.categoryId,
                                title: e.title,
                                description: e.description,
                                priceTjs: e.priceTjs,
                                condition: e.condition,
                                city: e.city,
                                district: e.district,
                                photoUrls: e.photoUrls,
                                status: status,
                                views: e.views,
                                createdAt: e.createdAt,
                              )
                            : e)
                        .toList();
                  });
                },
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              height: 68,
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.surface,
                border: Border(
                  top: BorderSide(
                    color: Theme.of(ctx).colorScheme.surfaceContainerHighest,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavItem(
                    icon: Icons.home_outlined,
                    label: l10n.t('tab_home'),
                    selected: _tab == 0,
                    onTap: () => setState(() => _tab = 0),
                  ),
                  _NavItem(
                    key: const Key('nav_wanted_btn'),
                    icon: Icons.campaign_outlined,
                    label: l10n.t('tab_wanted'),
                    selected: _tab == 1,
                    onTap: () => setState(() => _tab = 1),
                  ),
                  FilledButton.icon(
                    key: const Key('nav_post_btn'),
                    onPressed: () => setState(() => _tab = 2),
                    icon: const Icon(Icons.add, size: 20),
                    label: Text(l10n.t('tab_post')),
                  ),
                  _NavItem(
                    icon: Icons.chat_bubble_outline,
                    label: l10n.t('tab_chats'),
                    selected: _tab == 3,
                    onTap: () => setState(() => _tab = 3),
                  ),
                  _NavItem(
                    icon: Icons.person_outline,
                    label: l10n.t('tab_me'),
                    selected: _tab == 4,
                    onTap: () => setState(() => _tab = 4),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = selected ? cs.primary : cs.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 56,
        height: 48,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: color, fontWeight: selected ? FontWeight.w600 : FontWeight.w400),
            ),
          ],
        ),
      ),
    );
  }
}
