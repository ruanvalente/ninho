import 'package:cloud_firestore/cloud_firestore.dart';

/// Ponto único de acesso ao Firestore.
///
/// Nesta etapa o contrato apenas confirma que o plugin está disponível depois
/// de `Firebase.initializeApp`. Nenhuma collection é lida ou escrita aqui.
abstract class FirestoreDataSource {
  Future<bool> ensureAvailable();
}

class FirebaseFirestoreDataSource implements FirestoreDataSource {
  FirebaseFirestoreDataSource({Future<bool> Function()? probe})
    : _probe = probe ?? _defaultProbe;

  final Future<bool> Function() _probe;

  static Future<bool> _defaultProbe() async {
    FirebaseFirestore.instance;
    return true;
  }

  @override
  Future<bool> ensureAvailable() => _probe();
}
