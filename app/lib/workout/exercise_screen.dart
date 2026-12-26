import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/device.dart';
import '../design/rep_wave.dart';
import '../design/theme.dart';
import '../figure/exercise_figure.dart';
import '../l10n/app_localizations.dart';
import 'exercise.dart';
import 'exercise_run.dart';
import 'counting_menu.dart';
import 'voice_command.dart';
import 'workout_settings.dart';

/// Shows how an exercise is done and counts it; swipe to move between them.
class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({
    super.key,
    required this.initial,
    required this.settings,
  });

  final int initial;
  final WorkoutSettings settings;

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen>
    with TickerProviderStateMixin {
  late final _pages = PageController(initialPage: widget.initial);
  late int _current = widget.initial;
  late final _runs = [
    for (final step in defaultWorkout)
      ExerciseRun(vsync: this, step: step, settings: widget.settings)
        ..addListener(_onRunChanged),
  ];
  late final AppLifecycleListener _lifecycle;

  bool _voiceSupported = false;
  bool _hearing = false;
  StreamSubscription<Heard?>? _voice;

  ExerciseRun get _run => _runs[_current];

  @override
  void initState() {
    super.initState();
    widget.settings.addListener(_onSettingsChanged);
    _lifecycle = AppLifecycleListener(
      onHide: () {
        _run.pause();
        _stopListening();
      },
      onShow: _updateListening,
    );
    Device.voiceSupported().then((supported) {
      if (!mounted) return;
      setState(() => _voiceSupported = supported);
      _updateListening();
    });
  }

  @override
  void dispose() {
    widget.settings.removeListener(_onSettingsChanged);
    _lifecycle.dispose();
    _voice?.cancel();
    Device.keepAwake(false);
    for (final run in _runs) {
      run.dispose();
    }
    _pages.dispose();
    super.dispose();
  }

  void _onRunChanged() {
    setState(() {});
    // With voice on, the phone may be out of reach and must keep listening.
    _updateAwake();
    if (_run.state == RunState.done) HapticFeedback.heavyImpact();
  }

  void _updateAwake() => Device.keepAwake(_run.active || _voice != null);

  void _onSettingsChanged() {
    setState(() {});
    for (final run in _runs) {
      run.apply(widget.settings);
    }
    _updateListening();
  }

  void _updateListening() {
    if (!_voiceSupported || !widget.settings.voice) return _stopListening();
    if (_voice != null) return;
    final reader = VoiceCommandReader();
    _voice = Device.heard().listen((heard) {
      if (!_hearing) setState(() => _hearing = true);
      switch (heard == null ? null : reader.read(heard)) {
        case VoiceCommand.start:
          _run.start();
        case VoiceCommand.stop:
          _run.pause();
        case null:
      }
    }, onError: _onVoiceError);
    _updateAwake();
  }

  void _stopListening() {
    _voice?.cancel();
    _voice = null;
    if (_hearing) setState(() => _hearing = false);
    _updateAwake();
  }

  void _onVoiceError(Object error) {
    widget.settings.voice = false;
    final l10n = AppLocalizations.of(context);
    final denied = error is PlatformException && error.code == 'permission';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(denied ? l10n.voiceNeedsPermission : l10n.voiceFailed),
      ),
    );
  }

  void _onPageChanged(int index) {
    final previous = _run;
    setState(() => _current = index);
    previous.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        // Always read left to right, like the other numbers.
        title: Text(
          '${_current + 1} / ${defaultWorkout.length}',
          textDirection: TextDirection.ltr,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        actions: [CountingMenu(settings: widget.settings)],
      ),
      body: PageView.builder(
        controller: _pages,
        // An accidental swipe must not lose the count.
        physics: _run.active ? const NeverScrollableScrollPhysics() : null,
        itemCount: defaultWorkout.length,
        onPageChanged: _onPageChanged,
        itemBuilder: (context, index) => _ExercisePage(_runs[index]),
      ),
      bottomNavigationBar: _Controls(
        run: _run,
        voice: widget.settings.voice,
        hearing: _hearing,
        onVoice: _voiceSupported
            ? () => widget.settings.voice = !widget.settings.voice
            : null,
      ),
    );
  }
}

