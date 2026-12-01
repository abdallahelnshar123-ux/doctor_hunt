import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../generated/translations.g.dart';
import '../../features/common/auth/presentation/widgets/custom_text_password.dart';
import '../theme/app_colors.dart';
import 'validators.dart';

class DialogUtils {
  static bool _isLoadingDialogOpen = false;

  /// Shared helper method to present non-dismissible dialogs wrapped in [PopScope].
  static Future<T?> _showAppDialog<T>({
    required BuildContext context,
    required Widget child,
    bool barrierDismissible = false,
    bool canPop = false,
    bool useRootNavigator = true,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      useRootNavigator: useRootNavigator,
      builder: (context) => PopScope(canPop: canPop, child: child),
    );
  }

  /// Shared helper method to build styled action buttons for dialogs.
  static Widget _buildActionButton({
    required BuildContext context,
    required String text,
    VoidCallback? onPressed,
  }) {
    return TextButton(
      onPressed: () {
        Navigator.pop(context);
        onPressed?.call();
      },
      child: Text(text, style: context.medium16.brandPrimary.rubik),
    );
  }

  static void showLoading({required BuildContext context}) {
    if (_isLoadingDialogOpen) return;
    _isLoadingDialogOpen = true;
    _showAppDialog<void>(
      context: context,
      useRootNavigator: true,
      child: const AlertDialog(
        backgroundColor: AppColors.transparent,
        contentPadding: EdgeInsets.all(20),
        content: Center(
          child: CircularProgressIndicator(color: AppColors.brandPrimary),
        ),
      ),
    ).whenComplete(() {
      _isLoadingDialogOpen = false;
    });
  }

  static void hideLoading({required BuildContext context}) {
    if (!_isLoadingDialogOpen) return;
    _isLoadingDialogOpen = false;
    final navigator = Navigator.of(context, rootNavigator: true);
    if (navigator.canPop()) {
      navigator.pop();
    }
  }

  static void showMessage({
    required BuildContext context,
    String title = '',
    required String message,
    String? posActionText,
    VoidCallback? posAction,
    String? negActionText,
    VoidCallback? negAction,
  }) {
    final List<Widget> actions = [];
    if (negActionText != null) {
      actions.add(
        _buildActionButton(
          context: context,
          text: negActionText,
          onPressed: negAction,
        ),
      );
    }
    if (posActionText != null) {
      actions.add(
        _buildActionButton(
          context: context,
          text: posActionText,
          onPressed: posAction,
        ),
      );
    }

    _showAppDialog(
      context: context,
      child: AlertDialog(
        contentPadding: const EdgeInsets.all(20),
        title: Text(title, style: context.medium26.textTertiary.rubik),
        content: Text(message, style: context.regular16.textSecondary.rubik),
        actions: actions,
      ),
    );

    FocusManager.instance.primaryFocus?.unfocus();
  }

  static Future<String?> showPasswordDialog({
    required BuildContext context,
    String title = '',
    required String message,
    String? confirmText,
    String? cancelText,
  }) {
    return _showAppDialog<String>(
      context: context,
      child: _PasswordDialogContent(
        title: title,
        message: message,
        confirmText: confirmText ?? t.core.dialogs.confirm,
        cancelText: cancelText ?? t.core.dialogs.cancel,
      ),
    );
  }
}

class _PasswordDialogContent extends HookWidget {
  final String title;
  final String message;
  final String confirmText;
  final String cancelText;

  const _PasswordDialogContent({
    required this.title,
    required this.message,
    required this.confirmText,
    required this.cancelText,
  });

  @override
  Widget build(BuildContext context) {
    final passwordController = useTextEditingController();
    final formKey = useMemoized(() => GlobalKey<FormState>());

    return AlertDialog(
      contentPadding: const EdgeInsets.all(20),
      title: Text(title, style: context.regular16.brandPrimary.rubik),
      content: Form(
        key: formKey,
        child: Column(
          spacing: 15,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, style: context.regular14.brandPrimary.rubik),
            CustomTextPassword(
              controller: passwordController,
              validator: Validators.password,
            ),
          ],
        ),
      ),
      actions: [
        DialogUtils._buildActionButton(context: context, text: cancelText),
        TextButton(
          onPressed: () {
            if (formKey.currentState!.validate()) {
              Navigator.pop(context, passwordController.text.trim());
            }
          },
          child: Text(confirmText, style: context.regular16.brandPrimary.rubik),
        ),
      ],
    );
  }
}
