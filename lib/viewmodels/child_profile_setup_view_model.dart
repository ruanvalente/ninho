import 'package:material_ui/material_ui.dart';

import '../models/entities/child_profile.dart';
import '../models/repositories/child_profile_repository.dart';

enum ChildProfileSetupStatus { idle, loading, success, failure }

/// Ação pendente, para dar feedback no botão que foi efetivamente tocado.
enum ChildProfileSetupAction { save, configureLater }

/// Estado e ações do setup do perfil da criança.
class ChildProfileSetupViewModel extends ChangeNotifier {
  ChildProfileSetupViewModel({
    required this.repository,
    ChildProfile? editingProfile,
  }) : _editingProfile = editingProfile {
    if (editingProfile != null) {
      nameController.text = editingProfile.name;
      _ageRange = editingProfile.ageRange;
      _avatar = editingProfile.avatar;
      _favoriteActivities.addAll(editingProfile.favoriteActivities);
    }
    nameController.addListener(_onInputChanged);
  }

  final ChildProfileRepository repository;
  final ChildProfile? _editingProfile;

  final TextEditingController nameController = TextEditingController();

  ChildProfileSetupStatus _status = ChildProfileSetupStatus.idle;
  String? _nameError;
  String? _errorMessage;
  ChildAgeRange? _ageRange;
  ChildAvatar? _avatar;
  final Set<FavoriteActivity> _favoriteActivities =
      <FavoriteActivity>{};
  ChildProfileSetupAction? _pendingAction;
  bool _disposed = false;

  ChildProfileSetupStatus get status => _status;
  String? get nameError => _nameError;
  String? get errorMessage => _errorMessage;
  ChildAgeRange? get ageRange => _ageRange;
  ChildAvatar? get avatar => _avatar;
  Set<FavoriteActivity> get favoriteActivities =>
      Set<FavoriteActivity>.unmodifiable(_favoriteActivities);

  bool get isEditing => _editingProfile != null;
  bool get isLoading => _status == ChildProfileSetupStatus.loading;
  bool get isSuccess => _status == ChildProfileSetupStatus.success;
  bool get canSubmit => !isLoading && !isSuccess;
  ChildProfileSetupAction? get pendingAction => _pendingAction;

  bool isLoadingFor(ChildProfileSetupAction action) =>
      isLoading && _pendingAction == action;

  /// Texto curto para leitores de tela enquanto a persistência acontece.
  String? get statusMessage => isLoading ? 'Salvando perfil...' : null;

  void selectAgeRange(ChildAgeRange value) {
    if (!canSubmit) return;
    _ageRange = value;
    notifyListeners();
  }

  void selectAvatar(ChildAvatar value) {
    if (!canSubmit) return;
    _avatar = value;
    notifyListeners();
  }

  void toggleFavorite(FavoriteActivity activity) {
    if (!canSubmit) return;
    if (!_favoriteActivities.remove(activity)) {
      _favoriteActivities.add(activity);
    }
    notifyListeners();
  }

  Future<void> save() async {
    if (!canSubmit) return;

    final name = nameController.text.trim();
    if (name.isEmpty) {
      _nameError = 'Informe o nome ou apelido da criança.';
      _errorMessage = 'Revise o campo destacado.';
      _status = ChildProfileSetupStatus.failure;
      notifyListeners();
      return;
    }

    _nameError = null;
    _errorMessage = null;
    _status = ChildProfileSetupStatus.loading;
    _pendingAction = ChildProfileSetupAction.save;
    notifyListeners();

    final editingProfile = _editingProfile;
    final ChildProfile? existing;
    if (editingProfile == null) {
      existing = await _readExistingProfile();
    } else {
      try {
        existing = await repository.getProfile();
      } catch (_) {
        _failSave('Não foi possível conferir o perfil agora. Tente novamente.');
        return;
      }
      if (existing == null ||
          existing.id != editingProfile.id ||
          existing.updatedAt != editingProfile.updatedAt ||
          !existing.isConfigured) {
        _failSave('O perfil mudou ou não está mais disponível. Volte e abra a edição novamente.');
        return;
      }
    }
    if (_disposed) return;
    final now = DateTime.now().toUtc();
    await _persist(
      ChildProfile(
        id: existing?.id ?? _newId(now),
        name: name,
        ageRange: _ageRange,
        avatar: _avatar,
        favoriteActivities: _favoriteActivities.toList(),
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      ),
    );
  }

  /// "Configurar depois" guarda um perfil vazio, sem dados da criança.
  ///
  /// Um perfil já preenchido é preservado se a etapa for repetida.
  Future<void> configureLater() async {
    if (!canSubmit || isEditing) return;

    _nameError = null;
    _errorMessage = null;
    _status = ChildProfileSetupStatus.loading;
    _pendingAction = ChildProfileSetupAction.configureLater;
    notifyListeners();

    final existing = await _readExistingProfile();
    if (_disposed) return;
    if (existing != null && existing.isConfigured) {
      _status = ChildProfileSetupStatus.success;
      _pendingAction = null;
      notifyListeners();
      return;
    }

    final now = DateTime.now().toUtc();
    await _persist(
      ChildProfile(
        id: existing?.id ?? _newId(now),
        name: '',
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      ),
    );
  }

  void _failSave(String message) {
    if (_disposed) return;
    _status = ChildProfileSetupStatus.failure;
    _pendingAction = null;
    _errorMessage = message;
    notifyListeners();
  }

  Future<ChildProfile?> _readExistingProfile() async {
    try {
      return await repository.getProfile();
    } catch (_) {
      return null;
    }
  }

  String _newId(DateTime now) => 'child-${now.microsecondsSinceEpoch}';

  Future<void> _persist(ChildProfile profile) async {
    try {
      await repository.saveProfile(profile);
      _status = ChildProfileSetupStatus.success;
      _nameError = null;
    } catch (_) {
      _status = ChildProfileSetupStatus.failure;
      _nameError = null;
      _errorMessage =
          'Não foi possível salvar o perfil agora. Tente novamente em instantes.';
    } finally {
      _pendingAction = null;
    }
    if (!_disposed) notifyListeners();
  }

  void _onInputChanged() {
    if (_status == ChildProfileSetupStatus.failure) {
      _status = ChildProfileSetupStatus.idle;
      _nameError = null;
      _errorMessage = null;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    nameController.removeListener(_onInputChanged);
    nameController.dispose();
    super.dispose();
  }
}
