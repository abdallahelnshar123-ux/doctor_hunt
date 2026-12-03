import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../generated/translations.g.dart';
import '../utils/dialog_utils.dart';

class UnsavedChangesPopScope extends StatelessWidget {
  const UnsavedChangesPopScope({
    super.key,
    required this.hasChanges,
    required this.onSave,
    required this.child,
  });

  final ValueNotifier<bool> hasChanges;
  final VoidCallback onSave;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: hasChanges,
      builder: (context, dirty, childWidget) {
        return PopScope(
          canPop: !dirty,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            _showUnsavedChangesDialog(context);
          },
          child: childWidget!,
        );
      },
      child: child,
    );
  }

  void _showUnsavedChangesDialog(BuildContext context) {
    DialogUtils.showMessage(
      context: context,
      title: t.core.dialogs.unsavedChanges,
      message: t.core.dialogs.saveChangesConfirmation,
      posActionText: t.core.dialogs.save,
      posAction: onSave,
      negActionText: t.core.dialogs.discard,
      negAction: () {
        hasChanges.value = false;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted && context.canPop()) {
            context.pop();
          }
        });
      },
    );
  }
}
