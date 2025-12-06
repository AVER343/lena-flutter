import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DebugOptions {
  final bool showPerformanceOverlay;
  final bool showSemanticsDebugger;
  final bool debugShowMaterialGrid;
  final bool checkerboardRasterCacheImages;
  final bool checkboardOffscreenLayers;
  final bool debugRepaintRainbowEnabled;

  const DebugOptions({
    this.showPerformanceOverlay = false,
    this.showSemanticsDebugger = false,
    this.debugShowMaterialGrid = false,
    this.checkerboardRasterCacheImages = false,
    this.checkboardOffscreenLayers = false,
    this.debugRepaintRainbowEnabled = false,
  });

  DebugOptions copyWith({
    bool? showPerformanceOverlay,
    bool? showSemanticsDebugger,
    bool? debugShowMaterialGrid,
    bool? checkerboardRasterCacheImages,
    bool? checkboardOffscreenLayers,
    bool? debugRepaintRainbowEnabled,
  }) {
    return DebugOptions(
      showPerformanceOverlay:
          showPerformanceOverlay ?? this.showPerformanceOverlay,
      showSemanticsDebugger:
          showSemanticsDebugger ?? this.showSemanticsDebugger,
      debugShowMaterialGrid:
          debugShowMaterialGrid ?? this.debugShowMaterialGrid,
      checkerboardRasterCacheImages:
          checkerboardRasterCacheImages ?? this.checkerboardRasterCacheImages,
      checkboardOffscreenLayers:
          checkboardOffscreenLayers ?? this.checkboardOffscreenLayers,
      debugRepaintRainbowEnabled:
          debugRepaintRainbowEnabled ?? this.debugRepaintRainbowEnabled,
    );
  }
}

class DebugNotifier extends StateNotifier<DebugOptions> {
  DebugNotifier() : super(const DebugOptions());

  void togglePerformanceOverlay(bool value) {
    state = state.copyWith(showPerformanceOverlay: value);
  }

  void toggleSemanticsDebugger(bool value) {
    state = state.copyWith(showSemanticsDebugger: value);
  }

  void toggleMaterialGrid(bool value) {
    state = state.copyWith(debugShowMaterialGrid: value);
  }

  void toggleRasterCacheImages(bool value) {
    state = state.copyWith(checkerboardRasterCacheImages: value);
  }

  void toggleOffscreenLayers(bool value) {
    state = state.copyWith(checkboardOffscreenLayers: value);
  }

  void toggleRepaintRainbow(bool value) {
    state = state.copyWith(debugRepaintRainbowEnabled: value);
    debugRepaintRainbowEnabled = value; // This is a global flag in rendering
  }
}

final debugProvider = StateNotifierProvider<DebugNotifier, DebugOptions>((ref) {
  return DebugNotifier();
});
