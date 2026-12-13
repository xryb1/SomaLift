import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../features/recovery/recovery_checkin_model.dart';
import '../features/workouts/workout_model.dart';

/// Handles saving and loading app data on the user's device.
class LocalStorageService {
  const LocalStorageService();

  static const String _workoutsKey = 'workouts';
  static const String _checkInsKey = 'check_ins';
  static const String _prKey = 'personal_records';

  // ── Workouts ──────────────────────────────────────────────

  /// Save the full list of workouts to local storage.
  Future<void> saveWorkouts(List<Workout> workouts) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> encoded = workouts.map(_encodeWorkout).toList();
    await prefs.setStringList(_workoutsKey, encoded);
  }

  /// Load all workouts from local storage.
  Future<List<Workout>> loadWorkouts() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String>? encoded = prefs.getStringList(_workoutsKey);
    if (encoded == null) {
      return [];
    }
    return encoded.map(_decodeWorkout).toList();
  }

  // ── Check-Ins ─────────────────────────────────────────────

  /// Save the full list of recovery check-ins to local storage.
  Future<void> saveCheckIns(List<RecoveryCheckIn> checkIns) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> encoded = checkIns
        .map((RecoveryCheckIn c) => c.toStorageString())
        .toList();
    await prefs.setStringList(_checkInsKey, encoded);
  }

  /// Load all recovery check-ins from local storage.
  Future<List<RecoveryCheckIn>> loadCheckIns() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String>? encoded = prefs.getStringList(_checkInsKey);
    if (encoded == null) {
      return [];
    }
    return encoded.map(RecoveryCheckIn.fromStorageString).toList();
  }

  // ── Personal Records (1RM) ─────────────────────────────────

  /// Save 1RM personal records as a map of exercise name to weight in kg.
  Future<void> savePRs(Map<String, double> prs) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(prs);
    await prefs.setString(_prKey, encoded);
  }

  /// Load 1RM personal records.
  Future<Map<String, double>> loadPRs() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_prKey);
    if (raw == null) return {};
    final Map<String, dynamic> decoded =
        jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (String key, dynamic value) => MapEntry(key, (value as num).toDouble()),
    );
  }

  // ── Encoding helpers ──────────────────────────────────────

  String _encodeWorkout(Workout workout) {
    final Map<String, dynamic> map = {
      'id': workout.id,
      'title': workout.title,
      'date': workout.date.millisecondsSinceEpoch,
      'exercises': workout.exercises
          .map(
            (WorkoutExercise e) => {
              'name': e.name,
              'sets': e.sets,
              'reps': e.reps,
              'weight': e.weight,
              'percent1RM': e.percent1RM,
            },
          )
          .toList(),
    };
    return jsonEncode(map);
  }

  Workout _decodeWorkout(String raw) {
    final Map<String, dynamic> map = jsonDecode(raw) as Map<String, dynamic>;
    final List<dynamic> exList = map['exercises'] as List<dynamic>;
    return Workout(
      id: map['id'] as String,
      title: map['title'] as String,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      exercises: exList
          .map(
            (dynamic e) => WorkoutExercise(
              name: e['name'] as String,
              sets: e['sets'] as int,
              reps: e['reps'] as int,
              weight: (e['weight'] as num?)?.toDouble(),
              percent1RM: (e['percent1RM'] as num?)?.toDouble(),
            ),
          )
          .toList(),
    );
  }
}
