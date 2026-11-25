import 'package:material_ui/material_ui.dart';

class NinhoTextField extends StatelessWidget {
  const NinhoTextField({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.hintText,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.prefixIcon,
    this.suffixIcon,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final bool enabled;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final error = (errorText?.trim().isNotEmpty ?? false) ? errorText : null;
    final errorIcon = error == null
        ? null
        : Icon(
            Icons.error_outline,
            size: 20,
            color: Theme.of(context).colorScheme.error,
          );
    final suffix = errorIcon == null
        ? suffixIcon
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              errorIcon,
              ?suffixIcon,
            ],
          );

    return TextField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        helperText: error == null ? helperText : null,
        errorText: error,
        prefixIcon: prefixIcon,
        suffixIcon: suffix,
      ),
    );
  }
}
