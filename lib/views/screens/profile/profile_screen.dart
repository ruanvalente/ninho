import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/child_profile_setup_origin.dart';
import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/ninho_focus_ring.dart';
import '../../../core/design_system/tokens.dart';
import '../../../viewmodels/profile_view_model.dart';
import 'profile_components.dart';

const double _contentMaxWidth = 560;

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.viewModel});

  final ProfileViewModel viewModel;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FocusNode _logoutFocusNode = FocusNode(debugLabel: 'sair-conta');
  final FocusNode _deleteChildDataFocusNode = FocusNode(
    debugLabel: 'excluir-dados-crianca',
  );
  final FocusNode _deleteAccountFocusNode = FocusNode(
    debugLabel: 'excluir-conta',
  );

  @override
  void dispose() {
    _logoutFocusNode.dispose();
    _deleteChildDataFocusNode.dispose();
    _deleteAccountFocusNode.dispose();
    super.dispose();
  }

  Future<void> _openLogoutConfirmation() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _LogoutConfirmationDialog(
        viewModel: widget.viewModel,
        onCancel: _restoreLogoutFocus,
      ),
    );
  }

  Future<void> _openDeleteChildDataConfirmation() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _DeletionConfirmationDialog(
        viewModel: widget.viewModel,
        title: 'Excluir dados da criança?',
        description:
            'O perfil, a rotina e o histórico de atividades da criança serão '
            'excluídos deste aparelho. '
            'Sua conta e sua sessão continuam.',
        confirmLabel: 'Excluir dados',
        processingLabel: 'Excluindo dados...',
        onConfirm: widget.viewModel.deleteChildData,
        onDismissed: () {
          widget.viewModel.resetAction();
          _restoreDeleteChildDataFocus();
        },
      ),
    );
  }

  Future<void> _openDeleteAccountConfirmation() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _DeletionConfirmationDialog(
        viewModel: widget.viewModel,
        title: 'Excluir conta?',
        description:
            'Sua conta será excluída e não pode ser recuperada. Os dados da '
            'criança, o registro de consentimento e os dados locais da conta '
            'também serão excluídos deste aparelho.',
        confirmLabel: 'Excluir conta',
        processingLabel: 'Excluindo conta...',
        onConfirm: widget.viewModel.deleteAccount,
        onDismissed: () {
          widget.viewModel.resetAction();
          _restoreDeleteAccountFocus();
        },
      ),
    );
  }

  void _restoreLogoutFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _logoutFocusNode.requestFocus();
    });
  }

  void _restoreDeleteChildDataFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _deleteChildDataFocusNode.requestFocus();
    });
  }

  void _restoreDeleteAccountFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _deleteAccountFocusNode.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: SingleChildScrollView(
        padding: profilePagePadding,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                const ProfileBanner(
                  icon: Icons.tune_rounded,
                  title: 'Perfil e configurações',
                  details: Text(
                    'Ajuste a experiência da sua família no Ninho.',
                  ),
                ),
                _SettingsGroup(
                  title: 'Família e acessibilidade',
                  rows: [
                    _SettingsItem(
                      label: 'Perfil da criança',
                      icon: Icons.child_care_outlined,
                      onTap: () =>
                          Navigator.of(context).pushNamed('/perfil-crianca'),
                    ),
                    _SettingsItem(
                      label: 'Preferências/Acessibilidade',
                      icon: Icons.accessibility_new_outlined,
                      onTap: () => Navigator.of(context).pushNamed(
                        '/preferencias-sensoriais',
                        arguments: ChildProfileSetupOrigin.profile,
                      ),
                    ),
                    const _SettingsItem(
                      label: 'Notificações',
                      icon: Icons.notifications_none,
                    ),
                  ],
                ),
                _SettingsGroup(
                  title: 'Privacidade e dados',
                  rows: [
                    _SettingsItem(
                      label: 'Termos de uso',
                      icon: Icons.description_outlined,
                      onTap: () => Navigator.of(
                        context,
                        rootNavigator: true,
                      ).pushNamed('/termos-de-uso'),
                    ),
                    _SettingsItem(
                      label: 'Política de privacidade',
                      icon: Icons.privacy_tip_outlined,
                      onTap: () => Navigator.of(
                        context,
                        rootNavigator: true,
                      ).pushNamed('/politica-de-privacidade'),
                    ),
                    const _SettingsItem(
                      label: 'Segurança',
                      icon: Icons.lock_outline,
                    ),
                  ],
                ),
                const _SettingsGroup(
                  title: 'Sobre o Ninho',
                  rows: [
                    _SettingsItem(label: 'Ajuda', icon: Icons.help_outline),
                    _SettingsItem(label: 'Sobre', icon: Icons.info_outline),
                  ],
                ),
                _SettingsGroup(
                  title: 'Conta',
                  rows: [
                    _SettingsItem(
                      label: 'Sair',
                      icon: Icons.logout_outlined,
                      focusNode: _logoutFocusNode,
                      onTap: _openLogoutConfirmation,
                    ),
                    _SettingsItem(
                      label: 'Excluir dados da criança',
                      icon: Icons.delete_outline,
                      destructive: true,
                      focusNode: _deleteChildDataFocusNode,
                      onTap: _openDeleteChildDataConfirmation,
                    ),
                    _SettingsItem(
                      label: 'Excluir conta',
                      icon: Icons.person_remove_outlined,
                      destructive: true,
                      focusNode: _deleteAccountFocusNode,
                      onTap: _openDeleteAccountConfirmation,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.title, required this.rows});

  final String title;
  final List<_SettingsItem> rows;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      ProfileHeading(title),
      ProfilePanel(child: Column(children: rows)),
    ],
  );
}

