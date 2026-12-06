import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/usage_profile.dart';
import 'package:ninho/viewmodels/profile_selection_view_model.dart';

void main() {
  test('Começa sem modo escolhido', () {
    final viewModel = ProfileSelectionViewModel();
    addTearDown(viewModel.dispose);

    expect(viewModel.selectedProfile, isNull);
  });

  test('Criança/adolescente sinaliza o setup do perfil', () {
    final viewModel = ProfileSelectionViewModel();
    addTearDown(viewModel.dispose);
    var notifications = 0;
    viewModel.addListener(() => notifications += 1);

    viewModel.select(UsageProfile.child);
    expect(viewModel.selectedProfile, UsageProfile.child);
    expect(notifications, 1);

    viewModel.select(UsageProfile.child);
    expect(viewModel.selectedProfile, UsageProfile.child);
    expect(notifications, 2);
  });

  test('Responsável sinaliza o setup do perfil', () {
    final viewModel = ProfileSelectionViewModel();
    addTearDown(viewModel.dispose);
    var notifications = 0;
    viewModel.addListener(() => notifications += 1);

    viewModel.select(UsageProfile.guardian);

    expect(viewModel.selectedProfile, UsageProfile.guardian);
    expect(notifications, 1);
  });

  test('Profissional não sinaliza saída nem notifica', () {
    final viewModel = ProfileSelectionViewModel();
    addTearDown(viewModel.dispose);
    var notifications = 0;
    viewModel.addListener(() => notifications += 1);

    viewModel.select(UsageProfile.professional);

    expect(viewModel.selectedProfile, isNull);
    expect(notifications, 0);
  });
}
