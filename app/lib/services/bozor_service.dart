import 'dart:convert';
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
}
