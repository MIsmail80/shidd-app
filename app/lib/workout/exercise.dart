import '../l10n/app_localizations.dart';

enum ExerciseKind {
  pushUps,
  squats,
  jumpingJacks,
  mountainClimbers,
  crunches,
  legRaises,
  plank;

  String label(AppLocalizations l10n) => switch (this) {
    pushUps => l10n.pushUps,
    squats => l10n.squats,
    jumpingJacks => l10n.jumpingJacks,
    mountainClimbers => l10n.mountainClimbers,
    crunches => l10n.crunches,
    legRaises => l10n.legRaises,
    plank => l10n.plank,
  };

  /// Short tips for doing it correctly.
  List<String> cues(AppLocalizations l10n) => switch (this) {
    pushUps => l10n.pushUpsCues,
    squats => l10n.squatsCues,
    jumpingJacks => l10n.jumpingJacksCues,
    mountainClimbers => l10n.mountainClimbersCues,
    crunches => l10n.crunchesCues,
    legRaises => l10n.legRaisesCues,
    plank => l10n.plankCues,
  }.split('\n');
}

/// What finishes an exercise: a number of reps, or a length of time.
sealed class Target {
  const Target();

  int get amount => switch (this) {
    RepsTarget(:final count) => count,
    TimeTarget(:final duration) => duration.inSeconds,
  };

  /// The word shown next to [amount].
  String unit(AppLocalizations l10n) => switch (this) {
    RepsTarget() => l10n.repsUnit(amount),
    TimeTarget() => l10n.secondsUnit(amount),
  };
}

class RepsTarget extends Target {
  const RepsTarget(this.count);
  final int count;
}

class TimeTarget extends Target {
  const TimeTarget(this.duration);
  final Duration duration;
}

class WorkoutStep {
  const WorkoutStep(this.kind, this.target);
  final ExerciseKind kind;
  final Target target;
}

const defaultWorkoutMinutes = 20;

/// The starting workout, taken from references/workouts.jpg.
const defaultWorkout = [
  WorkoutStep(ExerciseKind.pushUps, RepsTarget(40)),
  WorkoutStep(ExerciseKind.squats, RepsTarget(40)),
  WorkoutStep(ExerciseKind.jumpingJacks, RepsTarget(50)),
  WorkoutStep(ExerciseKind.mountainClimbers, RepsTarget(50)),
  WorkoutStep(ExerciseKind.crunches, RepsTarget(20)),
  WorkoutStep(ExerciseKind.legRaises, RepsTarget(20)),
  WorkoutStep(ExerciseKind.plank, TimeTarget(Duration(minutes: 1))),
];
