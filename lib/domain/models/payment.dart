import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Payment model matching Firestore 'payments' collection
class Payment extends Equatable {
  final String id;
  final String userId;
  final List<PaymentItem> items;
  final double amount;
  final String currency;
  final String status; // "success" | "failed" | "pending"
  final DateTime createdAt;

  const Payment({
    required this.id,
    required this.userId,
    required this.items,
    required this.amount,
    this.currency = 'USD',
    required this.status,
    required this.createdAt,
  });

  bool get isSuccess => status == 'success';
  bool get isFailed => status == 'failed';
  bool get isPending => status == 'pending';

  /// Get all course IDs from this payment
  List<String> get courseIds => items.map((item) => item.courseId).toList();

  factory Payment.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Payment(
      id: doc.id,
      userId: data['userId'] ?? '',
      items: (data['items'] as List<dynamic>?)
              ?.map((item) => PaymentItem.fromMap(item as Map<String, dynamic>))
              .toList() ??
          [],
      amount: (data['amount'] ?? 0).toDouble(),
      currency: data['currency'] ?? 'USD',
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'items': items.map((item) => item.toMap()).toList(),
      'amount': amount,
      'currency': currency,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Payment copyWith({
    String? id,
    String? userId,
    List<PaymentItem>? items,
    double? amount,
    String? currency,
    String? status,
    DateTime? createdAt,
  }) {
    return Payment(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      items: items ?? this.items,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props =>
      [id, userId, items, amount, currency, status, createdAt];
}

/// Individual item in a payment
class PaymentItem extends Equatable {
  final String courseId;
  final double price;

  const PaymentItem({
    required this.courseId,
    required this.price,
  });

  factory PaymentItem.fromMap(Map<String, dynamic> map) {
    return PaymentItem(
      courseId: map['courseId'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'courseId': courseId,
      'price': price,
    };
  }

  @override
  List<Object?> get props => [courseId, price];
}
