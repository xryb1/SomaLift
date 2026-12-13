/// Maps Olympic lifts to their primary and secondary muscle groups.
///
/// Each muscle ID matches the region IDs used in the body anatomy widget
/// so tapping a lift highlights the right areas, and tapping a muscle
/// shows which lifts work it.
class MuscleMap {
  const MuscleMap._();

  /// All muscle group IDs recognised by the anatomy widget.
  static const List<String> allMuscles = [
    'quads',
    'hamstrings',
    'glutes',
    'calves',
    'lower_back',
    'upper_back',
    'traps',
    'shoulders',
    'chest',
    'core',
    'biceps',
    'triceps',
    'forearms',
  ];

  /// Human-readable label for a muscle ID.
  static String label(String id) {
    switch (id) {
      case 'quads':
        return 'Quads';
      case 'hamstrings':
        return 'Hamstrings';
      case 'glutes':
        return 'Glutes';
      case 'calves':
        return 'Calves';
      case 'lower_back':
        return 'Lower Back';
      case 'upper_back':
        return 'Upper Back';
      case 'traps':
        return 'Traps';
      case 'shoulders':
        return 'Shoulders';
      case 'chest':
        return 'Chest';
      case 'core':
        return 'Core';
      case 'biceps':
        return 'Biceps';
      case 'triceps':
        return 'Triceps';
      case 'forearms':
        return 'Forearms';
      default:
        return id;
    }
  }

  /// Primary muscles for each exercise (by name).
  static const Map<String, List<String>> primary = {
    'Snatch': ['quads', 'glutes', 'hamstrings', 'traps', 'shoulders'],
    'Clean & Jerk': [
      'quads',
      'glutes',
      'hamstrings',
      'traps',
      'shoulders',
      'triceps',
    ],
    'Power Snatch': ['quads', 'glutes', 'traps', 'shoulders'],
    'Power Clean': ['quads', 'glutes', 'traps', 'upper_back'],
    'Hang Snatch': ['traps', 'shoulders', 'upper_back', 'glutes'],
    'Hang Clean': ['traps', 'upper_back', 'quads', 'glutes'],
    'Snatch Pull': ['quads', 'hamstrings', 'glutes', 'traps', 'lower_back'],
    'Clean Pull': ['quads', 'hamstrings', 'glutes', 'traps', 'lower_back'],
    'Front Squat': ['quads', 'glutes', 'core'],
    'Back Squat': ['quads', 'glutes', 'hamstrings'],
    'Overhead Squat': ['quads', 'glutes', 'shoulders', 'core'],
    'Push Press': ['shoulders', 'triceps', 'quads'],
    'Split Jerk': ['shoulders', 'triceps', 'quads', 'glutes'],
  };

  /// Secondary muscles for each exercise (by name).
  static const Map<String, List<String>> secondary = {
    'Snatch': ['core', 'upper_back', 'forearms'],
    'Clean & Jerk': ['core', 'upper_back', 'forearms'],
    'Power Snatch': ['hamstrings', 'core', 'forearms'],
    'Power Clean': ['hamstrings', 'core', 'forearms'],
    'Hang Snatch': ['hamstrings', 'core', 'forearms'],
    'Hang Clean': ['hamstrings', 'core', 'forearms'],
    'Snatch Pull': ['upper_back', 'core', 'forearms'],
    'Clean Pull': ['upper_back', 'core', 'forearms'],
    'Front Squat': ['upper_back', 'calves'],
    'Back Squat': ['lower_back', 'core', 'calves'],
    'Overhead Squat': ['upper_back', 'hamstrings'],
    'Push Press': ['core', 'upper_back'],
    'Split Jerk': ['core', 'hamstrings'],
  };

  /// All exercises that work a given muscle (primary or secondary).
  static List<String> exercisesForMuscle(String muscleId) {
    final List<String> result = [];
    for (final MapEntry<String, List<String>> entry in primary.entries) {
      if (entry.value.contains(muscleId)) {
        result.add(entry.key);
        continue;
      }
      final List<String>? sec = secondary[entry.key];
      if (sec != null && sec.contains(muscleId)) {
        result.add(entry.key);
      }
    }
    return result;
  }
}
