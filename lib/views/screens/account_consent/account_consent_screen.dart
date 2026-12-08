import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/tokens.dart';
import '../../../viewmodels/account_consent_view_model.dart';
import '../legal/legal_page_layout.dart';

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

  @override
  void didUpdateWidget(covariant AccountConsentScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel == widget.viewModel) return;
    oldWidget.viewModel.removeListener(_onChanged);
    widget.viewModel.addListener(_onChanged);
  }

  void _onChanged() {
    if (mounted && widget.viewModel.finished) widget.onFinished();
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final theme = Theme.of(context);
    return PopScope<void>(
      canPop: false,
      child: Scaffold(
        body: ListenableBuilder(
          listenable: viewModel,
          builder: (context, _) => LegalPageLayout(
            maxWidth: 560,
            children: [
              _ConsentDocuments(enabled: !viewModel.busy),
              const SizedBox(height: AppSpacing.md),
              LegalReadingPanel(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: ListTileTheme(
                  data: ListTileTheme.of(context)
                      .copyWith(horizontalTitleGap: AppSpacing.xs),
                  child: CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(
                      'Li e concordo com os termos e a política de privacidade.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    value: viewModel.accepted,
                    onChanged: viewModel.busy
                        ? null
                        : (value) => viewModel.setAccepted(value ?? false),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _ConsentActions(viewModel: viewModel),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConsentDocuments extends StatelessWidget {
  const _ConsentDocuments({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return LegalReadingPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: ExcludeSemantics(
                  child: Icon(
                    Icons.description_outlined,
                    color: colors.primary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            header: true,
            child: Text(
              'Antes de continuar',
              style: theme.textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Leia os documentos e registre o aceite desta conta.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppRadius.lg),
          NinhoButton(
            label: 'Termos de uso',
            icon: Icons.article_outlined,
            variant: NinhoButtonVariant.secondary,
            onPressed: enabled
                ? () => Navigator.of(context).pushNamed('/termos-de-uso')
                : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          NinhoButton(
            label: 'Política de privacidade',
            icon: Icons.shield_outlined,
            variant: NinhoButtonVariant.secondary,
            onPressed: enabled
                ? () =>
                      Navigator.of(context)
                          .pushNamed('/politica-de-privacidade')
                : null,
          ),
        ],
      ),
    );
  }
}

class _ConsentActions extends StatelessWidget {
  const _ConsentActions({required this.viewModel});

  final AccountConsentViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = viewModel.error;
    final status = error ?? (viewModel.busy ? 'Aguarde…' : null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (status != null) ...[
          Semantics(
            liveRegion: true,
            child: Text(
              status,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: error == null
                    ? theme.colorScheme.onSurfaceVariant
                    : theme.colorScheme.error,
              ),
            ),
          ),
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
          variant: NinhoButtonVariant.ghost,
          onPressed: viewModel.busy ? null : viewModel.leave,
        ),
      ],
    );
  }
}
