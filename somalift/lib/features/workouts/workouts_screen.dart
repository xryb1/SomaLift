import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/local_storage_service.dart';
import '../../shared/widgets/primary_button.dart';
import 'lift_metrics.dart';
import 'plate_calculator.dart';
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
  Map<String, double> _prs = {};

  /// The four lifts we track PRs for.
  static const List<String> _prLifts = [
    'Snatch',
    'Clean & Jerk',
    'Front Squat',
    'Back Squat',
  ];

  @override
  void initState() {
    super.initState();
    _loadWorkouts();
    _loadPRs();
  }

  Future<void> _loadWorkouts() async {
    final List<Workout> loaded = await _storage.loadWorkouts();
    setState(() {
      _workouts = loaded;
    });
  }

  Future<void> _loadPRs() async {
    final Map<String, double> loaded = await _storage.loadPRs();
    setState(() {
      _prs = loaded;
    });
  }

  Future<void> _editPR(String lift) async {
    final controller = TextEditingController(
      text: _prs[lift]?.toString() ?? '',
    );
    final double? result = await showDialog<double>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('$lift 1RM'),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'WEIGHT (kg)',
              hintText: 'e.g. 100',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final double? value = double.tryParse(controller.text.trim());
                Navigator.of(context).pop(value);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    if (result != null) {
      _prs[lift] = result;
      await _storage.savePRs(_prs);
      setState(() {});
    }
  }

  Future<void> _openLogWorkoutDialog() async {
    final titleController = TextEditingController();
    final List<WorkoutExercise> exercises = [];

    final Workout? created = await showDialog<Workout>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AlertDialog(
              title: const Text('Log Workout'),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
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
                      const SizedBox(height: 16),
                      ...exercises.asMap().entries.map((entry) {
                        final int i = entry.key;
                        final WorkoutExercise ex = entry.value;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Theme.of(context).colorScheme.outline,
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${ex.name} ${ex.sets}x${ex.reps}'
                                    '${ex.weight != null ? " ${ex.weight}kg" : ""}'
                                    '${ex.percent1RM != null ? " @${ex.percent1RM}%" : ""}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    setDialogState(() {
                                      exercises.removeAt(i);
                                    });
                                  },
                                  child: Icon(
                                    Icons.close,
                                    size: 16,
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 4),
                      _AddExerciseForm(
                        onAdd: (WorkoutExercise ex) {
                          setDialogState(() {
                            exercises.add(ex);
                          });
                        },
                      ),
                    ],
                  ),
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
                    if (title.isEmpty) return;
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

  Future<void> _copyLogsForAI() async {
    HapticFeedback.lightImpact();
    final checkIns = await _storage.loadCheckIns();
    final String text = LiftMetrics.formatLogsForAI(
      workouts: _workouts,
      prs: _prs,
      checkIns: checkIns,
    );
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied logs for AI check-in')),
    );
  }

  Future<void> _deleteWorkout(int index) async {
    HapticFeedback.lightImpact();
    final List<Workout> updated = List<Workout>.from(_workouts)
      ..removeAt(index);
    await _storage.saveWorkouts(updated);
    setState(() {
      _workouts = updated;
    });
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
              Row(
                children: [
                  IconButton(
                    tooltip: 'Copy logs for AI check-in',
                    icon: const Icon(Icons.copy_all_outlined, size: 18),
                    onPressed: _copyLogsForAI,
                  ),
                  TextButton(
                    onPressed: () => showPlateCalculatorDialog(context),
                    child: const Text('Plates'),
                  ),
                  const SizedBox(width: 4),
                  PrimaryButton(
                    label: '+ Log Workout',
                    onPressed: _openLogWorkoutDialog,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // ── 1RM / PR Section ──
          Container(
            width: double.infinity,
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
                  'Personal Records (1RM)',
                  style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: _prLifts.map((String lift) {
                    final double? pr = _prs[lift];
                    return GestureDetector(
                      onTap: () => _editPR(lift),
                      child: Text(
                        '$lift: ${pr != null ? "${pr}kg" : "–"}',
                        style: text.bodySmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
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
                    separatorBuilder: (BuildContext context, int index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (BuildContext context, int index) {
                      final Workout workout = _workouts[index];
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
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    workout.title,
                                    style: text.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  _formatDate(workout.date),
                                  style: text.bodySmall,
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () => _deleteWorkout(index),
                                  child: Icon(
                                    Icons.close,
                                    size: 16,
                                    color: colors.error,
                                  ),
                                ),
                              ],
                            ),
                            if (workout.exercises.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              ...workout.exercises.map((WorkoutExercise ex) {
                                String line =
                                    '${ex.name} (${ex.sets}x${ex.reps})';
                                if (ex.weight != null) {
                                  line += ' ${ex.weight}kg';
                                  if (ex.reps > 1) {
                                    final double e1rm = LiftMetrics.epley1RM(
                                      ex.weight!,
                                      ex.reps,
                                    );
                                    line +=
                                        ' (e1RM ${e1rm.toStringAsFixed(1)}kg)';
                                  }
                                }
                                if (ex.percent1RM != null) {
                                  line += ' @${ex.percent1RM}%';
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    line,
                                    style: text.bodySmall?.copyWith(
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ],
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

/// Inline form to add one exercise entry at a time.
class _AddExerciseForm extends StatefulWidget {
  const _AddExerciseForm({required this.onAdd});

  final ValueChanged<WorkoutExercise> onAdd;

  @override
  State<_AddExerciseForm> createState() => _AddExerciseFormState();
}

class _AddExerciseFormState extends State<_AddExerciseForm> {
  final _nameCtrl = TextEditingController();
  final _setsCtrl = TextEditingController(text: '5');
  final _repsCtrl = TextEditingController(text: '3');
  final _weightCtrl = TextEditingController();
  final _percentCtrl = TextEditingController();

  void _add() {
    final String name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    widget.onAdd(
      WorkoutExercise(
        name: name,
        sets: int.tryParse(_setsCtrl.text) ?? 5,
        reps: int.tryParse(_repsCtrl.text) ?? 3,
        weight: double.tryParse(_weightCtrl.text.trim()),
        percent1RM: double.tryParse(_percentCtrl.text.trim()),
      ),
    );
    _nameCtrl.clear();
    _weightCtrl.clear();
    _percentCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _nameCtrl,
          decoration: const InputDecoration(
            labelText: 'EXERCISE',
            hintText: 'e.g. Snatch',
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _setsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'SETS'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _repsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'REPS'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _weightCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'WEIGHT (kg)',
                  hintText: 'e.g. 80',
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _percentCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: '% 1RM',
                  hintText: 'e.g. 75',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _add,
            child: const Text('+ Add Exercise'),
          ),
        ),
      ],
    );
  }
}
