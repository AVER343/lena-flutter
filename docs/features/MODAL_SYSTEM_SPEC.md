# Modal System Strategy

This document outlines how to handle application-wide modals (Alerts, Confirmations) in Flutter, replacing the Electron `ModalContext`.

## 1. 🎯 Objectives

-   **Consistency**: Modals must match the app's custom theme (Dark/Light).
-   **Simplicity**: Easy to invoke from anywhere (Screens, Controllers) without passing `BuildContext` excessively deep if possible, or by using a global key/context approach properly.
-   **Non-blocking**: Must be async (`await confirm(...)`).

## 2. 🛠️ Implementation

### 2.1 Service / Utility Class

Create a `DialogService` or helper functions in `lib/core/utils/dialogs.dart`.

```dart
// lib/core/utils/dialogs.dart

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmText = 'Confirm',
  String cancelText = 'Cancel',
  bool isDanger = false,
}) async {
  // Uses showGeneralDialog or showDialog with custom AppCard widget
}

Future<void> showAlertDialog(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  // Simpler version with single 'OK' button
}
```

### 2.2 Reusable Widget: `AppDialog`

**Location**: `lib/core/widgets/app_dialog.dart`

**Features**:
-   **Translucent Backdrop**: Black with `0.5` opacity.
-   **Animation**: `ScaleTransition` + `FadeTransition` on entry.
-   **Visuals**:
    -   Rounded corners (`radiusLg`).
    -   Surface color background.
    -   Title text style (`headlineSmall`).
    -   Content text style (`bodyMedium`).
    -   Actions row (Cancel button (Ghost), Confirm button (Primary/Danger)).

## 3. 🧩 Migration Examples

### Electron (React)
```typescript
const isConfirmed = await confirm({
    title: 'Delete Chat?',
    message: 'Action cannot be undone.',
    variant: 'danger'
});
```

### Flutter
```dart
final isConfirmed = await showConfirmDialog(
  context,
  title: 'Delete Chat?',
  message: 'Action cannot be undone.',
  isDanger: true,
);

if (isConfirmed) {
  // Proceed
}
```

## 4. 📝 Usage Areas

1.  **Delete Chat**: Confirm deletion in History Sidebar.
2.  **Delete Memory**: Confirm deletion in Memory Page.
3.  **Clear History**: Confirm "Clear All" in Settings.
4.  **System Prompt**: Alert on validation errors.
