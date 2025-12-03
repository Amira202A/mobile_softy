import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// User model matching Firestore 'users' collection
class UserProfile extends Equatable {
  final String id;
  final String role; // "student" | "teacher" | "admin"
  final String name;
  final String email;
  final String? avatarUrl;
  final String? provider;
  final DateTime createdAt;
  final bool blocked;

  const UserProfile({
    required this.id,
    required this.role,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.provider,
    required this.createdAt,
    this.blocked = false,
  });

  bool get isStudent => role == 'student';
  bool get isTeacher => role == 'teacher';
  bool get isAdmin => role == 'admin';

  factory UserProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserProfile(
      id: doc.id,
      role: data['role'] ?? 'student',
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      avatarUrl: data['avatarUrl'],
      provider: data['provider'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      blocked: data['blocked'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'role': role,
      'name': name,
      'email': email,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      if (provider != null) 'provider': provider,
      'createdAt': Timestamp.fromDate(createdAt),
      'blocked': blocked,
    };
  }

  UserProfile copyWith({
    String? id,
    String? role,
    String? name,
    String? email,
    String? avatarUrl,
    String? provider,
    DateTime? createdAt,
    bool? blocked,
  }) {
    return UserProfile(
      id: id ?? this.id,
      role: role ?? this.role,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      provider: provider ?? this.provider,
      createdAt: createdAt ?? this.createdAt,
      blocked: blocked ?? this.blocked,
    );
  }

  @override
  List<Object?> get props =>
      [id, role, name, email, avatarUrl, provider, createdAt, blocked];
}
