import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/child_profile.dart';
import 'package:ninho/models/repositories/child_profile_repository.dart';
import 'package:ninho/viewmodels/child_profile_view_model.dart';

void main() {
  test('Publica carregamento, falha e sucesso após nova tentativa', () async {
    final failedRead = Completer<ChildProfile?>();
    final profile = _makeProfile('Luna');
    final viewModel = ChildProfileViewModel(
      repository: _ProfileRepository([
        () => failedRead.future,
        () async => profile,
      ]),
    );
    addTearDown(viewModel.dispose);
    final states = <ChildProfileStatus>[];
    viewModel.addListener(() => states.add(viewModel.status));

    final load = viewModel.load();
    expect(viewModel.status, ChildProfileStatus.loading);
    failedRead.completeError(StateError('falha simulada'));
    await load;
    expect(viewModel.profile, isNull);
    await viewModel.load();

    expect(viewModel.profile, same(profile));
    expect(states, [
      ChildProfileStatus.loading,
      ChildProfileStatus.failure,
      ChildProfileStatus.loading,
      ChildProfileStatus.ready,
    ]);
  });

  test('Perfil ausente ou sem nome não expõe dados', () async {
    final viewModel = ChildProfileViewModel(
      repository: _ProfileRepository([
        () async => _makeProfile('Luna'),
        () async => _makeProfile('  '),
        () async => null,
      ]),
    );
    addTearDown(viewModel.dispose);
    await viewModel.load();
    expect(viewModel.profile?.name, 'Luna');

    for (var read = 0; read < 2; read++) {
      await viewModel.load();
      expect(viewModel.status, ChildProfileStatus.empty);
      expect(viewModel.profile, isNull);
    }
  });

  test('Descarta leitura anterior quando chega depois da atual', () async {
    final delayed = Completer<ChildProfile?>();
    final profile = _makeProfile('Luna');
    final viewModel = ChildProfileViewModel(
      repository: _ProfileRepository([
        () => delayed.future,
        () async => profile,
      ]),
    );
    addTearDown(viewModel.dispose);
    final first = viewModel.load();
    await viewModel.load();
    delayed.complete(null);
    await first;

    expect(viewModel.status, ChildProfileStatus.ready);
    expect(viewModel.profile, same(profile));
  });

  test('Não notifica ao concluir a leitura após descarte', () async {
    final delayed = Completer<ChildProfile?>();
    final viewModel = ChildProfileViewModel(
      repository: _ProfileRepository([() => delayed.future]),
    );
    var notifications = 0;
    viewModel.addListener(() => notifications++);
    final load = viewModel.load();
    viewModel.dispose();

    delayed.complete(_makeProfile('Luna'));
    await load;
    expect(notifications, 1);
    expect(viewModel.profile, isNull);
  });
}

ChildProfile _makeProfile(String name) => ChildProfile(
  id: 'child-id',
  name: name,
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
);

class _ProfileRepository implements ChildProfileRepository {
  _ProfileRepository(this.reads);

  final List<Future<ChildProfile?> Function()> reads;
  int _readIndex = 0;

  @override
  Future<ChildProfile?> getProfile() => reads[_readIndex++]();

  @override
  Future<void> saveProfile(ChildProfile profile) async =>
      throw UnsupportedError('read only');

  @override
  Future<void> clearProfile() async => throw UnsupportedError('read only');
}
