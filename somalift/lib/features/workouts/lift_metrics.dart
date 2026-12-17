import 'dart:math' as math;

import '../recovery/recovery_checkin_model.dart';
import 'workout_model.dart';

/// Olympic weightlifting performance formulas and AI check-in log exporter.
class LiftMetrics {
  const LiftMetrics._();

  /// Epley estimated 1RM from submaximal weight and reps.
  static double epley1RM(double weightKg, int reps) {
    if (reps <= 1) return weightKg;
    return weightKg * (1 + reps / 30);
  }

  /// Men's IWF Sinclair coefficient (2021–2024 cycle).
  static double sinclairScore({
    required double totalKg,
    required double bodyWeightKg,
  }) {
    if (bodyWeightKg <= 0 || totalKg <= 0) return 0;
    const double a = 0.722762521;
    const double b = 193.609;
    if (bodyWeightKg >= b) return totalKg;
    final double x = math.log(bodyWeightKg / b) / math.ln10;
    final double coeff = math.pow(10, a * x * x).toDouble();
    return totalKg * coeff;
  }

  /// Formats recent workouts, PRs, and recovery check-ins for AI coaching.
  static String formatLogsForAI({
    required List<Workout> workouts,
    required Map<String, double> prs,
    required List<RecoveryCheckIn> checkIns,
  }) {
    final StringBuffer buf = StringBuffer();
    buf.writeln('=== SomaLift Training & Recovery Log ===');
    if (prs.isNotEmpty) {
      buf.writeln('1RM PRs:');
      prs.forEach((String k, double v) => buf.writeln('- $k: ${v}kg'));
    }
    if (workouts.isNotEmpty) {
      buf.writeln('\nRecent Sessions:');
      for (final Workout w in workouts.take(5)) {
        final String d = w.date.toIso8601String().split('T').first;
        buf.writeln('- [$d] ${w.title}');
        for (final WorkoutExercise ex in w.exercises) {
          final String wt = ex.weight != null ? ' ${ex.weight}kg' : '';
          final String pct = ex.percent1RM != null ? ' @${ex.percent1RM}%' : '';
          buf.writeln('  * ${ex.name} ${ex.sets}x${ex.reps}$wt$pct');
        }
      }
    }
    if (checkIns.isNotEmpty) {
      buf.writeln('\nRecent Recovery:');
      for (final RecoveryCheckIn c in checkIns.take(5)) {
        final String d = c.date.toIso8601String().split('T').first;
        final String sore = c.soreMuscles.isEmpty
            ? ''
            : ' (${c.soreMuscles.join(', ')})';
        buf.writeln(
          '- [$d] Energy ${c.energyLevel}/5, Soreness ${c.sorenessLevel}/5$sore',
        );
      }
    }
    return buf.toString().trim();
  }
}
