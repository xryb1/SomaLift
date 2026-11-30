/// Represents a single exercise entry inside a workout.
class WorkoutExercise {
  const WorkoutExercise({
    required this.name,
    required this.sets,
    required this.reps,
  });

  final String name;
  final int sets;
  final int reps;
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
