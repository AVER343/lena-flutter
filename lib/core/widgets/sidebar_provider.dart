import 'package:flutter_riverpod/flutter_riverpod.dart';

// -----------------------------------------------------------------------------
// SIDEBAR STATE
// -----------------------------------------------------------------------------

/// Controls the visibility of the secondary sidebar (middle panel).
class SidebarController extends StateNotifier<bool> {
  SidebarController() : super(true); // Default open

  void toggle() => state = !state;
  void open() => state = true;
  void close() => state = false;
}

final sidebarProvider = StateNotifierProvider<SidebarController, bool>((ref) {
  return SidebarController();
});
