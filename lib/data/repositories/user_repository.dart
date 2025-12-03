import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../../domain/models/models.dart';

/// Repository for User operations
class UserRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final FirebaseStorage _storage;

  UserRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _storage = storage ?? FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection('users');

  /// Get current user profile
  Future<UserProfile?> getCurrentUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return getUserProfile(user.uid);
  }

  /// Get user profile by ID
  Future<UserProfile?> getUserProfile(String userId) async {
    final doc = await _usersRef.doc(userId).get();
    if (!doc.exists) return null;
    return UserProfile.fromFirestore(doc);
  }

  /// Create user profile
  Future<UserProfile> createUserProfile({
    required String uid,
    required String name,
    required String email,
    String? provider,
    String? avatarUrl,
  }) async {
    final profile = UserProfile(
      id: uid,
      role: 'student',
      name: name,
      email: email,
      provider: provider,
      avatarUrl: avatarUrl,
      createdAt: DateTime.now(),
    );

    await _usersRef.doc(uid).set(profile.toFirestore());
    return profile;
  }

  /// Update user profile
  Future<UserProfile> updateUserProfile({
    required String userId,
    String? name,
    String? avatarUrl,
  }) async {
    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name;
    if (avatarUrl != null) updates['avatarUrl'] = avatarUrl;

    await _usersRef.doc(userId).update(updates);
    final updated = await getUserProfile(userId);
    return updated!;
  }

  /// Upload avatar and update profile
  Future<String> uploadAvatar(String userId, File imageFile) async {
    final ref = _storage.ref().child('avatars/$userId.jpg');
    await ref.putFile(imageFile);
    final url = await ref.getDownloadURL();
    await updateUserProfile(userId: userId, avatarUrl: url);
    return url;
  }

  /// Stream current user profile
  Stream<UserProfile?> streamCurrentUserProfile() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value(null);
    return streamUserProfile(user.uid);
  }

  /// Stream user profile
  Stream<UserProfile?> streamUserProfile(String userId) {
    return _usersRef.doc(userId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserProfile.fromFirestore(doc);
    });
  }
}
