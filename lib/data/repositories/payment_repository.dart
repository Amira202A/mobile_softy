import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/models.dart';

/// Repository for Payment operations
/// Payments are read-only from app; writes happen via Cloud Functions/checkout
class PaymentRepository {
  final FirebaseFirestore _firestore;

  PaymentRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _paymentsRef =>
      _firestore.collection('payments');

  /// Get successful payments for a user (to determine enrolled courses)
  Future<List<Payment>> getSuccessfulPayments(String userId) async {
    final snapshot = await _paymentsRef
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: 'success')
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs.map((doc) => Payment.fromFirestore(doc)).toList();
  }

  /// Get enrolled course IDs for a user
  Future<List<String>> getEnrolledCourseIds(String userId) async {
    final payments = await getSuccessfulPayments(userId);
    final courseIds = <String>{};
    for (final payment in payments) {
      courseIds.addAll(payment.courseIds);
    }
    return courseIds.toList();
  }

  /// Check if user is enrolled in a specific course
  Future<bool> isEnrolled(String userId, String courseId) async {
    final enrolledCourseIds = await getEnrolledCourseIds(userId);
    return enrolledCourseIds.contains(courseId);
  }

  /// Get all payments for a user
  Future<List<Payment>> getPaymentsForUser(String userId) async {
    final snapshot = await _paymentsRef
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs.map((doc) => Payment.fromFirestore(doc)).toList();
  }

  /// Stream payments for a user
  Stream<List<Payment>> streamPaymentsForUser(String userId) {
    return _paymentsRef
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Payment.fromFirestore(doc)).toList());
  }

  /// Stream enrolled course IDs for a user
  Stream<List<String>> streamEnrolledCourseIds(String userId) {
    return streamPaymentsForUser(userId).map((payments) {
      final courseIds = <String>{};
      for (final payment in payments) {
        if (payment.isSuccess) {
          courseIds.addAll(payment.courseIds);
        }
      }
      return courseIds.toList();
    });
  }
}
