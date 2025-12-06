import 'package:flutter/material.dart';
import '../../config/router/app_router.dart';
import '../widgets/app_dialog.dart';

class ModalService {
  static Future<bool?> showConfirmation({
    required String title,
    required String message,
    String confirmText = 'Confirm',
    String? cancelText = 'Cancel',
    bool isDanger = false,
  }) async {
    final context = rootNavigatorKey.currentState?.context;
    if (context == null) return null;

    return showDialog<bool>(
      context: context,
      builder: (context) => AppDialog(
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        isDanger: isDanger,
        onConfirm: () => Navigator.of(context).pop(true),
        onCancel: () => Navigator.of(context).pop(false),
      ),
    );
  }

  static Future<T?> showCustom<T>({
    required WidgetBuilder builder,
    bool barrierDismissible = true,
  }) async {
    final context = rootNavigatorKey.currentState?.context;
    if (context == null) return null;

    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: builder,
    );
  }
}
