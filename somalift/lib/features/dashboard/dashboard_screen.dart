import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/local_storage_service.dart';
import '../exercises/body_anatomy_widget.dart';
import '../exercises/muscle_map.dart';
import '../recovery/recovery_checkin_model.dart';
import '../workouts/lift_metrics.dart';
import '../workouts/plate_calculator.dart';
import '../workouts/workout_model.dart';

/// Unified LoadMap-style dashboard: cycle badge, PR telemetry cards,
/// interactive front/back muscle map, and quick actions.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final LocalStorageService _storage = const LocalStorageService();
  List<Workout> _workouts = [];
  List<RecoveryCheckIn> _checkIns = [];
  Map<String, double> _prs = {};
  String _selectedLift = 'Snatch';

  static const List<String> _prLifts = [
    'Snatch',
    'Clean & Jerk',
    'Front Squat',
    'Back Squat',
  ];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final workouts = await _storage.loadWorkouts();
    final checkIns = await _storage.loadCheckIns();
    final prs = await _storage.loadPRs();
    if (!mounted) return;
    setState(() {
      _workouts = workouts;
      _checkIns = checkIns;
      _prs = prs;
    });
  }

  Future<void> _copyLogs() async {
    HapticFeedback.lightImpact();
    final String text = LiftMetrics.formatLogsForAI(
      workouts: _workouts,
      prs: _prs,
      checkIns: _checkIns,
    );
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied logs for AI check-in')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final Set<String> primary = (MuscleMap.primary[_selectedLift] ?? [])
        .toSet();
    final Set<String> secondary = (MuscleMap.secondary[_selectedLift] ?? [])
        .toSet();
    final RecoveryCheckIn? latestCheckIn = _checkIns.isNotEmpty
        ? _checkIns.first
        : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Cycle Badge & Quick Actions ──
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: colors.primary.withAlpha(25),
              border: Border.all(color: colors.primary.withAlpha(90)),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '12-WK CYCLE • 5KG PLATE STEP',
              style: text.bodySmall?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => showPlateCalculatorDialog(context),
                  icon: const Icon(Icons.calculate_outlined, size: 18),
                  label: const Text('Plate Math'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _copyLogs,
                  icon: const Icon(Icons.copy_all_outlined, size: 18),
                  label: const Text('Copy AI Logs'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ── Telemetry / PR Cards ──
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.2,
            children: _prLifts.map((String lift) {
              final double? pr = _prs[lift];
              final bool active = _selectedLift == lift;
              return GestureDetector(
                onTap: () => setState(() => _selectedLift = lift),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    border: Border.all(
                      color: active ? colors.primary : colors.outline,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(lift, style: text.bodySmall),
                      const SizedBox(height: 2),
                      Text(
                        pr != null ? '${pr}kg' : '– kg',
                        style: text.titleMedium?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),

          // ── Readiness Card ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border.all(color: colors.outline),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Latest Readiness', style: text.bodySmall),
                Text(
                  latestCheckIn == null
                      ? 'No check-in yet'
                      : 'Energy ${latestCheckIn.energyLevel}/5 · Soreness ${latestCheckIn.sorenessLevel}/5',
                  style: text.bodySmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Interactive Muscle Map ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border.all(color: colors.outline),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Muscles Worked: $_selectedLift',
                  style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                BodyAnatomyWidget(
                  primaryMuscles: primary,
                  secondaryMuscles: secondary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
