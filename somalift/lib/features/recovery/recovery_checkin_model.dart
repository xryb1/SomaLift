/// Represents a daily mind-body recovery check-in.
class RecoveryCheckIn {
  const RecoveryCheckIn({
    required this.date,
    required this.energyLevel,
    required this.sorenessLevel,
    this.soreMuscles = const [],
  });

  /// The date of the check-in.
  final DateTime date;

  /// How energetic the user felt, 1 (very low) to 5 (very high).
  final int energyLevel;

  /// How sore the user felt, 1 (not sore) to 5 (very sore).
  final int sorenessLevel;

  /// Muscle group IDs marked as sore during this check-in.
  final List<String> soreMuscles;

  /// Convert to a plain string for storage: "epochMs|energy|soreness|m1,m2"
  String toStorageString() =>
      '${date.millisecondsSinceEpoch}|$energyLevel|$sorenessLevel|${soreMuscles.join(',')}';

  /// Parse a check-in from a storage string.
  static RecoveryCheckIn fromStorageString(String value) {
    final List<String> parts = value.split('|');
    final List<String> muscles = parts.length > 3 && parts[3].isNotEmpty
        ? parts[3].split(',')
        : const [];
    return RecoveryCheckIn(
      date: DateTime.fromMillisecondsSinceEpoch(int.parse(parts[0])),
      energyLevel: int.parse(parts[1]),
      sorenessLevel: int.parse(parts[2]),
      soreMuscles: muscles,
    );
  }
}
