part of 'profile_screen.dart';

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
  final FocusNode _stayFocus = FocusNode(debugLabel: 'ficar');
  final FocusNode _signOutFocus = FocusNode(debugLabel: 'sair-da-conta');
  final FocusNode _retryFocus = FocusNode(debugLabel: 'tentar-novamente');
  final FocusNode _backFocus = FocusNode(debugLabel: 'voltar');

  @override
  void dispose() {
    _stayFocus.dispose();
    _signOutFocus.dispose();
    _retryFocus.dispose();
    _backFocus.dispose();
    super.dispose();
  }

  void _cancel() {
    if (widget.viewModel.isProcessing) return;
    Navigator.of(context).pop();
    widget.onCancel();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => _AccountFeedbackDialog(
        title: 'Sair da conta?',
        description: 'Sua sessão será encerrada.',
        icon: Icons.logout_rounded,
        viewModel: viewModel,
        onCancel: _cancel,
        actions: _actions(viewModel),
      ),
    );
  }

  List<Widget> _actions(ProfileViewModel viewModel) {
    final signOut = viewModel.canSubmit ? viewModel.signOut : null;
    if (viewModel.isFailure) {
      return [
        _FeedbackButton(
          label: 'Voltar',
          focusNode: _backFocus,
          secondary: true,
          onPressed: _cancel,
        ),
        _FeedbackButton(
          label: 'Tentar novamente',
          focusNode: _retryFocus,
          autofocus: true,
          onPressed: signOut,
        ),
      ];
    }

    return [
      _FeedbackButton(
        label: 'Ficar',
        focusNode: _stayFocus,
        secondary: true,
        autofocus: true,
        onPressed: viewModel.isProcessing ? null : _cancel,
      ),
      _FeedbackButton(
        label: viewModel.isProcessing ? 'Saindo...' : 'Sair da conta',
        focusNode: _signOutFocus,
        processing: viewModel.isProcessing,
        onPressed: signOut,
      ),
    ];
  }
}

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
  final FocusNode _cancelFocus = FocusNode(debugLabel: 'cancelar-exclusao');
  final FocusNode _confirmFocus = FocusNode(debugLabel: 'confirmar-exclusao');
  final FocusNode _retryFocus = FocusNode(
    debugLabel: 'tentar-novamente-exclusao',
  );
  final FocusNode _backFocus = FocusNode(debugLabel: 'voltar-exclusao');

  @override
  void dispose() {
    _cancelFocus.dispose();
    _confirmFocus.dispose();
    _retryFocus.dispose();
    _backFocus.dispose();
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
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => _AccountFeedbackDialog(
        title: widget.title,
        description: widget.description,
        icon: Icons.delete_outline_rounded,
        destructive: true,
        viewModel: viewModel,
        onCancel: _cancel,
        actions: _actions(viewModel),
      ),
    );
  }

  List<Widget> _actions(ProfileViewModel viewModel) {
    final confirm = viewModel.canSubmit ? widget.onConfirm : null;
    if (viewModel.isCleanupPending) {
      return [
        _FeedbackButton(
          label: 'Concluir limpeza',
          focusNode: _retryFocus,
          autofocus: true,
          onPressed: viewModel.retryAccountCleanup,
        ),
      ];
    }
    if (viewModel.isFailure) {
      return [
        _backButton(),
        _FeedbackButton(
          label: 'Tentar novamente',
          focusNode: _retryFocus,
          destructive: true,
          autofocus: true,
          onPressed: confirm,
        ),
      ];
    }
    if (viewModel.isSuccess) return [_backButton(autofocus: true)];

    return [
      _FeedbackButton(
        label: 'Cancelar',
        focusNode: _cancelFocus,
        secondary: true,
        autofocus: true,
        onPressed: _canCancel ? _cancel : null,
      ),
      _FeedbackButton(
        label: _confirmationLabel(viewModel),
        focusNode: _confirmFocus,
        processing: viewModel.isProcessing,
        destructive: !viewModel.isRetryingCleanup,
        onPressed: confirm,
      ),
    ];
  }

  String _confirmationLabel(ProfileViewModel viewModel) {
    if (!viewModel.isProcessing) return widget.confirmLabel;
    return viewModel.isRetryingCleanup
        ? 'Concluindo limpeza...'
        : widget.processingLabel;
  }

  Widget _backButton({bool autofocus = false}) => _FeedbackButton(
    label: 'Voltar',
    focusNode: _backFocus,
    secondary: true,
    autofocus: autofocus,
    onPressed: _canCancel ? _cancel : null,
  );
}

class _AccountFeedbackDialog extends StatelessWidget {
  const _AccountFeedbackDialog({
    required this.title,
    required this.description,
    required this.icon,
    required this.viewModel,
    required this.onCancel,
    required this.actions,
    this.destructive = false,
  });

