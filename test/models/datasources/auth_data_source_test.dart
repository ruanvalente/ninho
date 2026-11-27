import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:ninho/models/datasources/auth_data_source.dart';
import 'package:ninho/models/repositories/auth_repository.dart';

void main() {
  test('Códigos de erro de login viram estados sem detalhe técnico', () {
    expect(
      signInOutcomeForFirebaseCode('wrong-password'),
      AuthOutcome.invalidCredentials,
    );
    expect(
      signInOutcomeForFirebaseCode('user-not-found'),
      AuthOutcome.invalidCredentials,
    );
    expect(
      signInOutcomeForFirebaseCode('invalid-credential'),
      AuthOutcome.invalidCredentials,
    );
    expect(
      signInOutcomeForFirebaseCode('network-request-failed'),
      AuthOutcome.unavailable,
    );
    expect(
      signInOutcomeForFirebaseCode('codigo-desconhecido'),
      AuthOutcome.unavailable,
    );
  });

  test('Códigos de cadastro preservam e-mail em uso e senha fraca', () {
    expect(
      signUpOutcomeForFirebaseCode('email-already-in-use'),
      SignUpOutcome.emailAlreadyInUse,
    );
    expect(
      signUpOutcomeForFirebaseCode('weak-password'),
      SignUpOutcome.weakPassword,
    );
    expect(
      signUpOutcomeForFirebaseCode('operation-not-allowed'),
      SignUpOutcome.unavailable,
    );
  });

  test('Cancelamento do Google não é tratado como falha de credencial', () {
    expect(
      googleSignInOutcome(
        const GoogleSignInException(code: GoogleSignInExceptionCode.canceled),
      ),
      AuthOutcome.cancelled,
    );
    expect(
      googleSignInOutcome(
        const GoogleSignInException(code: GoogleSignInExceptionCode.interrupted),
      ),
      AuthOutcome.unavailable,
    );
  });
}
