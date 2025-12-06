import 'package:flutter/material.dart';
import '../widgets/app_dialog.dart';

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmText = 'Confirm',
  String cancelText = 'Cancel',
  bool isDanger = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black54,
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

  return result ?? false;
}

Future<void> showAlertDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmText = 'OK',
}) async {
  await showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black54,
    builder: (context) => AppDialog(
      title: title,
      message: message,
      confirmText: confirmText,
      // No cancel text implies single action
      onConfirm: () => Navigator.of(context).pop(),
      isDanger: false,
    ),
  );
}
