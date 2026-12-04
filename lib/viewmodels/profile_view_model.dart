import 'package:material_ui/material_ui.dart';

import '../models/repositories/auth_repository.dart';
import '../models/repositories/data_deletion_repository.dart';

enum ProfileStatus { idle, processing, success, failure }

/// Ação concluída por último; a rota usa isso para decidir se navega para
/// o login (sair e excluir conta) ou permanece no Perfil (excluir dados).
enum ProfileAction { signOut, deleteChildData, deleteAccount }

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({
    required AuthRepository authRepository,
    DataDeletionRepository? dataDeletionRepository,
  }) : _authRepository = authRepository,
       _dataDeletionRepository =
           dataDeletionRepository ?? const DefaultDataDeletionRepository();

  final AuthRepository _authRepository;
  final DataDeletionRepository _dataDeletionRepository;

  ProfileStatus _status = ProfileStatus.idle;
  ProfileAction? _completedAction;
  DeleteAccountOutcome? _deleteAccountOutcome;

  ProfileStatus get status => _status;
  ProfileAction? get completedAction => _completedAction;
  bool get isSignedIn => _authRepository.isSignedIn;
  bool get isProcessing => _status == ProfileStatus.processing;
  bool get isSuccess => _status == ProfileStatus.success;
  bool get isFailure => _status == ProfileStatus.failure;
  bool get canSubmit => !isProcessing && !isSuccess;

  String get successMessage {
    return switch (_completedAction) {
      ProfileAction.deleteChildData => 'Dados da criança excluídos.',
      ProfileAction.deleteAccount => 'Conta excluída.',
      _ => 'Sessão encerrada.',
    };
  }

  String get failureMessage {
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
    if (!canSubmit) return;
    _completedAction = ProfileAction.signOut;
    _status = ProfileStatus.processing;
    notifyListeners();
    await Future<void>.sync(() => _authRepository.signOut()).then(
      (_) {
        _status = ProfileStatus.success;
        notifyListeners();
      },
      onError: (Object _) {
        _status = ProfileStatus.failure;
        notifyListeners();
      },
    );
  }

  /// Exclui os dados locais da criança (perfil e rotina). A conta e a
  /// sessão permanecem; o usuário continua no Perfil.
  Future<void> deleteChildData() async {
    if (!canSubmit) return;
    _completedAction = ProfileAction.deleteChildData;
    _status = ProfileStatus.processing;
    notifyListeners();
    try {
      await _dataDeletionRepository.deleteChildData();
      _status = ProfileStatus.success;
    } catch (_) {
      _status = ProfileStatus.failure;
    }
    notifyListeners();
  }

  /// Exclui a conta remota e, em seguida, os dados locais da conta.
  ///
  /// Se a exclusão remota falhar (por exemplo, por exigir login recente),
  /// nada local é apagado. Se a limpeza local falhar depois da exclusão
  /// remota, a ação ainda é sucesso: a conta já foi excluída e não pode
  /// ser desfeita.
  Future<void> deleteAccount() async {
    if (!canSubmit) return;
    _completedAction = ProfileAction.deleteAccount;
    _deleteAccountOutcome = null;
    _status = ProfileStatus.processing;
    notifyListeners();

    DeleteAccountOutcome outcome;
    try {
      outcome = await _authRepository.deleteAccount();
    } catch (_) {
      outcome = DeleteAccountOutcome.unavailable;
    }
    _deleteAccountOutcome = outcome;
    if (outcome != DeleteAccountOutcome.deleted) {
      _status = ProfileStatus.failure;
      notifyListeners();
      return;
    }

    try {
      await _dataDeletionRepository.deleteAccountData();
    } catch (_) {
      // Conta remota já excluída; limpeza local é melhor esforço.
    }
    _status = ProfileStatus.success;
    notifyListeners();
  }

  /// Volta ao estado inicial, para reabrir um diálogo sem estado anterior.
  void resetAction() {
    _status = ProfileStatus.idle;
    _completedAction = null;
    _deleteAccountOutcome = null;
    notifyListeners();
  }
}
