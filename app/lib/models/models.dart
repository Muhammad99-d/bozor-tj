class AppUser {
  final String id;
  final String displayName;
  final String phoneE164;
  final String city;
  final bool isAdmin;

  const AppUser({
    required this.id,
    required this.displayName,
    required this.phoneE164,
    required this.city,
    this.isAdmin = false,
  });
}

class ListingItem {
  final String id;
  final String? sellerId;
  final String sellerName;
  final String categoryId;
  final String title;
  final String description;
  final int priceTjs;
  final String condition;
  final String city;
  final String district;
  final List<String> photoUrls;
  final String status;
  final int views;
  final DateTime createdAt;

  const ListingItem({
    required this.id,
    this.sellerId,
    required this.sellerName,
    required this.categoryId,
    required this.title,
    required this.description,
    required this.priceTjs,
    required this.condition,
    required this.city,
    required this.district,
    required this.photoUrls,
    required this.status,
    required this.views,
    required this.createdAt,
  });

  factory ListingItem.fromMap(Map<String, dynamic> map) {
    final photos = (map['photo_urls'] as List?)?.map((e) => e.toString()).toList() ?? [];
    return ListingItem(
      id: map['id'].toString(),
      sellerId: map['seller_id']?.toString(),
      sellerName: (map['seller_name'] ?? 'Bozor Seller').toString(),
      categoryId: (map['category_id'] ?? 'electronics').toString(),
      title: (map['title'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      priceTjs: (map['price_tjs'] as num?)?.toInt() ?? 0,
      condition: (map['condition'] ?? 'used').toString(),
      city: (map['city'] ?? 'Dushanbe').toString(),
      district: (map['district'] ?? '').toString(),
      photoUrls: photos,
      status: (map['status'] ?? 'approved').toString(),
      views: (map['views'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'seller_id': sellerId,
        'seller_name': sellerName,
        'category_id': categoryId,
        'title': title,
        'description': description,
        'price_tjs': priceTjs,
        'condition': condition,
        'city': city,
        'district': district,
        'photo_urls': photoUrls,
        'status': status,
        'views': views,
        'created_at': createdAt.toIso8601String(),
      };
}

class ChatMessageModel {
  final String id;
  final String listingId;
  final String listingTitle;
  final String peerName;
  final String senderId;
  final String type; // text | image | voice | offer
  final String body;
  final int? offerAmountTjs;
  final String? offerStatus; // pending | accepted | refused | countered
  final DateTime createdAt;

  const ChatMessageModel({
    required this.id,
    required this.listingId,
    required this.listingTitle,
    required this.peerName,
    required this.senderId,
    required this.type,
    required this.body,
    this.offerAmountTjs,
    this.offerStatus,
    required this.createdAt,
  });

  ChatMessageModel copyWith({String? offerStatus}) => ChatMessageModel(
        id: id,
        listingId: listingId,
        listingTitle: listingTitle,
        peerName: peerName,
        senderId: senderId,
        type: type,
        body: body,
        offerAmountTjs: offerAmountTjs,
        offerStatus: offerStatus ?? this.offerStatus,
        createdAt: createdAt,
      );
}

class WantedRequest {
  final String id;
  final String buyerName;
  final String categoryId;
  final String title;
  final int maxPriceTjs;
  final String city;
  final DateTime createdAt;

  const WantedRequest({
    required this.id,
    required this.buyerName,
    required this.categoryId,
    required this.title,
    required this.maxPriceTjs,
    required this.city,
    required this.createdAt,
  });

  factory WantedRequest.fromMap(Map<String, dynamic> map) => WantedRequest(
        id: map['id'].toString(),
        buyerName: (map['buyer_name'] ?? 'Buyer').toString(),
        categoryId: (map['category_id'] ?? 'electronics').toString(),
        title: (map['title'] ?? '').toString(),
        maxPriceTjs: (map['max_price_tjs'] as num?)?.toInt() ?? 0,
        city: (map['city'] ?? 'Dushanbe').toString(),
        createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ?? DateTime.now(),
      );
}

class SellerReview {
  final String id;
  final String sellerName;
  final String reviewerName;
  final int rating;
  final String comment;
  final DateTime createdAt;

  const SellerReview({
    required this.id,
    required this.sellerName,
    required this.reviewerName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });
}

class SavedSearch {
  final String id;
  final String query;
  final String categoryId;
  final String city;
  final bool notifyEnabled;

  const SavedSearch({
    required this.id,
    required this.query,
    required this.categoryId,
    required this.city,
    this.notifyEnabled = true,
  });
}
