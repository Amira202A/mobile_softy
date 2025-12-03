import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Promotion model matching Firestore 'promotions' collection
class Promotion extends Equatable {
  final String id;
  final String name;
  final String? code;
  final String type; // "percent" | "fixed" | "free"
  final double value; // Used when type is percent or fixed
  final dynamic appliesTo; // "all" | List<String> courseIds
  final int? usageLimit;
  final bool active;
  final DateTime? startsAt;
  final DateTime? endsAt;

  const Promotion({
    required this.id,
    required this.name,
    this.code,
    required this.type,
    this.value = 0,
    this.appliesTo = 'all',
    this.usageLimit,
    this.active = true,
    this.startsAt,
    this.endsAt,
  });

  bool get isPercent => type == 'percent';
  bool get isFixed => type == 'fixed';
  bool get isFree => type == 'free';

  /// Check if promotion is currently valid
  bool get isValid {
    if (!active) return false;
    final now = DateTime.now();
    if (startsAt != null && now.isBefore(startsAt!)) return false;
    if (endsAt != null && now.isAfter(endsAt!)) return false;
    return true;
  }

  /// Check if promotion applies to a specific course
  bool appliesToCourse(String courseId) {
    if (appliesTo == 'all') return true;
    if (appliesTo is List) {
      return (appliesTo as List).contains(courseId);
    }
    return false;
  }

  /// Calculate discounted price
  double calculateDiscountedPrice(double originalPrice) {
    if (!isValid) return originalPrice;

    switch (type) {
      case 'percent':
        return originalPrice * (1 - value / 100);
      case 'fixed':
        return (originalPrice - value).clamp(0, originalPrice);
      case 'free':
        return 0;
      default:
        return originalPrice;
    }
  }

  factory Promotion.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Promotion(
      id: doc.id,
      name: data['name'] ?? '',
      code: data['code'],
      type: data['type'] ?? 'percent',
      value: (data['value'] ?? 0).toDouble(),
      appliesTo: data['appliesTo'] ?? 'all',
      usageLimit: data['usageLimit'],
      active: data['active'] ?? true,
      startsAt: (data['startsAt'] as Timestamp?)?.toDate(),
      endsAt: (data['endsAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      if (code != null) 'code': code,
      'type': type,
      'value': value,
      'appliesTo': appliesTo,
      if (usageLimit != null) 'usageLimit': usageLimit,
      'active': active,
      if (startsAt != null) 'startsAt': Timestamp.fromDate(startsAt!),
      if (endsAt != null) 'endsAt': Timestamp.fromDate(endsAt!),
    };
  }

  Promotion copyWith({
    String? id,
    String? name,
    String? code,
    String? type,
    double? value,
    dynamic appliesTo,
    int? usageLimit,
    bool? active,
    DateTime? startsAt,
    DateTime? endsAt,
  }) {
    return Promotion(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      type: type ?? this.type,
      value: value ?? this.value,
      appliesTo: appliesTo ?? this.appliesTo,
      usageLimit: usageLimit ?? this.usageLimit,
      active: active ?? this.active,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt ?? this.endsAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        code,
        type,
        value,
        appliesTo,
        usageLimit,
        active,
        startsAt,
        endsAt,
      ];
}
