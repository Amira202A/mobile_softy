import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../data/repositories/repositories.dart';
import '../domain/models/models.dart';

/// Firebase Auth instance provider
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

/// Auth state stream provider
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

/// User repository provider
final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository();
});

/// Current user profile provider
final currentUserProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) async {
      if (user == null) return null;
      final repo = ref.read(userRepositoryProvider);
      return repo.getUserProfile(user.uid);
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

/// Stream current user profile
final userProfileStreamProvider = StreamProvider<UserProfile?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      final repo = ref.read(userRepositoryProvider);
      return repo.streamUserProfile(user.uid);
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});

/// Check if user is a student
final isStudentProvider = Provider<bool>((ref) {
  final profile = ref.watch(userProfileStreamProvider);
  return profile.when(
    data: (user) => user?.isStudent ?? false,
    loading: () => false,
    error: (_, __) => false,
  );
});

/// Auth Service for authentication actions
class AuthService {
  final FirebaseAuth _auth;
  final UserRepository _userRepo;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  AuthService(this._auth, this._userRepo);

  User? get currentUser => _auth.currentUser;

  /// Sign in with email and password
  Future<UserCredential> signInWithEmail(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// Sign up with email and password
  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Create user profile
    if (credential.user != null) {
      await _userRepo.createUserProfile(
        uid: credential.user!.uid,
        name: name,
        email: email,
        provider: 'email',
      );
    }

    return credential;
  }

  /// Sign in with Google
  Future<UserCredential> signInWithGoogle() async {
    // Trigger the Google Sign-In flow
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

    if (googleUser == null) {
      throw Exception('Google sign-in was cancelled');
    }

    // Obtain the auth details from the request
    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    // Create a new credential
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    // Sign in with the credential
    final userCredential = await _auth.signInWithCredential(credential);

    // Create or update user profile for new users
    if (userCredential.user != null) {
      final existingProfile =
          await _userRepo.getUserProfile(userCredential.user!.uid);
      if (existingProfile == null) {
        // New user - create profile with student role
        await _userRepo.createUserProfile(
          uid: userCredential.user!.uid,
          name: googleUser.displayName ?? 'Student',
          email: googleUser.email,
          provider: 'google',
          avatarUrl: googleUser.photoUrl,
        );
      }
    }

    return userCredential;
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  /// Sign out
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  /// Update display name
  Future<void> updateDisplayName(String name) async {
    await _auth.currentUser?.updateDisplayName(name);
  }
}

/// Auth service provider
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(
    ref.read(firebaseAuthProvider),
    ref.read(userRepositoryProvider),
  );
});
