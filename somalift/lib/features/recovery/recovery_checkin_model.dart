/// Represents a daily mind-body recovery check-in.
class RecoveryCheckIn {
  const RecoveryCheckIn({
    required this.date,
    required this.energyLevel,
    required this.sorenessLevel,
  });

  /// The date of the check-in.
  final DateTime date;

  /// How energetic the user felt, 1 (very low) to 5 (very high).
  final int energyLevel;

  /// How sore the user felt, 1 (not sore) to 5 (very sore).
  final int sorenessLevel;

  /// Convert to a plain string for storage: "epochMs|energy|soreness"
  String toStorageString() =>
      '${date.millisecondsSinceEpoch}|$energyLevel|$sorenessLevel';

  /// Parse a check-in from a storage string.
  static RecoveryCheckIn fromStorageString(String value) {
    final List<String> parts = value.split('|');
    return RecoveryCheckIn(
      date: DateTime.fromMillisecondsSinceEpoch(int.parse(parts[0])),
      energyLevel: int.parse(parts[1]),
      sorenessLevel: int.parse(parts[2]),
    );
  }
}