  final String title;
  final String description;
  final IconData icon;
  final ProfileViewModel viewModel;
  final VoidCallback onCancel;
  final List<Widget> actions;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onCancel();
      },
      child: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.escape): onCancel,
        },
        child: Focus(
          child: Semantics(
            blockUserActions: viewModel.isProcessing,
            child: Semantics(
              label: title,
              hint: description,
              child: Dialog(
                semanticsRole: ui.SemanticsRole.dialog,
                insetPadding: const EdgeInsets.all(AppSpacing.lg),
                constraints: const BoxConstraints(maxWidth: 432),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  side: MediaQuery.highContrastOf(context)
                      ? BorderSide(color: colors.outline, width: 2)
                      : BorderSide.none,
                ),
                child: SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: _content(theme),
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

  List<Widget> _content(ThemeData theme) => [
    _FeedbackIcon(icon: icon, destructive: destructive),
    const SizedBox(height: AppSpacing.md),
    Semantics(
      header: true,
      child: Text(title, style: theme.textTheme.headlineSmall),
    ),
    const SizedBox(height: AppSpacing.xs),
    Text(description, style: theme.textTheme.bodyMedium),
    if (viewModel.isSuccess) ...[
      const SizedBox(height: AppSpacing.md),
      Semantics(
        role: ui.SemanticsRole.status,
        child: Text(
          viewModel.successMessage,
          style: theme.textTheme.bodyMedium,
        ),
      ),
    ],
    if (viewModel.isFailure) ...[
      const SizedBox(height: AppSpacing.md),
      _AccountFeedbackError(message: viewModel.failureMessage),
    ],
    const SizedBox(height: AppSpacing.lg),
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: actions,
    ),
  ];
}

class _FeedbackIcon extends StatelessWidget {
  const _FeedbackIcon({required this.icon, this.destructive = false});

  final IconData icon;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: destructive
                ? colors.errorContainer
                : colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Icon(
              icon,
              color: destructive ? colors.onErrorContainer : colors.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountFeedbackError extends StatelessWidget {
  const _AccountFeedbackError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      role: ui.SemanticsRole.alert,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Icon(
                  Icons.error_outline_rounded,
                  color: colors.onErrorContainer,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedbackButton extends StatelessWidget {
  const _FeedbackButton({
    required this.label,
    required this.focusNode,
    required this.onPressed,
    this.secondary = false,
    this.destructive = false,
    this.autofocus = false,
    this.processing = false,
  });

  final String label;
  final FocusNode focusNode;
  final VoidCallback? onPressed;
  final bool secondary;
  final bool destructive;
  final bool autofocus;
  final bool processing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final style = FilledButtonTheme.of(context).style;
    final button = NinhoButton(
      label: label,
      focusNode: focusNode,
      autofocus: autofocus,
      variant: secondary
          ? NinhoButtonVariant.secondary
          : NinhoButtonVariant.primary,
      onPressed: onPressed,
    );
    return NinhoFocusRing(
      key: ObjectKey(focusNode),
      focusNode: focusNode,
      borderRadius: MediaQuery.highContrastOf(context)
          ? AppRadius.md
          : AppRadius.full,
      child: Semantics(
        role: processing ? ui.SemanticsRole.loadingSpinner : null,
        child: destructive && onPressed != null
            ? FilledButtonTheme(
                data: FilledButtonThemeData(
                  style: (style ?? const ButtonStyle()).copyWith(
                    backgroundColor: WidgetStatePropertyAll(colors.error),
                    foregroundColor: WidgetStatePropertyAll(colors.onError),
                  ),
                ),
                child: button,
              )
            : button,
      ),
    );
  }
}

class AccountCleanupScreen extends StatelessWidget {
  const AccountCleanupScreen({super.key, required this.viewModel});

  final ProfileViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PopScope<void>(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 72,
          automaticallyImplyLeading: false,
          backgroundColor: colors.surfaceContainerLowest,
          surfaceTintColor: Colors.transparent,
          title: const Text('Limpeza pendente', maxLines: 2),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: MediaQuery.highContrastOf(context)
                        ? Border.all(color: colors.outline, width: 2)
                        : null,
                  ),
                  child: ListenableBuilder(
                    listenable: viewModel,
                    builder: (context, _) =>
                        _CleanupContent(viewModel: viewModel),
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

class _CleanupContent extends StatelessWidget {
  const _CleanupContent({required this.viewModel});

  final ProfileViewModel viewModel;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _FeedbackIcon(icon: Icons.phone_android_rounded),
        const SizedBox(height: AppSpacing.md),
        Semantics(
          liveRegion: true,
          child: Text(_message, style: Theme.of(context).textTheme.bodyMedium),
        ),
        const SizedBox(height: AppSpacing.lg),
        NinhoButton(
          label: 'Concluir limpeza',
          icon: Icons.refresh_rounded,
          autofocus: true,
          onPressed: viewModel.isCleanupPending
              ? viewModel.retryAccountCleanup
              : null,
        ),
      ],
    ),
  );

  String get _message {
    if (viewModel.isSuccess) return viewModel.successMessage;
    if (viewModel.isProcessing) return 'Removendo os dados deste aparelho...';
    return ProfileViewModel.cleanupPendingMessage;
  }
}