class _ExercisePage extends StatelessWidget {
  const _ExercisePage(this.run);

  final ExerciseRun run;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final step = run.step;
    final target = step.target;
    final ready = run.state == RunState.ready;
    final countdown = run.state == RunState.countdown;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Container(
          height: 260,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Hero(
            tag: step.kind,
            child: ExerciseFigure(step.kind, phase: ready ? null : run.phase),
          ),
        ),
        const SizedBox(height: 20),
        Text(step.kind.label(l10n), style: text.headlineSmall),
        const SizedBox(height: 8),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 12,
          children: [
            // The target before the start, then the countdown, then the count.
            AnimatedBuilder(
              animation: run.ticks,
              builder: (context, _) => Text(
                '${countdown
                    ? run.secondsLeft
                    : ready
                    ? target.amount
                    : run.count}',
                style: bigNumber.copyWith(
                  fontSize: 112,
                  color: countdown ? AppColors.red : null,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(
                countdown
                    ? l10n.getReady
                    : ready
                    ? target.unit(l10n)
                    : l10n.ofTarget(target.amount, target.unit(l10n)),
                style: text.titleLarge?.copyWith(color: AppColors.muted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        RepWave(
          // Half a wave for each rep: every top and bottom is one rep.
          waves: switch (target) {
            RepsTarget(:final count) => count / 2,
            TimeTarget() => 0,
          },
          progress: run.progress,
        ),
        const SizedBox(height: 24),
        Text(l10n.goodForm, style: text.titleMedium),
        const SizedBox(height: 12),
        for (final cue in step.kind.cues(l10n))
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 9),
                  child: SizedBox.square(
                    dimension: 7,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(cue, style: text.bodyLarge)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Start, pause and voice, always in reach at the bottom of the screen.
class _Controls extends StatelessWidget {
  const _Controls({
    required this.run,
    required this.voice,
    required this.hearing,
    required this.onVoice,
  });

  final ExerciseRun run;
  final bool voice, hearing;

  /// Null when the phone has no voice commands.
  final VoidCallback? onVoice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final active = run.active;
    final (icon, label) = switch (run.state) {
      RunState.ready => (Icons.play_arrow_rounded, l10n.start),
      RunState.countdown ||
      RunState.running => (Icons.pause_rounded, l10n.pause),
      RunState.paused => (Icons.play_arrow_rounded, l10n.resume),
      RunState.done => (Icons.replay_rounded, l10n.again),
    };
    final message = run.state == RunState.done
        ? l10n.exerciseDone
        : voice
        ? (hearing ? l10n.voiceHint : l10n.voicePreparing)
        : null;

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (message != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: AppColors.muted),
              ),
            ),
          Row(
            children: [
              if (run.state == RunState.paused) ...[
                IconButton.filledTonal(
                  onPressed: run.reset,
                  tooltip: l10n.reset,
                  icon: const Icon(Icons.replay_rounded),
                  style: _round(AppColors.surface),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    active ? run.pause() : run.start();
                  },
                  icon: Icon(icon, size: 28),
                  label: Text(label),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(60),
                    backgroundColor: active ? AppColors.text : AppColors.red,
                    foregroundColor: active
                        ? AppColors.background
                        : AppColors.text,
                    textStyle: text.titleLarge,
                  ),
                ),
              ),
              if (onVoice != null) ...[
                const SizedBox(width: 12),
                IconButton.filledTonal(
                  onPressed: onVoice,
                  isSelected: voice,
                  tooltip: l10n.voiceCommands,
                  icon: const Icon(Icons.mic_off_rounded),
                  selectedIcon: const Icon(Icons.mic_rounded),
                  style: _round(voice ? AppColors.red : AppColors.surface),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  ButtonStyle _round(Color color) => IconButton.styleFrom(
    fixedSize: const Size.square(60),
    backgroundColor: color,
    foregroundColor: AppColors.text,
  );
}
