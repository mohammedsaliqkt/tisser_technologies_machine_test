import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login(String email, String password);
  Future<UserModel> register(String email, String password, String name);
  Future<void> logout();
  Future<UserModel?> getCurrentUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth firebaseAuth;

  AuthRemoteDataSourceImpl(this.firebaseAuth);

  @override
  Future<UserModel> login(String email, String password) async {
    AppLogger.network('Firebase Auth: Attempting login for $email');

    try {
      final credential = await firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        AppLogger.error('Firebase Auth: Login failed - User not found');
        throw AuthException('Login failed: User not found');
      }

      AppLogger.auth('Firebase Auth: Login successful for ${user.email}');
      return UserModel(
        id: user.uid,
        email:
            user.email ?? email, // Use provided email if Firebase email is null
        name: user.displayName ?? (user.email ?? email).split('@')[0],
        photoUrl: user.photoURL,
        createdAt: user.metadata.creationTime ?? DateTime.now(),
      );
    } on FirebaseAuthException catch (e) {
      AppLogger.error(
        'Firebase Auth Exception during login: ${e.code} - ${e.message}',
      );
      switch (e.code) {
        case 'user-not-found':
          throw AuthException('No user found for that email.');
        case 'wrong-password':
        case 'invalid-credential':
          throw AuthException('Invalid email or password.');
        case 'invalid-email':
          throw AuthException('Invalid email address.');
        case 'user-disabled':
          throw AuthException('User account has been disabled.');
        case 'too-many-requests':
          throw AuthException(
            'Too many failed attempts. Please try again later.',
          );
        default:
          throw AuthException('Login failed: ${e.message}');
      }
    } catch (e) {
      AppLogger.error('Unexpected error during login: $e');
      // Handle potential type casting errors from Firebase Auth plugin
      if (e.toString().contains('PigeonUserDetails') ||
          e.toString().contains('type cast')) {
        AppLogger.warning(
          'Firebase Auth plugin compatibility issue detected, attempting fallback',
        );
        throw AuthException(
          'Authentication service temporarily unavailable. Please try again.',
        );
      }
      throw ServerException('Login failed: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> register(String email, String password, String name) async {
    AppLogger.network('Firebase Auth: Attempting registration for $email');

    try {
      final credential = await firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        AppLogger.error(
          'Firebase Auth: Registration failed - User not created',
        );
        throw AuthException('Registration failed: User not created');
      }

      // Update the user's display name (this might fail but shouldn't prevent registration)
      try {
        await user.updateDisplayName(name);
        await user.reload(); // Reload to get updated user data
        AppLogger.auth('Firebase Auth: Display name updated successfully');
      } catch (e) {
        AppLogger.warning(
          'Firebase Auth: Display name update failed but registration continues: $e',
        );
        // Log but don't fail registration if display name update fails
        // Note: Display name update failure is not critical for registration
      }

      AppLogger.auth('Firebase Auth: Registration successful for $email');
      return UserModel(
        id: user.uid,
        email:
            user.email ?? email, // Use provided email if Firebase email is null
        name:
            name, // Use the provided name regardless of Firebase update success
        photoUrl: user.photoURL,
        createdAt: user.metadata.creationTime ?? DateTime.now(),
      );
    } on FirebaseAuthException catch (e) {
      AppLogger.error(
        'Firebase Auth Exception during registration: ${e.code} - ${e.message}',
      );
      switch (e.code) {
        case 'weak-password':
          throw AuthException('The password provided is too weak.');
        case 'email-already-in-use':
          throw AuthException('The account already exists for that email.');
        case 'invalid-email':
          throw AuthException('Invalid email address.');
        case 'operation-not-allowed':
          throw AuthException('Email/password accounts are not enabled.');
        default:
          throw AuthException('Registration failed: ${e.message}');
      }
    } catch (e) {
      AppLogger.error('Unexpected error during registration: $e');
      // Handle potential type casting errors from Firebase Auth plugin
      if (e.toString().contains('PigeonUserDetails') ||
          e.toString().contains('type cast')) {
        AppLogger.warning(
          'Firebase Auth plugin compatibility issue detected during registration',
        );
        throw AuthException(
          'Registration service temporarily unavailable. Please try again.',
        );
      }
      throw ServerException('Registration failed: ${e.toString()}');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await firebaseAuth.signOut();
    } on FirebaseAuthException catch (e) {
      throw AuthException('Logout failed: ${e.message}');
    } catch (e) {
      throw ServerException('Logout failed: ${e.toString()}');
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) return null;

      final email = user.email ?? 'unknown@email.com';
      return UserModel(
        id: user.uid,
        email: email,
        name: user.displayName ?? email.split('@')[0],
        photoUrl: user.photoURL,
        createdAt: user.metadata.creationTime ?? DateTime.now(),
      );
    } catch (e) {
      throw ServerException('Failed to get current user: ${e.toString()}');
    }
  }
}
