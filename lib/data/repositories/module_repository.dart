import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/models.dart';

/// Repository for Module operations
class ModuleRepository {
  final FirebaseFirestore _firestore;

  ModuleRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _modulesRef =>
      _firestore.collection('modules');

  /// Get modules for a course, ordered by 'order' field
  /// Uses composite index: (courseId asc, order asc)
  /// Falls back to client-side sorting if index missing
  Future<List<Module>> getModulesForCourse(String courseId) async {
    try {
      // Try with composite index first
      final snapshot = await _modulesRef
          .where('courseId', isEqualTo: courseId)
          .orderBy('order', descending: false)
          .get();
      return snapshot.docs.map((doc) => Module.fromFirestore(doc)).toList();
    } catch (e) {
      // Fallback: fetch without orderBy and sort client-side
      final snapshot =
          await _modulesRef.where('courseId', isEqualTo: courseId).get();
      final modules =
          snapshot.docs.map((doc) => Module.fromFirestore(doc)).toList();
      modules.sort((a, b) => a.order.compareTo(b.order));
      return modules;
    }
  }

  /// Get a single module by ID
  Future<Module?> getModuleById(String moduleId) async {
    final doc = await _modulesRef.doc(moduleId).get();
    if (!doc.exists) return null;
    return Module.fromFirestore(doc);
  }

  /// Stream modules for a course
  Stream<List<Module>> streamModulesForCourse(String courseId) {
    return _modulesRef
        .where('courseId', isEqualTo: courseId)
        .orderBy('order', descending: false)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Module.fromFirestore(doc)).toList());
  }
}
