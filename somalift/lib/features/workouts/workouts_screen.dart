import 'package:flutter/material.dart';

import '../../data/local_storage_service.dart';
import '../../shared/widgets/primary_button.dart';
import 'workout_model.dart';

/// Displays logged workout sessions and lets the user log a new one.
class WorkoutsScreen extends StatefulWidget {
  const WorkoutsScreen({super.key});

  @override
  State<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends State<WorkoutsScreen> {
  final LocalStorageService _storage = const LocalStorageService();
  List<Workout> _workouts = [];

  @override
  void initState() {
    super.initState();
    _loadWorkouts();
  }

  Future<void> _loadWorkouts() async {
    final List<Workout> loaded = await _storage.loadWorkouts();
    setState(() {
      _workouts = loaded;
    });
  }

  Future<void> _openLogWorkoutDialog() async {
    final titleController = TextEditingController();
    final exerciseController = TextEditingController();
    final setsController = TextEditingController(text: '5');
    final repsController = TextEditingController(text: '3');

    final Workout? created = await showDialog<Workout>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Log Workout'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'TITLE',
                    hintText: 'e.g. Snatch Session',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: exerciseController,
                  decoration: const InputDecoration(
                    labelText: 'EXERCISE',
                    hintText: 'e.g. Snatch',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: setsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'SETS'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: repsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'REPS'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final String title = titleController.text.trim();
                final String exerciseName = exerciseController.text.trim();
                if (title.isEmpty) {
                  return;
                }
                final int sets = int.tryParse(setsController.text) ?? 5;
                final int reps = int.tryParse(repsController.text) ?? 3;
                final List<WorkoutExercise> exercises = exerciseName.isEmpty
                    ? []
                    : [
                        WorkoutExercise(
                          name: exerciseName,
                          sets: sets,
                          reps: reps,
                        ),
                      ];
                Navigator.of(context).pop(
                  Workout(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    title: title,
                    date: DateTime.now(),
                    exercises: exercises,
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (created != null) {
      final List<Workout> updated = [created, ..._workouts];
      await _storage.saveWorkouts(updated);
      setState(() {
        _workouts = updated;
      });
    }
  }

  String _formatDate(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Workouts', style: text.headlineMedium),
              PrimaryButton(
                label: '+ Log Workout',
                onPressed: _openLogWorkoutDialog,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _workouts.isEmpty
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      border: Border.all(color: colors.outline),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'No sessions logged',
                          style: text.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Log your first Snatch or Clean & Jerk session.',
                          style: text.bodySmall,
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: _workouts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (BuildContext context, int index) {
                      final Workout workout = _workouts[index];
                      final String summary = workout.exercises.isEmpty
                          ? _formatDate(workout.date)
                          : '${_formatDate(workout.date)} · ${workout.exercises.first.name} (${workout.exercises.first.sets}x${workout.exercises.first.reps})';
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          border: Border.all(color: colors.outline),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              workout.title,
                              style: text.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(summary, style: text.bodySmall),
                          ],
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
