import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/language_menu.dart';
import '../core/language_setting.dart';
import '../design/brand_mark.dart';
import '../design/motion.dart';
import '../design/theme.dart';
import '../figure/exercise_figure.dart';
import '../l10n/app_localizations.dart';
import 'exercise.dart';
import 'exercise_screen.dart';
import 'workout_settings.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.language, required this.settings});

  final LanguageSetting language;
  final WorkoutSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        title: Row(
          children: [
            const BrandMark(),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.appTitle, style: theme.textTheme.titleLarge),
                  Text(
                    l10n.slogan,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [LanguageMenu(setting: language)],
      ),
      body: ListView(
        padding:
            const EdgeInsets.fromLTRB(16, 8, 16, 24) +
            EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        children: [
          const Entrance(child: _TodayCard()),
          const SizedBox(height: 28),
          Entrance(
            order: 1,
            child: Text(l10n.exercises, style: theme.textTheme.titleLarge),
          ),
          const SizedBox(height: 12),
          for (final (index, step) in defaultWorkout.indexed)
            Entrance(
              order: index + 2,
              child: _ExerciseRow(index: index, step: step, settings: settings),
            ),
        ],
      ),
    );
  }
}

/// The red card: today's workout, with the figure trying every exercise.
class _TodayCard extends StatefulWidget {
  const _TodayCard();

  @override
  State<_TodayCard> createState() => _TodayCardState();
}

class _TodayCardState extends State<_TodayCard> {
  Timer? _timer;
  int _shown = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    if (reduceMotion(context)) return;
    _timer = Timer.periodic(const Duration(milliseconds: 4400), (_) {
      // Not while another screen covers this one.
      if (ModalRoute.of(context)?.isCurrent ?? true) {
        setState(() => _shown = (_shown + 1) % defaultWorkout.length);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final kind = defaultWorkout[_shown].kind;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: redGradient,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.todayWorkout, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SizedBox(
            height: 170,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: ExerciseFigure(
                kind,
                key: ValueKey(kind),
                accent: AppColors.background,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 10,
            children: [
              const CountUp(defaultWorkoutMinutes, size: 84),
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  l10n.minutesUnit,
                  style: theme.textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n.workoutSummary(defaultWorkout.length),
            style: theme.textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow({
    required this.index,
    required this.step,
    required this.settings,
  });

  final int index;
  final WorkoutStep step;
  final WorkoutSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    ExerciseScreen(initial: index, settings: settings),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                SizedBox(
                  width: 92,
                  height: 64,
                  child: Hero(tag: step.kind, child: ExerciseFigure(step.kind)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    step.kind.label(l10n),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${step.target.amount}',
                      style: bigNumber.copyWith(fontSize: 28),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      step.target.unit(l10n),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
