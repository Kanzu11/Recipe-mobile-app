import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';

/// Service handling Firebase Authentication operations.
/// Includes fallback support if Firebase project is not yet configured.
class AuthService {
  final FirebaseAuth? _auth;
  final bool isConfigured;

  AuthService({FirebaseAuth? auth, this.isConfigured = true})
      : _auth = auth ?? (isConfigured ? FirebaseAuth.instance : null);

  /// Current Firebase user (null if not logged in or Firebase not configured).
  User? get currentUser => _auth?.currentUser;

  /// Stream of authentication state changes.
  Stream<User?> get authStateChanges {
    if (_auth == null) {
      return Stream.value(null);
    }
    return _auth.authStateChanges();
  }

  /// Sign up with Email and Password
  Future<UserCredential> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    if (_auth == null) {
      throw FirebaseAuthException(
        code: 'firebase-not-configured',
        message: 'Firebase is not initialized yet. Follow the setup guide to link your Firebase project.',
      );
    }

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (displayName != null && displayName.trim().isNotEmpty) {
        await credential.user?.updateDisplayName(displayName.trim());
        await credential.user?.reload();
      }

      return credential;
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      throw FirebaseAuthException(
        code: 'unknown-error',
        message: e.toString(),
      );
    }
  }

  /// Sign in with Email and Password
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    if (_auth == null) {
      throw FirebaseAuthException(
        code: 'firebase-not-configured',
        message: 'Firebase is not initialized yet. Follow the setup guide to link your Firebase project.',
      );
    }

    try {
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      throw FirebaseAuthException(
        code: 'unknown-error',
        message: e.toString(),
      );
    }
  }

  /// Send password reset link to user email
  Future<void> sendPasswordResetEmail(String email) async {
    if (_auth == null) {
      throw FirebaseAuthException(
        code: 'firebase-not-configured',
        message: 'Firebase is not initialized yet. Follow the setup guide to link your Firebase project.',
      );
    }

    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException {
      rethrow;
    }
  }

  /// Sign out current user
  Future<void> signOut() async {
    if (_auth != null) {
      await _auth.signOut();
    }
  }

  /// Converts common Firebase Auth error codes into friendly user messages.
  static String getHumanReadableError(String code, [String? fallback]) {
    switch (code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled. Contact support.';
      case 'user-not-found':
        return 'No account found with this email. Please check or register.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect password or email. Please check and try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled in Firebase Console.';
      case 'weak-password':
        return 'Password is too weak. Please use at least 6 characters.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again after a few minutes.';
      case 'network-request-failed':
        return 'Network connection issue. Please check your internet.';
      case 'firebase-not-configured':
        return fallback ?? 'Firebase is not configured yet.';
      default:
        return fallback ?? 'Authentication failed ($code).';
    }
  }
}
