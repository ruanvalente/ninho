import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/child_profile_setup_origin.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/ninho_focus_ring.dart';
import '../../../core/design_system/tokens.dart';
import '../../../viewmodels/profile_view_model.dart';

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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Perfil'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
              child: NinhoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.child_care_outlined),
                      title: const Text('Perfil da criança'),
                      onTap: () =>
                          Navigator.of(context).pushNamed('/perfil-crianca'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.accessibility_new_outlined),
                      title: const Text('Preferências/Acessibilidade'),
                      onTap: () => Navigator.of(context).pushNamed(
                        '/preferencias-sensoriais',
                        arguments: ChildProfileSetupOrigin.profile,
                      ),
                    ),
                    const _UpcomingSetting(
                      label: 'Notificações',
                      icon: Icons.notifications_none,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Semantics(
                      header: true,
                      child: Text(
                        'PRIVACIDADE E DADOS',
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    NinhoButton(
                      label: 'Termos de uso',
                      icon: Icons.description_outlined,
                      variant: NinhoButtonVariant.secondary,
                      onPressed: () => Navigator.of(
                        context,
                        rootNavigator: true,
                      ).pushNamed('/termos-de-uso'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    NinhoButton(
                      label: 'Política de privacidade',
                      icon: Icons.privacy_tip_outlined,
                      variant: NinhoButtonVariant.secondary,
                      onPressed: () => Navigator.of(
                        context,
                        rootNavigator: true,
                      ).pushNamed('/politica-de-privacidade'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    NinhoFocusRing(
                      focusNode: _deleteChildDataFocusNode,
                      borderRadius: AppRadius.md,
                      child: NinhoButton(
                        label: 'Excluir dados da criança',
                        icon: Icons.delete_outline,
                        variant: NinhoButtonVariant.secondary,
                        focusNode: _deleteChildDataFocusNode,
                        onPressed: _openDeleteChildDataConfirmation,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    NinhoFocusRing(
                      focusNode: _deleteAccountFocusNode,
                      borderRadius: AppRadius.md,
                      child: NinhoButton(
                        label: 'Excluir conta',
                        icon: Icons.person_remove_outlined,
                        variant: NinhoButtonVariant.secondary,
                        focusNode: _deleteAccountFocusNode,
                        onPressed: _openDeleteAccountConfirmation,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const _UpcomingSetting(
                      label: 'Segurança',
                      icon: Icons.lock_outline,
                    ),
                    const _UpcomingSetting(
                      label: 'Ajuda',
                      icon: Icons.help_outline,
                    ),
                    const _UpcomingSetting(
                      label: 'Sobre',
                      icon: Icons.info_outline,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Semantics(
                      header: true,
                      child: Text('CONTA', style: theme.textTheme.labelMedium),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    NinhoFocusRing(
                      focusNode: _logoutFocusNode,
                      borderRadius: AppRadius.md,
                      child: NinhoButton(
                        label: 'Sair',
                        icon: Icons.logout_outlined,
                        variant: NinhoButtonVariant.secondary,
                        focusNode: _logoutFocusNode,
                        onPressed: _openLogoutConfirmation,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UpcomingSetting extends StatelessWidget {
  const _UpcomingSetting({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Semantics(
    enabled: false,
    label: '$label, Em breve',
    excludeSemantics: true,
    child: ListTile(
      enabled: false,
      leading: Icon(icon),
      title: Text(label),
      subtitle: const Text('Em breve'),
    ),
  );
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
