import 'dart:developer' as dev;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/academy_models.dart';

class AuthResult {
  const AuthResult._({this.errorMessage, this.cancelled = false});

  const AuthResult.success() : this._();
  const AuthResult.cancelled() : this._(cancelled: true);
  const AuthResult.error(String message) : this._(errorMessage: message);

  final String? errorMessage;
  final bool cancelled;
  bool get isSuccess => errorMessage == null && !cancelled;
}

/// Cross-platform Firebase Auth + Google Sign-In (google_sign_in v7 API) service
/// supporting both iOS and Android as well as username/password accounts.
class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;
  bool _googleInitialized = false;

  FirebaseAuth get auth => _auth;
  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> _ensureGoogleInitialized({String? serverClientId}) async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: serverClientId,
    );
    _googleInitialized = true;
  }

  Future<bool> attemptAutoSignIn() async {
    if (_auth.currentUser != null) return true;
    try {
      await _ensureGoogleInitialized();
      final future = GoogleSignIn.instance.attemptLightweightAuthentication();
      if (future == null) return false;
      final account = await future;
      if (account == null) return false;
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) return false;
      await _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
      return true;
    } catch (e) {
      dev.log('Lightweight Google Sign-In skipped: $e', name: 'Auth');
      return false;
    }
  }

  Future<AuthResult> signInWithGoogle({String? serverClientId}) async {
    try {
      await _ensureGoogleInitialized(serverClientId: serverClientId);
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        return const AuthResult.error(
          'Google Sign-In did not return an ID token. Check your Firebase iOS/Android client configuration.',
        );
      }
      await _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
      return const AuthResult.success();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const AuthResult.cancelled();
      }
      dev.log('Google Sign-In error: ${e.code} ${e.description}', name: 'Auth');
      return AuthResult.error(
        e.description ?? 'Google Sign-In failed. Please try again.',
      );
    } on FirebaseAuthException catch (e) {
      return AuthResult.error(
        e.message ?? 'Firebase authentication failed. Please try again.',
      );
    } catch (e) {
      dev.log('Google Sign-In unexpected error: $e', name: 'Auth');
      return AuthResult.error('Sign in failed: $e');
    }
  }

  Future<AuthResult> signInWithUsernamePassword({
    required String username,
    required String password,
  }) async {
    final cleanUser = AcademyFormat.normalizeUsername(username);
    if (!AcademyFormat.isValidUsername(cleanUser)) {
      return const AuthResult.error(
        'Enter a valid username (3–24 characters: letters, numbers, dot, underscore, or hyphen).',
      );
    }
    if (password.length < 6) {
      return const AuthResult.error('Password must be at least 6 characters.');
    }
    final mappedEmail = AcademyFormat.usernameToAuthEmail(cleanUser);
    try {
      await _auth.signInWithEmailAndPassword(
        email: mappedEmail,
        password: password,
      );
      return const AuthResult.success();
    } on FirebaseAuthException catch (e) {
      return AuthResult.error(_formatPasswordAuthError(e, isRegister: false));
    } catch (e) {
      return AuthResult.error(_formatGenericError(e));
    }
  }

  Future<AuthResult> registerWithUsernamePassword({
    required String username,
    required String password,
    required String confirmPassword,
  }) async {
    final cleanUser = AcademyFormat.normalizeUsername(username);
    if (!AcademyFormat.isValidUsername(cleanUser)) {
      return const AuthResult.error(
        'Username must be 3–24 characters using only letters, numbers, dot, underscore, or hyphen.',
      );
    }
    if (password.length < 6) {
      return const AuthResult.error('Password must be at least 6 characters.');
    }
    if (password != confirmPassword) {
      return const AuthResult.error('Passwords do not match.');
    }
    final mappedEmail = AcademyFormat.usernameToAuthEmail(cleanUser);
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: mappedEmail,
        password: password,
      );
      try {
        await cred.user?.updateDisplayName(cleanUser);
      } catch (_) {
        // Non-fatal: full name is collected on onboarding screen.
      }
      return const AuthResult.success();
    } on FirebaseAuthException catch (e) {
      return AuthResult.error(_formatPasswordAuthError(e, isRegister: true));
    } catch (e) {
      return AuthResult.error(_formatGenericError(e));
    }
  }

  Future<void> signOut() async {
    try {
      if (_googleInitialized) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (e) {
      dev.log('Google signOut warning: $e', name: 'Auth');
    } finally {
      await _auth.signOut();
    }
  }

  static String _formatPasswordAuthError(
    FirebaseAuthException error, {
    required bool isRegister,
  }) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'That username is already taken. Please sign in or pick another username.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'user-not-found':
        return 'No account found with that username. Switch to Create Account to register.';
      case 'invalid-email':
        return isRegister
            ? 'Please enter a valid username (letters, numbers, ., _, -).'
            : 'Incorrect username or password.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect username or password.';
      case 'operation-not-allowed':
        return 'Username/password login is disabled in Firebase Console. Please enable Email/Password.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return _formatGenericError(error);
    }
  }

  static String _formatGenericError(Object error) {
    final msg = error.toString();
    if (msg.toUpperCase().contains('CONFIGURATION_NOT_FOUND') ||
        msg.toUpperCase().contains('OPERATION_NOT_ALLOWED')) {
      return 'Username/password login is not enabled in Firebase Console yet.';
    }
    return error is FirebaseAuthException
        ? (error.message ?? 'Authentication failed. Please try again.')
        : 'Authentication failed. Please try again.';
  }
}
