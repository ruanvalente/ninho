import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/tokens.dart';
import '../../../viewmodels/account_consent_view_model.dart';

class AccountConsentScreen extends StatefulWidget {
  const AccountConsentScreen({
    super.key,
    required this.viewModel,
    required this.onFinished,
  });

  final AccountConsentViewModel viewModel;
  final VoidCallback onFinished;

  @override
  State<AccountConsentScreen> createState() => _AccountConsentScreenState();
}

class _AccountConsentScreenState extends State<AccountConsentScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_onChanged);
  }

  void _onChanged() {
    if (mounted && widget.viewModel.finished) widget.onFinished();
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onChanged);
    widget.viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    return PopScope<void>(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(title: const Text('Antes de continuar')),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: NinhoCard(
                  child: ListenableBuilder(
                    listenable: viewModel,
                    builder: (context, _) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Leia os documentos e registre o aceite desta conta.',
                        ),
                        const SizedBox(height: AppSpacing.md),
                        NinhoButton(
                          label: 'Termos de uso',
                          variant: NinhoButtonVariant.secondary,
                          onPressed: viewModel.busy
                              ? null
                              : () =>
                                    Navigator.of(context)
                                        .pushNamed('/termos-de-uso'),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        NinhoButton(
                          label: 'Política de privacidade',
                          variant: NinhoButtonVariant.secondary,
                          onPressed: viewModel.busy
                              ? null
                              : () =>
                                    Navigator.of(context)
                                        .pushNamed('/politica-de-privacidade'),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Li e concordo com os termos e a política de privacidade.',
                          ),
                          value: viewModel.accepted,
                          onChanged: viewModel.busy
                              ? null
                              : (value) =>
                                    viewModel.setAccepted(value ?? false),
                        ),
                        if (viewModel.error case final message?) ...[
                          Semantics(liveRegion: true, child: Text(message)),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                        NinhoButton(
                          label: 'Aceitar e continuar',
                          onPressed: viewModel.accepted && !viewModel.busy
                              ? viewModel.accept
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        NinhoButton(
                          label: 'Sair da conta',
                          variant: NinhoButtonVariant.secondary,
                          onPressed: viewModel.busy ? null : viewModel.leave,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