class _SettingsItem extends StatelessWidget {
  const _SettingsItem({
    required this.label,
    required this.icon,
    this.focusNode,
    this.onTap,
    this.destructive = false,
  });

  final String label;
  final IconData icon;
  final FocusNode? focusNode;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final soon = onTap == null;
    final row = Row(
      spacing: AppSpacing.sm,
      children: [
        ExcludeSemantics(
          child: CircleAvatar(
            radius: 17,
            backgroundColor: destructive
                ? colors.errorContainer
                : colors.surfaceContainerLow,
            foregroundColor: destructive
                ? colors.onErrorContainer
                : colors.primary,
            child: Icon(icon, size: 19),
          ),
        ),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: destructive ? colors.error : colors.onSurface,
            ),
          ),
        ),
        if (!soon)
          const ExcludeSemantics(
            child: Icon(Icons.chevron_right_rounded, size: 22),
          ),
      ],
    );

    if (soon) {
      return Semantics(
        enabled: false,
        excludeSemantics: true,
        label: '$label, Em breve',
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSizes.minimumTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final badge = DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    child: Text('Em breve', style: theme.textTheme.bodySmall),
                  ),
                );
                final compact =
                    constraints.maxWidth < 250 ||
                    MediaQuery.textScalerOf(context).scale(12) > 17;
                return compact
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [row, badge],
                      )
                    : Row(
                        children: [
                          Expanded(child: row),
                          badge,
                        ],
                      );
              },
            ),
          ),
        ),
      );
    }

    final button = TextButton(
      focusNode: focusNode,
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        minimumSize: const Size(0, AppSizes.minimumTouchTarget),
        alignment: Alignment.centerLeft,
      ),
      child: row,
    );
    return focusNode == null
        ? button
        : NinhoFocusRing(focusNode: focusNode!, child: button);
  }
}

class _LogoutConfirmationDialog extends StatefulWidget {
  const _LogoutConfirmationDialog({
    required this.viewModel,
    required this.onCancel,
  });

  final ProfileViewModel viewModel;
  final VoidCallback onCancel;

  @override
  State<_LogoutConfirmationDialog> createState() =>
      _LogoutConfirmationDialogState();
}

class _LogoutConfirmationDialogState extends State<_LogoutConfirmationDialog> {
  final FocusNode _ficarFocusNode = FocusNode(debugLabel: 'ficar');
  final FocusNode _sairDaContaFocusNode = FocusNode(
    debugLabel: 'sair-da-conta',
  );
  final FocusNode _tentarNovamenteFocusNode = FocusNode(
    debugLabel: 'tentar-novamente',
  );
  final FocusNode _voltarFocusNode = FocusNode(debugLabel: 'voltar');

  @override
  void dispose() {
    _ficarFocusNode.dispose();
    _sairDaContaFocusNode.dispose();
    _tentarNovamenteFocusNode.dispose();
    _voltarFocusNode.dispose();
    super.dispose();
  }

  bool get _canCancel => !widget.viewModel.isProcessing;

