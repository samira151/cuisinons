import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../cubits/cooking_timer_cubit.dart';
import '../utils/french_labels.dart';

/// Minuteur circulaire avec animation explicite ([AnimationController]).
/// Conserve une annonce [Semantics] lisible par le lecteur d'écran.
class CircularTimerWidget extends StatefulWidget {
  const CircularTimerWidget({
    super.key,
    required this.timerState,
    required this.onToggle,
    required this.onReset,
    required this.onAddThirtySeconds,
    this.onPickDuration,
  });

  final CookingTimerState timerState;
  final VoidCallback onToggle;
  final VoidCallback onReset;
  final VoidCallback onAddThirtySeconds;
  final VoidCallback? onPickDuration;

  @override
  State<CircularTimerWidget> createState() => _CircularTimerWidgetState();
}

class _CircularTimerWidgetState extends State<CircularTimerWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late double _startProgress;
  late double _endProgress;

  @override
  void initState() {
    super.initState();
    _startProgress = widget.timerState.progress;
    _endProgress = widget.timerState.progress;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      value: 1.0,
    );
  }

  @override
  void didUpdateWidget(covariant CircularTimerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldProgress = oldWidget.timerState.progress;
    final newProgress = widget.timerState.progress;
    if ((oldProgress - newProgress).abs() > 0.0001) {
      _startProgress = oldProgress;
      _endProgress = newProgress;
      _controller
        ..duration = widget.timerState.isRunning
            ? const Duration(milliseconds: 900)
            : const Duration(milliseconds: 280)
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final timerState = widget.timerState;
    final remaining = Duration(seconds: timerState.remainingSeconds);
    final formattedTime = FrenchLabels.formatDuration(remaining);
    final spokenDuration = FrenchLabels.formatDurationSemantics(remaining);

    final statusText = timerState.isCompleted
        ? 'Minuteur terminé !'
        : timerState.isRunning
            ? 'En cours'
            : 'En pause';

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      elevation: 0,
      color: timerState.isCompleted
          ? colorScheme.tertiaryContainer
          : colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: timerState.isCompleted
              ? colorScheme.tertiary
              : colorScheme.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Semantics(
              label: 'Minuteur : $spokenDuration restantes, $statusText',
              liveRegion: timerState.isCompleted,
              child: SizedBox(
                width: 76,
                height: 76,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final currentProgress = _startProgress +
                        (_endProgress - _startProgress) *
                            Curves.easeOut.transform(_controller.value);
                    return CustomPaint(
                      painter: _RingPainter(
                        progress: currentProgress,
                        trackColor: colorScheme.surfaceContainerHighest,
                        progressColor: timerState.isCompleted
                            ? colorScheme.tertiary
                            : colorScheme.primary,
                      ),
                      child: child,
                    );
                  },
                  child: Center(
                    child: Text(
                      formattedTime,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    timerState.isCompleted
                        ? 'Temps écoulé !'
                        : 'Minuteur de cuisson',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    statusText,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: widget.onToggle,
                        icon: Icon(
                          timerState.isRunning
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                        ),
                        label: Text(
                          timerState.isRunning ? 'Pause' : 'Démarrer',
                        ),
                      ),
                      IconButton.outlined(
                        tooltip: 'Ajouter 30 secondes',
                        onPressed: widget.onAddThirtySeconds,
                        icon: const Icon(Icons.more_time_rounded),
                      ),
                      IconButton.outlined(
                        tooltip: 'Réinitialiser le minuteur',
                        onPressed: widget.onReset,
                        icon: const Icon(Icons.replay_rounded),
                      ),
                      if (widget.onPickDuration != null)
                        IconButton.outlined(
                          tooltip: 'Choisir une durée',
                          onPressed: widget.onPickDuration,
                          icon: const Icon(Icons.timer_outlined),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 6.5;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
    if (sweepAngle > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweepAngle,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.trackColor != trackColor;
  }
}
