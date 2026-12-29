import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// État du minuteur partagé entre toutes les pages du mode cuisine.
class CookingTimerState extends Equatable {
  const CookingTimerState({
    this.totalSeconds = 60,
    this.remainingSeconds = 60,
    this.isRunning = false,
    this.isCompleted = false,
  });

  final int totalSeconds;
  final int remainingSeconds;
  final bool isRunning;
  final bool isCompleted;

  double get progress {
    if (totalSeconds <= 0) {
      return 0;
    }
    return (remainingSeconds / totalSeconds).clamp(0.0, 1.0);
  }

  CookingTimerState copyWith({
    int? totalSeconds,
    int? remainingSeconds,
    bool? isRunning,
    bool? isCompleted,
  }) {
    return CookingTimerState(
      totalSeconds: totalSeconds ?? this.totalSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isRunning: isRunning ?? this.isRunning,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => [
        totalSeconds,
        remainingSeconds,
        isRunning,
        isCompleted,
      ];
}

/// Cubit conservé au-dessus du [PageView] pour que le minuteur
/// continue de tourner lorsque l'utilisateur change d'étape.
class CookingTimerCubit extends Cubit<CookingTimerState> {
  CookingTimerCubit({int initialSeconds = 60})
      : super(
          CookingTimerState(
            totalSeconds: initialSeconds > 0 ? initialSeconds : 60,
            remainingSeconds: initialSeconds > 0 ? initialSeconds : 60,
          ),
        );

  Timer? _ticker;

  void setDuration(Duration duration) {
    final seconds = duration.inSeconds.clamp(1, 10800);
    _stopTicker();
    emit(
      CookingTimerState(
        totalSeconds: seconds,
        remainingSeconds: seconds,
      ),
    );
  }

  void start() {
    if (state.isRunning) {
      return;
    }
    var remaining = state.remainingSeconds;
    if (remaining <= 0) {
      remaining = state.totalSeconds;
    }
    emit(
      state.copyWith(
        remainingSeconds: remaining,
        isRunning: true,
        isCompleted: false,
      ),
    );
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final next = state.remainingSeconds - 1;
      if (next <= 0) {
        _stopTicker();
        emit(
          state.copyWith(
            remainingSeconds: 0,
            isRunning: false,
            isCompleted: true,
          ),
        );
      } else {
        emit(state.copyWith(remainingSeconds: next));
      }
    });
  }

  void pause() {
    _stopTicker();
    if (state.isRunning) {
      emit(state.copyWith(isRunning: false));
    }
  }

  void toggle() {
    if (state.isRunning) {
      pause();
    } else {
      start();
    }
  }

  void reset() {
    _stopTicker();
    emit(
      CookingTimerState(
        totalSeconds: state.totalSeconds,
        remainingSeconds: state.totalSeconds,
      ),
    );
  }

  void addSeconds(int delta) {
    final nextRemaining = (state.remainingSeconds + delta).clamp(1, 10800);
    final nextTotal =
        nextRemaining > state.totalSeconds ? nextRemaining : state.totalSeconds;
    emit(
      state.copyWith(
        totalSeconds: nextTotal,
        remainingSeconds: nextRemaining,
        isCompleted: false,
      ),
    );
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  @override
  Future<void> close() {
    _stopTicker();
    return super.close();
  }
}
