/// Represents a single exercise entry inside a workout.
class WorkoutExercise {
  const WorkoutExercise({
    required this.name,
    required this.sets,
    required this.reps,
    this.weight,
    this.percent1RM,
  });

  final String name;
  final int sets;
  final int reps;

  /// Weight used in kg (nullable when not recorded).
  final double? weight;

  /// Percentage of 1RM used (nullable when not recorded).
  final double? percent1RM;
}

/// Represents a single workout session logged by the user.
class Workout {
  const Workout({
    required this.id,
    required this.title,
    required this.date,
    this.exercises = const [],
  });

  final String id;
  final String title;
  final DateTime date;
  final List<WorkoutExercise> exercises;
}
