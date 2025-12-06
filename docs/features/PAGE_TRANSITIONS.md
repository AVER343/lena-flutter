# Page Transition Specifications

This document defines the animation and transition standards for the Flutter LENA application, ported from the Electron version’s CSS animations.

## 1. ✨ Feature Overview

The application requires smooth, professional page transitions when navigating between sections (Chat, Tasks, Memory, Settings). These transitions should mimic the native feel of high-quality mobile and desktop apps.

## 2. 🎯 Implementation Details

### Configuration (Flutter `Animate` / `Flutter_Animate` package)

We will use the `flutter_animate` package to replicate the keyframes and easing curves defined in the original CSS.

### Animation Specs

#### **Enter Animation**
- **Duration**: `250ms`
- **Opacity**: `0` → `1` (Fade In)
- **Slide**: `12px` (offset Y) → `0px` (Slide Up)
- **Scale**: `0.98` → `1.0` (Subtle Zoom In)
- **Curve**: `Curves.easeOutQuad` (approximate `cubic-bezier(0.4, 0, 0.2, 1)`)

#### **Exit Animation**
- **Duration**: `200ms`
- **Opacity**: `1` → `0` (Fade Out)
- **Slide**: `0px` → `-8px` (Offset Y Upwards)
- **Scale**: `1.0` → `0.99` (Subtle Zoom Out)
- **Curve**: `Curves.easeInQuad` (approximate `cubic-bezier(0.4, 0, 0.6, 1)`)

## 3. 🎨 Visual Effects Sequence

1.  **Navigation Event**: User taps a sidebar tab.
2.  **Exit Phase**:
    *   Current screen fades out, slides up slightly (`-8dp`), and scales down (`0.99`).
    *   Duration: `200ms`.
3.  **Enter Phase**:
    *   New screen instantly mounts but starts invisible.
    *   Fades in, slides up from (`+12dp`), and scales up from (`0.98`).
    *   Duration: `250ms`, slightly staggered after exit starts for clarity.

## 4. 🚀 Performance Considerations

-   **GPU Acceleration**: In Flutter, `FadeTransition`, `SlideTransition`, and `ScaleTransition` are hardware accelerated.
-   **Reduced Motion**: Check `MediaQuery.of(context).disableAnimations`. If true, skip transitions and swap screens instantly.

## 5. 📦 Reusable Widget

Create a wrapper widget `PageTransitionSwitcher` in `lib/shared/animations/`:

```dart
// Conceptual usage
PageTransitionSwitcher(
  child: currentScreen, // e.g., ChatScreen(), TasksScreen()
  direction: Axis.vertical, // Optional: support horizontal for sub-navigation
)
```

Usage with `GoRouter`:
Override the `pageBuilder` in `GoRoute` to use `CustomTransitionPage` applying these specific fade/slide/scale tweens.
