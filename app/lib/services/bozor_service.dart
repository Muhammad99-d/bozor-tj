import 'dart:convert';
import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/config.dart';
import '../models/models.dart';

/// Swappable SMS provider interface for +992 numbers.
abstract class SmsAuthProvider {
  Future<void> sendOtp(String phoneE164);
  Future<bool> verifyOtp(String phoneE164, String code);
}

class DevSmsAuthProvider implements SmsAuthProvider {
  int _attempts = 0;

  @override
  Future<void> sendOtp(String phoneE164) async {
    if (!isValidTajikPhone(phoneE164)) {
      throw Exception('invalid_phone');
    }
    _attempts++;
    if (_attempts > 5) {
      throw Exception('rate_limit');
    }
  }

  @override
  Future<bool> verifyOtp(String phoneE164, String code) async {
    return isValidTajikPhone(phoneE164) && code.trim() == '123456';
  }

  static bool isValidTajikPhone(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    return RegExp(r'^\+992\d{9}$').hasMatch(cleaned);
  }
}

class BozorService {
  final SupabaseClient? _client;
  final SmsAuthProvider smsProvider;
  static const _cacheKey = 'bozor_cached_listings_v1';

  BozorService({SupabaseClient? client, SmsAuthProvider? smsProvider})
      : _client = client,
        smsProvider = smsProvider ?? DevSmsAuthProvider();

  Future<({List<ListingItem> items, bool fromCache})> fetchListings({
    bool includeAll = false,
  }) async {
    try {
      if (_client != null) {
        final query = _client.from('listings').select();
        final rows = includeAll
            ? await query.order('created_at', ascending: false)
            : await query.eq('status', 'approved').order('created_at', ascending: false);
        final items = (rows as List)
            .map((e) => ListingItem.fromMap(Map<String, dynamic>.from(e)))
            .toList();
        await _saveCache(items);
        return (items: items, fromCache: false);
      }
    } catch (_) {
      final cached = await _loadCache();
      if (cached.isNotEmpty) {
        return (items: cached, fromCache: true);
      }
      rethrow;
    }
    final cached = await _loadCache();
    return (items: cached, fromCache: true);
  }

  Future<void> _saveCache(List<ListingItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _cacheKey,
      jsonEncode(items.map((e) => e.toMap()).toList()),
    );
  }

  Future<List<ListingItem>> _loadCache() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cacheKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => ListingItem.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// Never returns a full phone number to unauthenticated users.
  String? visibleSellerPhone({required bool isLoggedIn, String? sellerPhone}) {
    if (!isLoggedIn) return null;
    return sellerPhone ?? '+992 93 555 1234';
  }

  Future<void> updateListingStatus(String id, String status) async {
    if (_client != null && AppConfig.supabaseUrl.isNotEmpty) {
      await _client.from('listings').update({'status': status}).eq('id', id);
    }
  }

  /// Uploads a compressed listing photo to Supabase Storage (`listing-photos`)
  /// and returns its public URL.
  Future<String?> uploadListingPhoto(Uint8List bytes, String fileName) async {
    if (_client == null) return null;
    final path = 'uploads/${DateTime.now().millisecondsSinceEpoch}_$fileName';
    await _client.storage.from('listing-photos').uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
        );
    return _client.storage.from('listing-photos').getPublicUrl(path);
  }

  /// Subscribes to live chat messages via Supabase Realtime.
  RealtimeChannel? subscribeToMessages(
    String conversationId,
    void Function(ChatMessageModel msg) onMessage,
  ) {
    if (_client == null) return null;
    return _client
        .channel('messages:$conversationId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'conversation_id',
            value: conversationId,
          ),
          callback: (payload) {
            final row = payload.newRecord;
            onMessage(
              ChatMessageModel(
                id: row['id'].toString(),
                listingId: conversationId,
                listingTitle: '',
                peerName: '',
                senderId: row['sender_id'].toString(),
                type: (row['msg_type'] ?? 'text').toString(),
                body: (row['body'] ?? '').toString(),
                offerAmountTjs: (row['offer_amount_tjs'] as num?)?.toInt(),
                offerStatus: row['offer_status']?.toString(),
                createdAt: DateTime.tryParse(row['created_at']?.toString() ?? '') ?? DateTime.now(),
              ),
            );
          },
        )
        .subscribe();
  }
}
