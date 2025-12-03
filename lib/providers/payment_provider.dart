import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/repositories.dart';
import '../domain/models/models.dart';
import 'auth_provider.dart';

/// Payment repository provider
final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepository();
});

/// User payments provider
final userPaymentsProvider = FutureProvider<List<Payment>>((ref) async {
  final authState = ref.watch(authStateProvider);
  
  return authState.when(
    data: (user) async {
      if (user == null) return [];
      final repo = ref.read(paymentRepositoryProvider);
      return repo.getPaymentsForUser(user.uid);
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

/// Stream user payments
final userPaymentsStreamProvider = StreamProvider<List<Payment>>((ref) {
  final authState = ref.watch(authStateProvider);
  
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value([]);
      final repo = ref.read(paymentRepositoryProvider);
      return repo.streamPaymentsForUser(user.uid);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

/// Enrolled course IDs provider
final enrolledCourseIdsProvider = FutureProvider<List<String>>((ref) async {
  final authState = ref.watch(authStateProvider);
  
  return authState.when(
    data: (user) async {
      if (user == null) return [];
      final repo = ref.read(paymentRepositoryProvider);
      return repo.getEnrolledCourseIds(user.uid);
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

/// Stream enrolled course IDs
final enrolledCourseIdsStreamProvider = StreamProvider<List<String>>((ref) {
  final authState = ref.watch(authStateProvider);
  
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value([]);
      final repo = ref.read(paymentRepositoryProvider);
      return repo.streamEnrolledCourseIds(user.uid);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});
