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
}

/// What finishes an exercise: a number of reps, or a length of time.
sealed class Target {
  const Target();

  String label(AppLocalizations l10n) => switch (this) {
    RepsTarget(:final count) => l10n.reps(count),
    TimeTarget(:final duration) => l10n.seconds(duration.inSeconds),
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
