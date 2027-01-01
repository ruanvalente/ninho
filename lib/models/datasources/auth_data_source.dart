import 'package:google_sign_in/google_sign_in.dart';

import '../repositories/auth_repository.dart';

/// Fronteira entre o domínio e o SDK de autenticação.
abstract class AuthDataSource {
  bool get isSignedIn;
  String? get currentDisplayName;

  Future<AuthOutcome> signIn({required String email, required String password});

  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
    String? displayName,
  });

  Future<AuthOutcome> signInWithGoogle();

  Future<bool> sendPasswordResetEmail(String email);

  /// Exclui a conta remota. O padrão é indisponível; implementações reais
  /// sobrescrevem.
  Future<DeleteAccountOutcome> deleteAccount() async =>
      DeleteAccountOutcome.unavailable;

  Future<void> signOut();
}

/// Converte códigos do Firebase em estados de domínio, sem vazá-los para a UI.
AuthOutcome signInOutcomeForFirebaseCode(String code) {
  switch (code) {
    case 'invalid-credential':
    case 'user-not-found':
    case 'wrong-password':
      return AuthOutcome.invalidCredentials;
    default:
      return AuthOutcome.unavailable;
  }
}

SignUpOutcome signUpOutcomeForFirebaseCode(String code) {
  switch (code) {
    case 'email-already-in-use':
      return SignUpOutcome.emailAlreadyInUse;
    case 'weak-password':
      return SignUpOutcome.weakPassword;
    default:
      return SignUpOutcome.unavailable;
  }
}

AuthOutcome googleSignInOutcome(GoogleSignInException exception) {
  return exception.code == GoogleSignInExceptionCode.canceled
      ? AuthOutcome.cancelled
      : AuthOutcome.unavailable;
}
