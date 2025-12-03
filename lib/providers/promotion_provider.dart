import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/repositories.dart';
import '../domain/models/models.dart';

/// Promotion repository provider
final promotionRepositoryProvider = Provider<PromotionRepository>((ref) {
  return PromotionRepository();
});

/// Active promotions provider
final activePromotionsProvider = FutureProvider<List<Promotion>>((ref) async {
  final repo = ref.read(promotionRepositoryProvider);
  return repo.getActivePromotions();
});

/// Promotions for a course provider
final coursePromotionsProvider = FutureProvider.family<List<Promotion>, String>((ref, courseId) async {
  final repo = ref.read(promotionRepositoryProvider);
  return repo.getPromotionsForCourse(courseId);
});

/// Promo code state
class PromoCodeState {
  final String code;
  final bool isValidating;
  final Promotion? appliedPromotion;
  final String? error;
  final double? discountedPrice;

  const PromoCodeState({
    this.code = '',
    this.isValidating = false,
    this.appliedPromotion,
    this.error,
    this.discountedPrice,
  });

  PromoCodeState copyWith({
    String? code,
    bool? isValidating,
    Promotion? appliedPromotion,
    String? error,
    double? discountedPrice,
  }) {
    return PromoCodeState(
      code: code ?? this.code,
      isValidating: isValidating ?? this.isValidating,
      appliedPromotion: appliedPromotion,
      error: error,
      discountedPrice: discountedPrice ?? this.discountedPrice,
    );
  }

  bool get hasDiscount => appliedPromotion != null && error == null;
  
  String get discountDisplay {
    if (appliedPromotion == null) return '';
    switch (appliedPromotion!.type) {
      case 'percent':
        return '${appliedPromotion!.value.toInt()}% off';
      case 'fixed':
        return '\$${appliedPromotion!.value.toStringAsFixed(2)} off';
      case 'free':
        return 'Free!';
      default:
        return '';
    }
  }
}

/// Promo code notifier
class PromoCodeNotifier extends StateNotifier<PromoCodeState> {
  final PromotionRepository _repo;

  PromoCodeNotifier(this._repo) : super(const PromoCodeState());

  void updateCode(String code) {
    state = state.copyWith(
      code: code,
      appliedPromotion: null,
      error: null,
      discountedPrice: null,
    );
  }

  Future<void> applyCode({
    required double originalPrice,
    required String courseId,
  }) async {
    if (state.code.isEmpty) {
      state = state.copyWith(error: 'Please enter a promo code');
      return;
    }

    state = state.copyWith(isValidating: true, error: null);

    final result = await _repo.applyPromoCode(
      code: state.code,
      originalPrice: originalPrice,
      courseId: courseId,
    );

    state = PromoCodeState(
      code: state.code,
      isValidating: false,
      appliedPromotion: result.appliedPromo,
      error: result.error,
      discountedPrice: result.appliedPromo != null ? result.discountedPrice : null,
    );
  }

  void clear() {
    state = const PromoCodeState();
  }
}

/// Promo code notifier provider
final promoCodeNotifierProvider = StateNotifierProvider<PromoCodeNotifier, PromoCodeState>((ref) {
  final repo = ref.read(promotionRepositoryProvider);
  return PromoCodeNotifier(repo);
});
