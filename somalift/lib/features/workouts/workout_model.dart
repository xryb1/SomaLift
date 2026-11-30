/// Represents a single workout session logged by the user.
class Workout {
  const Workout({required this.id, required this.title, required this.date});

  final String id;
  final String title;
  final DateTime date;
}
