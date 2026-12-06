import 'package:material_ui/material_ui.dart';

import '../models/repositories/account_access_repository.dart';
import '../models/repositories/auth_repository.dart';

class AccountConsentViewModel extends ChangeNotifier {
  AccountConsentViewModel({required this.access, required this.auth});

  final AccountAccessRepository access;
  final AuthRepository auth;

  bool _busy = false;
  bool _finished = false;
  bool _disposed = false;
  bool _accepted = false;
  String? _error;

  bool get busy => _busy;
  bool get finished => _finished;
  bool get accepted => _accepted;
  String? get error => _error;

  void setAccepted(bool value) {
    if (_busy || _finished) return;
    _accepted = value;
    _error = null;
    notifyListeners();
  }

  Future<void> accept() async {
    if (!_accepted) return;
    await _complete(
      access.acceptCurrentDocuments,
      'Não foi possível registrar seu aceite. Tente novamente.',
    );
  }

  Future<void> leave() =>
      _complete(auth.signOut, 'Não foi possível sair agora. Tente novamente.');

  Future<void> _complete(
    Future<void> Function() operation,
    String errorMessage,
  ) async {
    if (_busy || _finished) return;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await operation();
      _finished = true;
    } catch (_) {
      _error = errorMessage;
    } finally {
      _busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