  void _cancel() {
    if (!_canCancel) return;
    Navigator.of(context).pop();
    widget.onCancel();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final isProcessing = viewModel.isProcessing;
        final isFailure = viewModel.isFailure;
        final isSuccess = viewModel.isSuccess;
        final canSubmit = viewModel.canSubmit;

        return PopScope<void>(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _cancel();
          },
          child: CallbackShortcuts(
            bindings: <ShortcutActivator, VoidCallback>{
              const SingleActivator(LogicalKeyboardKey.escape): _cancel,
            },
            child: Focus(
              child: Semantics(
                blockUserActions: isProcessing,
                child: Semantics(
                  label: 'Sair da conta?',
                  hint: 'Sua sessão será encerrada.',
                  child: Dialog(
                    semanticsRole: ui.SemanticsRole.dialog,
                    insetPadding: const EdgeInsets.all(AppSpacing.lg),
                    child: SafeArea(
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  'Sair da conta?',
                                  style: theme.textTheme.headlineSmall,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                'Sua sessão será encerrada.',
                                style: theme.textTheme.bodyMedium,
                              ),
                              if (isSuccess) ...[
                                const SizedBox(height: AppSpacing.md),
                                Semantics(
                                  role: ui.SemanticsRole.status,
                                  child: Text(
                                    viewModel.successMessage,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                              if (isFailure) ...[
                                const SizedBox(height: AppSpacing.md),
                                Semantics(
                                  role: ui.SemanticsRole.alert,
                                  child: Text(
                                    viewModel.failureMessage,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.error,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.lg),
                              OverflowBar(
                                spacing: AppSpacing.sm,
                                overflowSpacing: AppSpacing.sm,
                                alignment: MainAxisAlignment.end,
                                children: [
                                  if (isFailure) ...[
                                    NinhoFocusRing(
                                      focusNode: _tentarNovamenteFocusNode,
                                      borderRadius: AppRadius.md,
                                      child: NinhoButton(
                                        label: 'Tentar novamente',
                                        focusNode: _tentarNovamenteFocusNode,
                                        autofocus: true,
                                        onPressed:
                                            canSubmit ? viewModel.signOut : null,
                                      ),
                                    ),
                                    NinhoFocusRing(
                                      focusNode: _voltarFocusNode,
                                      borderRadius: AppRadius.md,
                                      child: NinhoButton(
                                        label: 'Voltar',
                                        variant: NinhoButtonVariant.secondary,
                                        focusNode: _voltarFocusNode,
                                        onPressed: _canCancel ? _cancel : null,
                                      ),
                                    ),
                                  ] else ...[
                                    NinhoFocusRing(
                                      focusNode: _ficarFocusNode,
                                      borderRadius: AppRadius.md,
                                      child: NinhoButton(
                                        label: 'Ficar',
                                        variant: NinhoButtonVariant.secondary,
                                        focusNode: _ficarFocusNode,
                                        autofocus: true,
                                        onPressed: _canCancel ? _cancel : null,
                                      ),
                                    ),
                                    NinhoFocusRing(
                                      focusNode: _sairDaContaFocusNode,
                                      borderRadius: AppRadius.md,
                                      child: Semantics(
                                        role: isProcessing
                                            ? ui.SemanticsRole.loadingSpinner
                                            : null,
                                        child: NinhoButton(
                                          label: isProcessing
                                              ? 'Saindo...'
                                              : 'Sair da conta',
                                          focusNode: _sairDaContaFocusNode,
                                          onPressed:
                                              canSubmit ? viewModel.signOut : null,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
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
          ),
        );
      },
    );
  }
}

/// Confirmação de exclusão de dados (LGPD), seguindo o padrão do diálogo
/// de logout: modal, sem fechar por toque fora, Esc cancela, foco inicial
/// na opção segura e mensagens humanas de sucesso e falha.
class _DeletionConfirmationDialog extends StatefulWidget {
  const _DeletionConfirmationDialog({
    required this.viewModel,
    required this.title,
    required this.description,
    required this.confirmLabel,
    required this.processingLabel,
    required this.onConfirm,
    required this.onDismissed,
  });

  final ProfileViewModel viewModel;
  final String title;
  final String description;
  final String confirmLabel;
  final String processingLabel;
  final Future<void> Function() onConfirm;
  final VoidCallback onDismissed;

  @override
  State<_DeletionConfirmationDialog> createState() =>
      _DeletionConfirmationDialogState();
}

class _DeletionConfirmationDialogState
    extends State<_DeletionConfirmationDialog> {
  final FocusNode _cancelFocusNode = FocusNode(debugLabel: 'cancelar-exclusao');
  final FocusNode _confirmFocusNode = FocusNode(
    debugLabel: 'confirmar-exclusao',
  );
  final FocusNode _retryFocusNode = FocusNode(
    debugLabel: 'tentar-novamente-exclusao',
  );
  final FocusNode _backFocusNode = FocusNode(debugLabel: 'voltar-exclusao');

  @override
  void dispose() {
    _cancelFocusNode.dispose();
    _confirmFocusNode.dispose();
    _retryFocusNode.dispose();
    _backFocusNode.dispose();
    super.dispose();
  }

  bool get _canCancel =>
      !widget.viewModel.isProcessing && !widget.viewModel.isCleanupPending;

  void _cancel() {
    if (!_canCancel) return;
    Navigator.of(context).pop();
    widget.onDismissed();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final isProcessing = viewModel.isProcessing;
        final isFailure = viewModel.isFailure;
        final isSuccess = viewModel.isSuccess;
        final isCleanupPending = viewModel.isCleanupPending;
        final canSubmit = viewModel.canSubmit;

        return PopScope<void>(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _cancel();
          },
          child: CallbackShortcuts(
            bindings: <ShortcutActivator, VoidCallback>{
              const SingleActivator(LogicalKeyboardKey.escape): _cancel,
            },
            child: Focus(
              child: Semantics(
                blockUserActions: isProcessing,
                child: Semantics(
                  label: widget.title,
                  hint: widget.description,
                  child: Dialog(
                    semanticsRole: ui.SemanticsRole.dialog,
                    insetPadding: const EdgeInsets.all(AppSpacing.lg),
                    child: SafeArea(
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  widget.title,
                                  style: theme.textTheme.headlineSmall,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                widget.description,
                                style: theme.textTheme.bodyMedium,
                              ),
                              if (isSuccess) ...[
                                const SizedBox(height: AppSpacing.md),
                                Semantics(
                                  role: ui.SemanticsRole.status,
                                  child: Text(
                                    viewModel.successMessage,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                              if (isFailure) ...[
                                const SizedBox(height: AppSpacing.md),
                                Semantics(
                                  role: ui.SemanticsRole.alert,
                                  child: Text(
                                    viewModel.failureMessage,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.error,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.lg),
                              OverflowBar(
                                spacing: AppSpacing.sm,
                                overflowSpacing: AppSpacing.sm,
                                alignment: MainAxisAlignment.end,
                                children: [
                                  if (isFailure) ...[
                                    NinhoFocusRing(
                                      focusNode: _retryFocusNode,
                                      borderRadius: AppRadius.md,
                                      child: NinhoButton(
                                        label: isCleanupPending
                                            ? 'Concluir limpeza'
                                            : 'Tentar novamente',
                                        focusNode: _retryFocusNode,
                                        autofocus: true,
                                        onPressed: isCleanupPending
                                            ? viewModel.retryAccountCleanup
                                            : canSubmit
                                            ? widget.onConfirm
                                            : null,
                                      ),
                                    ),
                                    if (!isCleanupPending)
                                      NinhoFocusRing(
                                        focusNode: _backFocusNode,
                                        borderRadius: AppRadius.md,
                                        child: NinhoButton(
                                          label: 'Voltar',
                                          variant: NinhoButtonVariant.secondary,
                                          focusNode: _backFocusNode,
                                          onPressed: _canCancel ? _cancel : null,
                                        ),
                                      ),
                                  ] else if (isSuccess) ...[
                                    NinhoFocusRing(
                                      focusNode: _backFocusNode,
                                      borderRadius: AppRadius.md,
                                      child: NinhoButton(
                                        label: 'Voltar',
                                        variant: NinhoButtonVariant.secondary,
                                        focusNode: _backFocusNode,
                                        autofocus: true,
                                        onPressed: _cancel,
                                      ),
                                    ),
                                  ] else ...[
                                    NinhoFocusRing(
                                      focusNode: _cancelFocusNode,
                                      borderRadius: AppRadius.md,
                                      child: NinhoButton(
                                        label: 'Cancelar',
                                        variant: NinhoButtonVariant.secondary,
                                        focusNode: _cancelFocusNode,
                                        autofocus: true,
                                        onPressed: _canCancel ? _cancel : null,
                                      ),
                                    ),
                                    NinhoFocusRing(
                                      focusNode: _confirmFocusNode,
                                      borderRadius: AppRadius.md,
                                      child: Semantics(
                                        role: isProcessing
                                            ? ui.SemanticsRole.loadingSpinner
                                            : null,
                                        child: NinhoButton(
                                          label: isProcessing
                                              ? (viewModel.isRetryingCleanup
                                                    ? 'Concluindo limpeza...'
                                                    : widget.processingLabel)
                                              : widget.confirmLabel,
                                          focusNode: _confirmFocusNode,
                                          onPressed: canSubmit
                                              ? () => widget.onConfirm()
                                              : null,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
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
          ),
        );
      },
    );
  }
}

class AccountCleanupScreen extends StatelessWidget {
  const AccountCleanupScreen({super.key, required this.viewModel});

  final ProfileViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(title: const Text('Limpeza pendente')),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
                child: NinhoCard(
                  child: ListenableBuilder(
                    listenable: viewModel,
                    builder: (context, _) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            viewModel.isSuccess
                                ? viewModel.successMessage
                                : viewModel.isProcessing
                                ? 'Removendo os dados deste aparelho...'
                                : ProfileViewModel.cleanupPendingMessage,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        NinhoButton(
                          label: 'Concluir limpeza',
                          autofocus: true,
                          onPressed: viewModel.isCleanupPending
                              ? viewModel.retryAccountCleanup
                              : null,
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
