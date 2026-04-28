import 'package:flutter/material.dart';

class BottomBarVisibilityController {
  BottomBarVisibilityController({required this.controller}) {
    controller.addListener(_onScroll);
  }

  final ScrollController controller;
  final ValueNotifier<bool> visible = ValueNotifier(true);

  double _lastOffset = 0;
  bool _disposed = false;

  void _onScroll() {
    if (_disposed) return;
    if (!controller.hasClients) return;

    final offset = controller.position.pixels;

    // scroll down → hide
    if (offset > _lastOffset && offset > 80) {
      if (visible.value) visible.value = false;
    }

    // scroll up → show
    if (offset < _lastOffset - 5) {
      if (!visible.value) visible.value = true;
    }

    _lastOffset = offset;
  }

  void dispose() {
    _disposed = true;
    controller.removeListener(_onScroll);
    visible.dispose();
  }
}