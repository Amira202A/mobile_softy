import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/models.dart';

/// Repository for Promotion operations
class PromotionRepository {
  final FirebaseFirestore _firestore;

  PromotionRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _promotionsRef =>
      _firestore.collection('promotions');

  /// Get active promotions
  Future<List<Promotion>> getActivePromotions() async {
    final snapshot = await _promotionsRef
        .where('active', isEqualTo: true)
        .get();

    // Filter by date windows client-side
    final promotions = snapshot.docs
        .map((doc) => Promotion.fromFirestore(doc))
        .where((promo) => promo.isValid)
        .toList();

    return promotions;
  }

  /// Validate a promo code
  Future<Promotion?> validatePromoCode(String code) async {
    final snapshot = await _promotionsRef
        .where('code', isEqualTo: code.toUpperCase())
        .where('active', isEqualTo: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    final promo = Promotion.fromFirestore(snapshot.docs.first);
    if (!promo.isValid) return null;

    return promo;
  }

  /// Get promotions for a specific course
  Future<List<Promotion>> getPromotionsForCourse(String courseId) async {
    final activePromotions = await getActivePromotions();
    return activePromotions
        .where((promo) => promo.appliesToCourse(courseId))
        .toList();
  }

  /// Apply promo code to a price
  Future<({double discountedPrice, Promotion? appliedPromo, String? error})>
      applyPromoCode({
    required String code,
    required double originalPrice,
    required String courseId,
  }) async {
    final promo = await validatePromoCode(code);

    if (promo == null) {
      return (
        discountedPrice: originalPrice,
        appliedPromo: null,
        error: 'Invalid or expired promo code',
      );
    }

    if (!promo.appliesToCourse(courseId)) {
      return (
        discountedPrice: originalPrice,
        appliedPromo: null,
        error: 'This promo code does not apply to this course',
      );
    }

    final discountedPrice = promo.calculateDiscountedPrice(originalPrice);
    return (
      discountedPrice: discountedPrice,
      appliedPromo: promo,
      error: null,
    );
  }
}
