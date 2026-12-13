import 'package:flutter/material.dart';

import 'body_anatomy_widget.dart';
import 'exercise_model.dart';
import 'muscle_map.dart';

/// Displays the Olympic weightlifting exercise library with search filtering.
/// Tapping an exercise shows primary and secondary muscles worked.
class ExercisesScreen extends StatefulWidget {
  const ExercisesScreen({super.key});

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen> {
  static const List<Exercise> _allExercises = [
    Exercise(id: '1', name: 'Snatch', muscleGroup: 'Olympic'),
    Exercise(id: '2', name: 'Clean & Jerk', muscleGroup: 'Olympic'),
    Exercise(id: '3', name: 'Power Snatch', muscleGroup: 'Snatch Variation'),
    Exercise(id: '4', name: 'Power Clean', muscleGroup: 'Clean Variation'),
    Exercise(id: '5', name: 'Hang Snatch', muscleGroup: 'Snatch Variation'),
    Exercise(id: '6', name: 'Hang Clean', muscleGroup: 'Clean Variation'),
    Exercise(id: '7', name: 'Snatch Pull', muscleGroup: 'Pull'),
    Exercise(id: '8', name: 'Clean Pull', muscleGroup: 'Pull'),
    Exercise(id: '9', name: 'Front Squat', muscleGroup: 'Squat'),
    Exercise(id: '10', name: 'Back Squat', muscleGroup: 'Squat'),
    Exercise(id: '11', name: 'Overhead Squat', muscleGroup: 'Squat'),
    Exercise(id: '12', name: 'Push Press', muscleGroup: 'Jerk'),
    Exercise(id: '13', name: 'Split Jerk', muscleGroup: 'Jerk'),
  ];

  String _searchQuery = '';

  /// Currently selected exercise name (null = none selected).
  String? _selectedExercise;

  List<Exercise> get _filteredExercises {
    if (_searchQuery.isEmpty) {
      return _allExercises;
    }
    final String query = _searchQuery.toLowerCase();
    return _allExercises.where((Exercise exercise) {
      return exercise.name.toLowerCase().contains(query) ||
          exercise.muscleGroup.toLowerCase().contains(query);
    }).toList();
  }

  void _onExerciseTap(String name) {
    setState(() {
      _selectedExercise = _selectedExercise == name ? null : name;
    });
  }

  void _onMuscleTap(String muscleId) {
    // Show a dialog listing exercises that work this muscle.
    final List<String> exercises = MuscleMap.exercisesForMuscle(muscleId);
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(MuscleMap.label(muscleId)),
          content: exercises.isEmpty
              ? const Text('No exercises mapped.')
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: exercises
                      .map(
                        (String e) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(e),
                        ),
                      )
                      .toList(),
                ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Exercise> exercises = _filteredExercises;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    // Build highlighted muscle sets from selected exercise.
    Set<String> primaryMuscles = {};
    Set<String> secondaryMuscles = {};
    if (_selectedExercise != null) {
      primaryMuscles = (MuscleMap.primary[_selectedExercise] ?? []).toSet();
      secondaryMuscles = (MuscleMap.secondary[_selectedExercise] ?? []).toSet();
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Exercises', style: text.headlineMedium),
          const SizedBox(height: 12),
          TextField(
            onChanged: (String value) {
              setState(() {
                _searchQuery = value.trim();
              });
            },
            decoration: const InputDecoration(
              hintText: 'Search lifts or category...',
              prefixIcon: Icon(Icons.search, size: 18),
              isDense: true,
            ),
          ),
          const SizedBox(height: 12),
          // ── Muscle Anatomy Map ──
          BodyAnatomyWidget(
            primaryMuscles: primaryMuscles,
            secondaryMuscles: secondaryMuscles,
            onTap: _onMuscleTap,
          ),
          if (_selectedExercise != null) ...[
            const SizedBox(height: 6),
            Center(
              child: Text(
                _selectedExercise!,
                style: text.bodySmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Expanded(
            child: exercises.isEmpty
                ? Text('No matching exercises found.', style: text.bodySmall)
                : ListView.separated(
                    itemCount: exercises.length,
                    separatorBuilder: (BuildContext context, int index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (BuildContext context, int index) {
                      final Exercise exercise = exercises[index];
                      final bool isSelected =
                          _selectedExercise == exercise.name;
                      return GestureDetector(
                        onTap: () => _onExerciseTap(exercise.name),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? colors.primary.withAlpha(30)
                                : colors.surface,
                            border: Border.all(
                              color: isSelected
                                  ? colors.primary
                                  : colors.outline,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                exercise.name,
                                style: text.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(color: colors.outline),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  exercise.muscleGroup,
                                  style: text.bodySmall?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
