/// Represents a daily mind-body recovery check-in.
class RecoveryCheckIn {
  const RecoveryCheckIn({
    required this.date,
    required this.energyLevel,
    required this.sorenessLevel,
  });

  final DateTime date;
  final int energyLevel;
  final int sorenessLevel;
}
