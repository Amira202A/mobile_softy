import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Course model matching Firestore 'courses' collection
class Course extends Equatable {
  final String id;
  final String title;
  final String description;
  final String category;
  final String level;
  final String type; // "free" | "paid"
  final double price;
  final String? thumbnailUrl;
  final String? previewVideoUrl;
  final String status; // "draft" | "pending" | "published"
  final String teacherId;
  final String teacherName;
  final List<String> tags;
  final double ratingAvg;
  final int ratingCount;
  final int enrollmentCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Course({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.level,
    required this.type,
    required this.price,
    this.thumbnailUrl,
    this.previewVideoUrl,
    required this.status,
    required this.teacherId,
    required this.teacherName,
    this.tags = const [],
    this.ratingAvg = 0.0,
    this.ratingCount = 0,
    this.enrollmentCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isFree => type == 'free';
  bool get isPaid => type == 'paid';
  bool get isPublished => status == 'published';
  bool get isDraft => status == 'draft';
  bool get isPending => status == 'pending';

  String get priceDisplay {
    if (isFree) return 'Free';
    return '\$${price.toStringAsFixed(2)}';
  }

  factory Course.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Course(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      level: data['level'] ?? '',
      type: data['type'] ?? 'free',
      price: (data['price'] ?? 0).toDouble(),
      thumbnailUrl: data['thumbnailUrl'],
      previewVideoUrl: data['previewVideoUrl'],
      status: data['status'] ?? 'draft',
      teacherId: data['teacherId'] ?? '',
      teacherName: data['teacherName'] ?? '',
      tags: List<String>.from(data['tags'] ?? []),
      ratingAvg: (data['ratingAvg'] ?? 0).toDouble(),
      ratingCount: data['ratingCount'] ?? 0,
      enrollmentCount: data['enrollmentCount'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'level': level,
      'type': type,
      'price': price,
      if (thumbnailUrl != null) 'thumbnailUrl': thumbnailUrl,
      if (previewVideoUrl != null) 'previewVideoUrl': previewVideoUrl,
      'status': status,
      'teacherId': teacherId,
      'teacherName': teacherName,
      'tags': tags,
      'ratingAvg': ratingAvg,
      'ratingCount': ratingCount,
      'enrollmentCount': enrollmentCount,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Course copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? level,
    String? type,
    double? price,
    String? thumbnailUrl,
    String? previewVideoUrl,
    String? status,
    String? teacherId,
    String? teacherName,
    List<String>? tags,
    double? ratingAvg,
    int? ratingCount,
    int? enrollmentCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Course(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      level: level ?? this.level,
      type: type ?? this.type,
      price: price ?? this.price,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      previewVideoUrl: previewVideoUrl ?? this.previewVideoUrl,
      status: status ?? this.status,
      teacherId: teacherId ?? this.teacherId,
      teacherName: teacherName ?? this.teacherName,
      tags: tags ?? this.tags,
      ratingAvg: ratingAvg ?? this.ratingAvg,
      ratingCount: ratingCount ?? this.ratingCount,
      enrollmentCount: enrollmentCount ?? this.enrollmentCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        category,
        level,
        type,
        price,
        thumbnailUrl,
        previewVideoUrl,
        status,
        teacherId,
        teacherName,
        tags,
        ratingAvg,
        ratingCount,
        enrollmentCount,
        createdAt,
        updatedAt,
      ];
}
