import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

import '../repositories/auth_repository.dart';
import 'auth_data_source.dart';

/// Implementação real de [AuthDataSource]. Nenhum código do SDK escapa daqui.
class FirebaseAuthDataSource implements AuthDataSource {
  FirebaseAuthDataSource({FirebaseAuth? auth, GoogleSignIn? googleSignIn})
    : _injectedAuth = auth,
      _injectedGoogleSignIn = googleSignIn;

  final FirebaseAuth? _injectedAuth;
  final GoogleSignIn? _injectedGoogleSignIn;
  Future<void>? _googleInitialization;

  FirebaseAuth get _auth => _injectedAuth ?? FirebaseAuth.instance;
  GoogleSignIn get _googleSignIn =>
      _injectedGoogleSignIn ?? GoogleSignIn.instance;

  /// `GoogleSignIn.initialize` deve rodar exatamente uma vez por processo.
  Future<void> _ensureGoogleInitialized() =>
      _googleInitialization ??= _googleSignIn.initialize();

  @override
  bool get isSignedIn => _auth.currentUser != null;

  @override
  String? get currentDisplayName => _auth.currentUser?.displayName;

  String? get currentAccountId => _auth.currentUser?.uid;

  Stream<String?> get accountChanges =>
      _auth.authStateChanges().map((user) => user?.uid);

  @override
  Future<AuthOutcome> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return AuthOutcome.signedIn;
    } on FirebaseAuthException catch (exception) {
      return signInOutcomeForFirebaseCode(exception.code);
    } on Object {
      return AuthOutcome.unavailable;
    }
  }

  @override
  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final name = displayName?.trim();
      if (name != null && name.isNotEmpty) {
        await _updateDisplayName(credential.user, name);
      }
      return SignUpOutcome.created;
    } on FirebaseAuthException catch (exception) {
      return signUpOutcomeForFirebaseCode(exception.code);
    } on Object {
      return SignUpOutcome.unavailable;
    }
  }

  Future<void> _updateDisplayName(User? user, String name) async {
    if (user == null || _auth.currentUser?.uid != user.uid) return;
    try {
      await user.updateDisplayName(name);
    } on FirebaseAuthException {
      // Account creation already succeeded; the greeting can be generic.
    }
  }

  @override
  Future<AuthOutcome> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        await _auth.signInWithPopup(GoogleAuthProvider());
        return AuthOutcome.signedIn;
      }

      await _ensureGoogleInitialized();
      final account = await _googleSignIn.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        return AuthOutcome.unavailable;
      }
      await _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
      return AuthOutcome.signedIn;
    } on GoogleSignInException catch (exception) {
      return googleSignInOutcome(exception);
    } on FirebaseAuthException catch (exception) {
      return signInOutcomeForFirebaseCode(exception.code);
    } on Object {
      return AuthOutcome.unavailable;
    }
  }

  @override
  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return true;
    } on Object {
      return false;
    }
  }

  @override
  Future<DeleteAccountOutcome> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) return DeleteAccountOutcome.unavailable;
    try {
      await user.delete();
      return DeleteAccountOutcome.deleted;
    } on FirebaseAuthException catch (exception) {
      if (exception.code == 'requires-recent-login') {
        return DeleteAccountOutcome.requiresRecentLogin;
      }
      return DeleteAccountOutcome.unavailable;
    } on Object {
      return DeleteAccountOutcome.unavailable;
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    if (kIsWeb) return;
    final initialization = _googleInitialization;
    if (initialization == null) return;
    await initialization;
    try {
      await _googleSignIn.signOut();
    } on Object {
      // A sessão do Firebase já foi encerrada; falha no Google não bloqueia a saída.
    }
  }
}
