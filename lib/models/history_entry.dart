import 'workout_set.dart';

class HistoryEntry {
  final String date; // yyyy-MM-dd
  final String workoutId;
  final String workoutName;
  final int totalReps;
  final double totalVolume;
  final double topWeight;
  final int elapsedSeconds;
  final Map<String, List<WorkoutSet>> exerciseSets;

  const HistoryEntry({
    required this.date,
    required this.workoutId,
    required this.workoutName,
    required this.totalReps,
    required this.totalVolume,
    required this.topWeight,
    required this.elapsedSeconds,
    this.exerciseSets = const {},
  });

  String get key => '$date::$workoutId';

  Map<String, dynamic> toJson() => {
        'date': date,
        'workoutId': workoutId,
        'workoutName': workoutName,
        'totalReps': totalReps,
        'totalVolume': totalVolume,
        'topWeight': topWeight,
        'elapsedSeconds': elapsedSeconds,
        'exerciseSets': exerciseSets.map(
          (k, v) => MapEntry(k, v.map((s) => s.toJson()).toList()),
        ),
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    final setsRaw = json['exerciseSets'] as Map<String, dynamic>? ?? {};
    final sets = <String, List<WorkoutSet>>{};
    for (final e in setsRaw.entries) {
      sets[e.key] = (e.value as List<dynamic>? ?? [])
          .map((s) => WorkoutSet.fromJson(Map<String, dynamic>.from(s as Map)))
          .toList();
    }
    return HistoryEntry(
      date: json['date'] as String? ?? '',
      workoutId: json['workoutId'] as String? ?? '',
      workoutName: json['workoutName'] as String? ?? '',
      totalReps: (json['totalReps'] as num?)?.toInt() ?? 0,
      totalVolume: (json['totalVolume'] as num?)?.toDouble() ?? 0,
      topWeight: (json['topWeight'] as num?)?.toDouble() ?? 0,
      elapsedSeconds: (json['elapsedSeconds'] as num?)?.toInt() ?? 0,
      exerciseSets: sets,
    );
  }
}
