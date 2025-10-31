// models/property.dart

class PropertiesList {
  final String id;
  final String name;
  final String imageUrl;
  final String city;
  final String state;
  final int starRating;
  final double rating;
  final int reviewCount;
  final String displayPrice;
  final bool freeCancellation;

  PropertiesList({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.city,
    required this.state,
    required this.starRating,
    required this.rating,
    required this.reviewCount,
    required this.displayPrice,
    required this.freeCancellation,
  });

  factory PropertiesList.fromJson(Map<String, dynamic> json) {
    return PropertiesList._fromMap(json);
  }

  factory PropertiesList.fromSearchResult(Map<String, dynamic> json) {
    return PropertiesList._fromMap(json);
  }

  factory PropertiesList._fromMap(Map<String, dynamic> json) {
    // Image URL
    final imageUrl = _safeString(json, 'propertyImage') ?? '';

    // Price - use staticPrice.displayAmount (this is the actual discounted price)
    final staticPrice = json['staticPrice'] as Map<String, dynamic>?;
    final displayPrice = _safeString(staticPrice, 'displayAmount') ?? '₹0';

    // Free Cancellation
    final policies =
        json['propertyPoliciesAndAmmenities'] as Map<String, dynamic>?;
    final policyData = policies?['data'] as Map<String, dynamic>?;
    final freeCancellation = policyData?['freeCancellation'] == true;

    // Google Review
    final googleReview = json['googleReview'] as Map<String, dynamic>?;
    final reviewData = googleReview?['data'] as Map<String, dynamic>?;
    final rating = _safeDouble(reviewData, 'overallRating') ?? 0.0;
    final reviewCount = _safeInt(reviewData, 'totalUserRating') ?? 0;

    // Star Rating
    final starRatingRaw = json['propertyStar'];
    int starRating = 0;
    if (starRatingRaw is int) {
      starRating = starRatingRaw;
    } else if (starRatingRaw is String) {
      starRating = int.tryParse(starRatingRaw) ?? 0;
    }

    return PropertiesList(
      id: _safeString(json, 'propertyCode') ?? '',
      name: _safeString(json, 'propertyName') ?? 'Unknown Hotel',
      imageUrl: imageUrl,
      city: _safeString(json, ['propertyAddress', 'city']) ?? '',
      state: _safeString(json, ['propertyAddress', 'state']) ?? '',
      starRating: starRating,
      rating: rating,
      reviewCount: reviewCount,
      displayPrice: displayPrice,
      freeCancellation: freeCancellation,
    );
  }

  // Helper: Safe string access (supports nested keys via list)
  static String? _safeString(Map? map, dynamic keyPath) {
    if (map == null) return null;
    if (keyPath is List) {
      dynamic current = map;
      for (final key in keyPath) {
        if (current is Map && current.containsKey(key)) {
          current = current[key];
        } else {
          return null;
        }
      }
      return current?.toString();
    } else {
      return map[keyPath]?.toString();
    }
  }

  // Helper: Safe double
  static double? _safeDouble(Map? map, String key) {
    if (map == null) return null;
    final value = map[key];
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  // Helper: Safe int
  static int? _safeInt(Map? map, String key) {
    if (map == null) return null;
    final value = map[key];
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }
}
