import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/child_profile.dart';
import 'package:ninho/models/repositories/child_profile_repository.dart';
import 'package:ninho/viewmodels/child_profile_setup_view_model.dart';

void main() {
  test('Edição carrega os campos e salva sem trocar ID nem data de criação', () async {
    final original = _profileForEdit();
    final repository = _FakeChildProfileRepository()..profile = original;
    final viewModel = ChildProfileSetupViewModel(
      repository: repository,
      editingProfile: original,
    );
    addTearDown(viewModel.dispose);

    expect(viewModel.isEditing, isTrue);
    expect(viewModel.nameController.text, 'Luna');
    expect(viewModel.avatar, ChildAvatar.bird);
    expect(viewModel.ageRange, ChildAgeRange.sevenToNine);
    expect(viewModel.favoriteActivities, {FavoriteActivity.matchingPairs});

    await viewModel.configureLater();
    expect(repository.calls, 0);
    viewModel.nameController.text = '  Sol  ';
    viewModel.selectAvatar(ChildAvatar.star);
    viewModel.selectAgeRange(ChildAgeRange.tenToTwelve);
    viewModel.toggleFavorite(FavoriteActivity.matchingPairs);
    viewModel.toggleFavorite(FavoriteActivity.findObject);
    await viewModel.save();

    final saved = repository.profile!;
    expect(viewModel.isSuccess, isTrue);
    expect(saved.id, original.id);
    expect(saved.createdAt, original.createdAt);
    expect(saved.updatedAt.isAfter(original.updatedAt), isTrue);
    expect(saved.name, 'Sol');
    expect(saved.avatar, ChildAvatar.star);
    expect(saved.ageRange, ChildAgeRange.tenToTwelve);
    expect(saved.favoriteActivities, [FavoriteActivity.findObject]);
  });

  test('Edição não recria perfil que sumiu nem sobrescreve versão mais recente', () async {
    final original = _profileForEdit();
    final repository = _FakeChildProfileRepository();
    final viewModel = ChildProfileSetupViewModel(
      repository: repository,
      editingProfile: original,
    );
    addTearDown(viewModel.dispose);

    await viewModel.save();
    expect(viewModel.status, ChildProfileSetupStatus.failure);
    expect(repository.calls, 0);

    final newer = _profileForEdit(updatedAt: DateTime.utc(2026, 2));
    repository.profile = newer;
    await viewModel.save();
    expect(viewModel.status, ChildProfileSetupStatus.failure);
    expect(repository.profile, same(newer));
    expect(repository.calls, 0);
  });

  test('Falha ao salvar mantém dados da edição para tentar novamente', () async {
    final original = _profileForEdit();
    final repository = _FakeChildProfileRepository(shouldFail: true)..profile = original;
    final viewModel = ChildProfileSetupViewModel(
      repository: repository,
      editingProfile: original,
    );
    addTearDown(viewModel.dispose);
    viewModel.nameController.text = 'Sol';
    await viewModel.save();

    expect(viewModel.status, ChildProfileSetupStatus.failure);
    expect(viewModel.nameController.text, 'Sol');
    expect(viewModel.canSubmit, isTrue);
    expect(repository.profile, same(original));
  });


  test('Concluir gravação após sair do formulário não notifica a tela', () async {
    final write = Completer<void>();
    final repository = _FakeChildProfileRepository(completer: write);
    final viewModel = _makeViewModel(repository: repository);
    viewModel.nameController.text = 'Luna';

    final saving = viewModel.save();
    await Future<void>.value();
    expect(repository.calls, 1);
    viewModel.dispose();
    write.complete();

    await saving;
    expect(repository.profile?.name, 'Luna');
  });


  test('Estado inicial permite interação sem exigir dados', () {
    final viewModel = _makeViewModel();
    addTearDown(viewModel.dispose);

    expect(viewModel.status, ChildProfileSetupStatus.idle);
    expect(viewModel.canSubmit, isTrue);
    expect(viewModel.nameError, isNull);
    expect(viewModel.errorMessage, isNull);
    expect(viewModel.ageRange, isNull);
    expect(viewModel.avatar, isNull);
    expect(viewModel.favoriteActivities, isEmpty);
  });

  test('Nome é o único campo obrigatório para concluir', () async {
    final repository = _FakeChildProfileRepository();
    final viewModel = _makeViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.save();

    expect(repository.calls, 0);
    expect(viewModel.status, ChildProfileSetupStatus.failure);
    expect(viewModel.nameError, 'Informe o nome ou apelido da criança.');
    expect(viewModel.errorMessage, 'Revise o campo destacado.');
  });

  test('Digitar após falha limpa a mensagem humanamente', () async {
    final viewModel = _makeViewModel();
    addTearDown(viewModel.dispose);

    await viewModel.save();
    viewModel.nameController.text = 'Luna';

    expect(viewModel.status, ChildProfileSetupStatus.idle);
    expect(viewModel.nameError, isNull);
    expect(viewModel.errorMessage, isNull);
  });

  test('Seleções são opcionais e favoritos alternam estado', () {
    final viewModel = _makeViewModel();
    addTearDown(viewModel.dispose);

    viewModel.selectAgeRange(ChildAgeRange.sevenToNine);
    viewModel.selectAvatar(ChildAvatar.bird);
    viewModel.toggleFavorite(FavoriteActivity.findObject);
    viewModel.toggleFavorite(FavoriteActivity.findObject);
    viewModel.toggleFavorite(FavoriteActivity.sequence);

    expect(viewModel.ageRange, ChildAgeRange.sevenToNine);
    expect(viewModel.avatar, ChildAvatar.bird);
    expect(viewModel.favoriteActivities, <FavoriteActivity>{
      FavoriteActivity.sequence,
    });
  });

  test('Concluir persiste perfil não clínico com nome normalizado', () async {
    final repository = _FakeChildProfileRepository();
    final viewModel = _makeViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    viewModel.nameController.text = '  Luna  ';
    viewModel.selectAgeRange(ChildAgeRange.fourToSix);
    viewModel.selectAvatar(ChildAvatar.star);
    viewModel.toggleFavorite(FavoriteActivity.matchingPairs);

    await viewModel.save();

    expect(repository.calls, 1);
    final saved = repository.profile;
    expect(saved, isNotNull);
    expect(saved!.name, 'Luna');
    expect(saved.ageRange, ChildAgeRange.fourToSix);
    expect(saved.avatar, ChildAvatar.star);
    expect(saved.favoriteActivities, <FavoriteActivity>[
      FavoriteActivity.matchingPairs,
    ]);
    expect(saved.isConfigured, isTrue);
    expect(viewModel.status, ChildProfileSetupStatus.success);
    expect(viewModel.isSuccess, isTrue);
    expect(viewModel.errorMessage, isNull);
  });

  test('Erro de persistência é humano e sem detalhes técnicos', () async {
    final repository = _FakeChildProfileRepository(shouldFail: true);
    final viewModel = _makeViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    viewModel.nameController.text = 'Luna';

    await viewModel.save();

    expect(viewModel.status, ChildProfileSetupStatus.failure);
    expect(
      viewModel.errorMessage,
      'Não foi possível salvar o perfil agora. Tente novamente em instantes.',
    );
    expect(viewModel.errorMessage, isNot(contains('Exception')));
  });

  test('Configurar depois persiste perfil vazio sem exigir nome', () async {
    final repository = _FakeChildProfileRepository();
    final viewModel = _makeViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.configureLater();

    expect(repository.calls, 1);
    final saved = repository.profile;
    expect(saved, isNotNull);
    expect(saved!.name, isEmpty);
    expect(saved.ageRange, isNull);
    expect(saved.avatar, isNull);
    expect(saved.favoriteActivities, isEmpty);
    expect(saved.isConfigured, isFalse);
    expect(viewModel.status, ChildProfileSetupStatus.success);
    expect(viewModel.nameError, isNull);
  });

  test('Configurar depois limpa erro de validação pendente', () async {
    final repository = _FakeChildProfileRepository();
    final viewModel = _makeViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.save();
    expect(viewModel.nameError, isNotNull);

    await viewModel.configureLater();

    expect(viewModel.status, ChildProfileSetupStatus.success);
    expect(viewModel.nameError, isNull);
    expect(viewModel.errorMessage, isNull);
  });

  test('Configurar depois não apaga um perfil já preenchido', () async {
    final createdAt = DateTime.utc(2026, 11, 24, 10);
    final existing = ChildProfile(
      id: 'perfil-existente',
      name: 'Luna',
      avatar: ChildAvatar.star,
      createdAt: createdAt,
      updatedAt: createdAt,
    );
    final repository = _FakeChildProfileRepository()..profile = existing;
    final viewModel = _makeViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.configureLater();

    expect(repository.calls, 0);
    expect(repository.profile, same(existing));
    expect(viewModel.status, ChildProfileSetupStatus.success);
  });

  test('Salvar preserva identidade e criação do perfil existente', () async {
    final createdAt = DateTime.utc(2026, 11, 24, 10);
    final existing = ChildProfile(
      id: 'perfil-existente',
      name: 'Luna',
      createdAt: createdAt,
      updatedAt: createdAt,
    );
    final repository = _FakeChildProfileRepository()..profile = existing;
    final viewModel = _makeViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    viewModel.nameController.text = 'Bento';

    await viewModel.save();

    final saved = repository.profile;
    expect(saved, isNotNull);
    expect(saved!.id, 'perfil-existente');
    expect(saved.createdAt, createdAt);
    expect(saved.updatedAt, isNot(createdAt));
    expect(saved.name, 'Bento');
  });

  test('Expõe a ação pendente para feedback no botão correto', () async {
    final completer = Completer<void>();
    final repository = _FakeChildProfileRepository(completer: completer);
    final viewModel = _makeViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    viewModel.nameController.text = 'Luna';

    final pending = viewModel.save();

    expect(viewModel.pendingAction, ChildProfileSetupAction.save);
    expect(
      viewModel.isLoadingFor(ChildProfileSetupAction.save),
      isTrue,
    );
    expect(
      viewModel.isLoadingFor(ChildProfileSetupAction.configureLater),
      isFalse,
    );
    expect(viewModel.statusMessage, 'Salvando perfil...');

    completer.complete();
    await pending;

    expect(viewModel.pendingAction, isNull);
    expect(viewModel.statusMessage, isNull);
  });

  test('Ações são ignoradas durante carregamento e após sucesso', () async {
    final completer = Completer<void>();
    final repository = _FakeChildProfileRepository(completer: completer);
    final viewModel = _makeViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    final pending = viewModel.configureLater();
    expect(viewModel.isLoading, isTrue);
    viewModel.selectAgeRange(ChildAgeRange.tenToTwelve);
    expect(viewModel.ageRange, isNull);

    completer.complete();
    await pending;
    viewModel.selectAvatar(ChildAvatar.child);

    expect(repository.calls, 1);
    expect(viewModel.avatar, isNull);
  });
}

ChildProfile _profileForEdit({DateTime? updatedAt}) => ChildProfile(
  id: 'perfil-existente',
  name: 'Luna',
  createdAt: DateTime.utc(2026),
  updatedAt: updatedAt ?? DateTime.utc(2026),
  avatar: ChildAvatar.bird,
  ageRange: ChildAgeRange.sevenToNine,
  favoriteActivities: const [FavoriteActivity.matchingPairs],
);

ChildProfileSetupViewModel _makeViewModel({
  ChildProfileRepository? repository,
}) {
  return ChildProfileSetupViewModel(
    repository: repository ?? _FakeChildProfileRepository(),
  );
}

class _FakeChildProfileRepository implements ChildProfileRepository {
  _FakeChildProfileRepository({this.completer, this.shouldFail = false});

  final Completer<void>? completer;
  final bool shouldFail;
  ChildProfile? profile;
  int calls = 0;

  @override
  Future<ChildProfile?> getProfile() async => profile;

  @override
  Future<void> saveProfile(ChildProfile profile) async {
    calls += 1;
    if (shouldFail) throw Exception('.storage');
    if (completer != null) await completer!.future;
    this.profile = profile;
  }

  @override
  Future<void> clearProfile() async {
    profile = null;
  }
}
