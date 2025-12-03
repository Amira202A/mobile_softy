import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/repositories.dart';
import '../domain/models/models.dart';

/// Module repository provider
final moduleRepositoryProvider = Provider<ModuleRepository>((ref) {
  return ModuleRepository();
});

/// Modules for a course provider
final modulesProvider = FutureProvider.family<List<Module>, String>((ref, courseId) async {
  final repo = ref.read(moduleRepositoryProvider);
  return repo.getModulesForCourse(courseId);
});

/// Stream modules for a course
final modulesStreamProvider = StreamProvider.family<List<Module>, String>((ref, courseId) {
  final repo = ref.read(moduleRepositoryProvider);
  return repo.streamModulesForCourse(courseId);
});

/// Single module provider
final moduleProvider = FutureProvider.family<Module?, String>((ref, moduleId) async {
  final repo = ref.read(moduleRepositoryProvider);
  return repo.getModuleById(moduleId);
});
