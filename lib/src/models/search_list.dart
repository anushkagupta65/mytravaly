// ──────────────────────────────────────────────────────────────
//  search_result.dart
// ──────────────────────────────────────────────────────────────
class SearchResult {
  final String propertyCode;
  final String propertyName;
  final String imageUrl;
  final int propertyStar;
  final String roomName;
  final double price;
  final double? rating;
  final int? totalReviews;
  final String address;
  final bool freeCancellation;
  final bool freeWifi;

  // Address parts
  late final String street;
  late final String city;
  late final String state;

  SearchResult({
    required this.propertyCode,
    required this.propertyName,
    required this.imageUrl,
    required this.propertyStar,
    required this.roomName,
    required this.price,
    this.rating,
    this.totalReviews,
    required this.address,
    required this.freeCancellation,
    required this.freeWifi,
    required Map<String, dynamic> addressJson,
  }) {
    // Parse address
    street = addressJson['street'] ?? '';
    city = addressJson['city'] ?? '';
    state = addressJson['state'] ?? '';
  }

  // ──────────────────────── GETTERS FOR UI ────────────────────────
  String get name => propertyName;
  String get displayPrice => '${price.toInt()}';
  int get reviewCount => totalReviews ?? 0;
  // ──────────────────────────────────────────────────────────────

  factory SearchResult.fromSearchResult(Map<String, dynamic> json) {
    final dealPrice = json['availableDeals'][0]['price']['amount'] as num;
    final policies = json['propertyPoliciesAndAmmenities']['data'];
    final addr = json['propertyAddress'];

    return SearchResult(
      propertyCode: json['propertyCode'] as String,
      propertyName: json['propertyName'] as String,
      imageUrl: json['propertyImage']['fullUrl'] as String,
      propertyStar: json['propertyStar'] as int,
      roomName: json['roomName'] as String,
      price: dealPrice.toDouble(),
      rating:
          json['googleReview']['reviewPresent'] == true
              ? (json['googleReview']['data']['overallRating'] as num)
                  .toDouble()
              : null,
      totalReviews:
          json['googleReview']['reviewPresent'] == true
              ? json['googleReview']['data']['totalUserRating'] as int
              : null,
      address: '${addr['street']}, ${addr['city']}',
      freeCancellation: policies['freeCancellation'] == true,
      freeWifi: policies['freeWifi'] == true,
      addressJson: addr,
    );
  }
}
