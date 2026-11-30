/// Represents a single exercise (e.g., Squat, Bench Press).
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.muscleGroup,
  });

  final String id;
  final String name;
  final String muscleGroup;
}
