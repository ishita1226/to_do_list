import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

class AuthRepository {
  final AuthService _authService;

  AuthRepository({AuthService? authService})
      : _authService = authService ?? AuthService();

  Stream<User?> get authStateChanges => _authService.authStateChanges;

  User? get currentUser => _authService.currentUser;

  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) =>
      _authService.signUpWithEmail(
        email: email,
        password: password,
        displayName: displayName,
      );

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) =>
      _authService.signInWithEmail(email: email, password: password);



  Future<void> signOut() => _authService.signOut();

  Future<void> sendPasswordResetEmail(String email) =>
      _authService.sendPasswordResetEmail(email);
}
