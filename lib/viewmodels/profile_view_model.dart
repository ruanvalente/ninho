import 'package:material_ui/material_ui.dart';

import '../models/repositories/account_cleanup_store.dart';
import '../models/repositories/auth_repository.dart';
import '../models/repositories/data_deletion_repository.dart';

enum ProfileStatus { idle, processing, success, failure, cleanupPending }

/// Ação concluída por último; a rota usa isso para decidir se navega para
/// o login (sair e excluir conta) ou permanece no Perfil (excluir dados).
enum ProfileAction { signOut, deleteChildData, deleteAccount }

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({
    required this._authRepository,
    DataDeletionRepository? dataDeletionRepository,
    this._accountCleanupStore,
    this._mayMutateAccount,
    bool resumeAccountCleanup = false,
  }) : _dataDeletionRepository =
           dataDeletionRepository ?? const DefaultDataDeletionRepository(),
       _status = resumeAccountCleanup
           ? ProfileStatus.cleanupPending
           : ProfileStatus.idle,
       _completedAction = resumeAccountCleanup
           ? ProfileAction.deleteAccount
           : null;

  final AuthRepository _authRepository;
  final DataDeletionRepository _dataDeletionRepository;

  final AccountCleanupStore? _accountCleanupStore;
  final bool Function()? _mayMutateAccount;

  ProfileStatus _status;
  ProfileAction? _completedAction;
  DeleteAccountOutcome? _deleteAccountOutcome;
  bool _isRetryingCleanup = false;
  bool _disposed = false;

  ProfileStatus get status => _status;
  ProfileAction? get completedAction => _completedAction;
  bool get isSignedIn => _authRepository.isSignedIn;
  bool get isProcessing => _status == ProfileStatus.processing;
  bool get isSuccess => _status == ProfileStatus.success;
  bool get isRetryingCleanup => _isRetryingCleanup;
  bool get isCleanupPending => _status == ProfileStatus.cleanupPending;
  bool get isFailure => _status == ProfileStatus.failure || isCleanupPending;
  bool get canSubmit => !isProcessing && !isSuccess && !isCleanupPending;
  bool get _canStartAction => canSubmit && (_mayMutateAccount?.call() ?? true);

  static const cleanupPendingMessage =
      'A conta foi excluída, mas ainda não foi possível remover todos os '
      'dados deste aparelho. Tente concluir a limpeza.';

  String get successMessage {
    return switch (_completedAction) {
      ProfileAction.deleteChildData => 'Dados da criança excluídos.',
      ProfileAction.deleteAccount => 'Conta excluída.',
      _ => 'Sessão encerrada.',
    };
  }

  String get failureMessage {
    if (isCleanupPending) return cleanupPendingMessage;
    return switch (_completedAction) {
      ProfileAction.deleteChildData =>
        'Não foi possível excluir os dados agora. Tente novamente.',
      ProfileAction.deleteAccount =>
        _deleteAccountOutcome == DeleteAccountOutcome.requiresRecentLogin
            ? 'Por segurança, faça login novamente e depois tente excluir a conta.'
            : 'Não foi possível excluir sua conta agora. Tente novamente.',
      _ => 'Não foi possível sair agora. Tente novamente.',
    };
  }

  Future<void> signOut() async {
    if (!_canStartAction) return;
    _completedAction = ProfileAction.signOut;
    _status = ProfileStatus.processing;
    _notifyAlive();
    await Future<void>.sync(() => _authRepository.signOut()).then(
      (_) {
        _status = ProfileStatus.success;
        _notifyAlive();
      },
      onError: (Object _) {
        _status = ProfileStatus.failure;
        _notifyAlive();
      },
    );
  }

  Future<void> deleteChildData() async {
    if (!_canStartAction) return;
    _completedAction = ProfileAction.deleteChildData;
    _status = ProfileStatus.processing;
    _notifyAlive();
    try {
      await _dataDeletionRepository.deleteChildData();
      _status = ProfileStatus.success;
    } catch (_) {
      _status = ProfileStatus.failure;
    }
    _notifyAlive();
  }

  /// A limpeza local só começa após a confirmação da exclusão remota.
  Future<void> deleteAccount() async {
    if (!_canStartAction) return;
    _completedAction = ProfileAction.deleteAccount;
    _deleteAccountOutcome = null;
    _status = ProfileStatus.processing;
    _notifyAlive();

    DeleteAccountOutcome outcome;
    try {
      outcome = await _authRepository.deleteAccount();
    } catch (_) {
      outcome = DeleteAccountOutcome.unavailable;
    }
    _deleteAccountOutcome = outcome;
    if (outcome != DeleteAccountOutcome.deleted) {
      _status = ProfileStatus.failure;
      _notifyAlive();
      return;
    }

    await _finishLocalAccountCleanup();
  }

  Future<void> retryAccountCleanup() async {
    if (!isCleanupPending) return;
    _isRetryingCleanup = true;
    _status = ProfileStatus.processing;
    _notifyAlive();
    await _finishLocalAccountCleanup();
  }

  Future<void> _finishLocalAccountCleanup() async {
    try {
      await _accountCleanupStore?.markPending();
    } catch (_) {
      // Do not abandon the cleanup if saving the recovery marker failed.
    }
    try {
      await _dataDeletionRepository.deleteAccountData();
      await _accountCleanupStore?.clearPending();
      _status = ProfileStatus.success;
    } catch (_) {
      _status = ProfileStatus.cleanupPending;
    }
    _isRetryingCleanup = false;
    _notifyAlive();
  }

  /// Volta ao estado inicial, para reabrir um diálogo sem estado anterior.
  void resetAction() {
    if (isCleanupPending || isProcessing) return;
    _status = ProfileStatus.idle;
    _completedAction = null;
    _deleteAccountOutcome = null;
    _notifyAlive();
  }

  void _notifyAlive() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
