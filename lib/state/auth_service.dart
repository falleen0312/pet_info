import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart'
    show FirebaseAuth, FirebaseAuthException, User;
import 'package:material_ui/material_ui.dart';

import 'app_state.dart';

class AuthResult {
  const AuthResult.ok() : error = null;
  const AuthResult.fail(this.error);
  final String? error;
  bool get ok => error == null;
}

/// Accounts are handled by Firebase Authentication (email + password).
/// Firebase keeps the user signed in between app launches by itself.
///
/// Public API is unchanged from the old local version:
/// init(), register(), login(), logout(), isLoggedIn.
class AuthService extends ChangeNotifier {
  AuthService._();
  static final AuthService instance = AuthService._();

  FirebaseAuth get _auth => FirebaseAuth.instance;

  StreamSubscription<User?>? _sub;
  String? _uid; // uid we last handled (null = signed out)
  bool _loggedIn = false;
  bool _registering = false;

  bool get isLoggedIn => _loggedIn;

  /// Call once in main(), AFTER Firebase.initializeApp() and BEFORE runApp().
  /// Restores the previous session (if any) and starts watching sign-in changes.
  Future<void> init() async {
    try {
      await _handleUser(await _auth.authStateChanges().first);
    } catch (e) {
      debugPrint('AuthService.init failed: $e');
    }
    _sub ??= _auth.authStateChanges().listen(_handleUser);
  }

  /// Single place that reacts to "someone signed in" / "signed out".
  Future<void> _handleUser(User? user) async {
    if (_registering) return; // register() finishes the job itself
    if (user?.uid == _uid) return; // nothing changed
    _uid = user?.uid;
    if (user == null) {
      AppState.instance.unload();
      _loggedIn = false;
    } else {
      await AppState.instance.start(user);
      _loggedIn = true;
    }
    notifyListeners(); // AuthGate swaps Login <-> app
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _registering = true;
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password);
      // The name lives in the Firebase user profile (displayName).
      await cred.user!.updateDisplayName(name.trim());
      await cred.user!.reload();
      _registering = false;
      await _handleUser(_auth.currentUser);
      return const AuthResult.ok();
    } on FirebaseAuthException catch (e) {
      return AuthResult.fail(_message(e));
    } catch (_) {
      return const AuthResult.fail('Something went wrong. Please try again.');
    } finally {
      _registering = false;
    }
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
          email: email.trim(), password: password);
      await _handleUser(cred.user);
      return const AuthResult.ok();
    } on FirebaseAuthException catch (e) {
      return AuthResult.fail(_message(e));
    } catch (_) {
      return const AuthResult.fail('Something went wrong. Please try again.');
    }
  }

  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      debugPrint('Sign out failed: $e');
    }
    await _handleUser(null);
  }

  String _message(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'An account with this email already exists. Try logging in.';
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'weak-password':
        return 'That password is too weak. Try a longer one.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email or password is incorrect.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'No internet connection. Check your network and try again.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
