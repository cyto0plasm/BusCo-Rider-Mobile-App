import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

enum FlashType { success, error, info }

class FlashState {
  final String message;
  final FlashType type;
  final bool visible;
  final int count;
  final int durationMs;

  const FlashState({
    this.message = '',
    this.type = FlashType.info,
    this.visible = false,
    this.count = 1,
    this.durationMs = 3500,
  });

  FlashState copyWith({
    String? message,
    FlashType? type,
    bool? visible,
    int? count,
    int? durationMs,
  }) {
    return FlashState(
      message: message ?? this.message,
      type: type ?? this.type,
      visible: visible ?? this.visible,
      count: count ?? this.count,
      durationMs: durationMs ?? this.durationMs,
    );
  }
}

class FlashCubit extends Cubit<FlashState> {
  FlashCubit() : super(const FlashState());

  Timer? _hideTimer;

  void show(FlashType type, String message, {int durationMs = 3500}) {
    _hideTimer?.cancel();

    final isSame = state.type == type &&
        state.message == message &&
        state.visible;

    emit(state.copyWith(
      message: message,
      type: type,
      visible: true,
      durationMs: durationMs,
      count: isSame ? state.count + 1 : 1,
    ));

    _hideTimer = Timer(Duration(milliseconds: durationMs), hide);
  }

  void success(String message, {int durationMs = 3500}) =>
      show(FlashType.success, message, durationMs: durationMs);

  void error(String message, {int durationMs = 4000}) =>
      show(FlashType.error, message, durationMs: durationMs);

  void info(String message, {int durationMs = 3500}) =>
      show(FlashType.info, message, durationMs: durationMs);

  void hide() {
    _hideTimer?.cancel();
    emit(state.copyWith(visible: false));
  }

  @override
  Future<void> close() async {
    _hideTimer?.cancel();
    return super.close();
  }
}