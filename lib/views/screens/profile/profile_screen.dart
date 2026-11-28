import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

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

  @override
  void dispose() {
    _logoutFocusNode.dispose();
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

  void _restoreLogoutFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _logoutFocusNode.requestFocus();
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
