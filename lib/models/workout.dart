import 'package:uuid/uuid.dart';

import 'workout_set.dart';

class Workout {
  final String id;
  final String name;
  final List<String> exerciseIds;
  final Map<String, List<WorkoutSet>> exerciseSets;
  final String? selectedDay;
  final Set<String> dumbellExerciseIds;
  final int createdAt;

  Workout({
    String? id,
    required this.name,
    this.exerciseIds = const [],
    this.exerciseSets = const {},
    this.selectedDay,
    this.dumbellExerciseIds = const {},
    int? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch;

  Workout copyWith({
    String? name,
    List<String>? exerciseIds,
    Map<String, List<WorkoutSet>>? exerciseSets,
    String? selectedDay,
    Set<String>? dumbellExerciseIds,
  }) =>
      Workout(
        id: id,
        name: name ?? this.name,
        exerciseIds: exerciseIds ?? this.exerciseIds,
        exerciseSets: exerciseSets ?? this.exerciseSets,
        selectedDay: selectedDay ?? this.selectedDay,
        dumbellExerciseIds: dumbellExerciseIds ?? this.dumbellExerciseIds,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'exerciseIds': exerciseIds,
        'exerciseSets': exerciseSets.map(
          (k, v) => MapEntry(k, v.map((s) => s.toJson()).toList()),
        ),
        'selectedDay': selectedDay,
        'dumbellExerciseIds': dumbellExerciseIds.toList(),
        'createdAt': createdAt,
      };

  factory Workout.fromJson(Map<String, dynamic> json) {
    final setsRaw = json['exerciseSets'] as Map<String, dynamic>? ?? {};
    final sets = <String, List<WorkoutSet>>{};
    for (final e in setsRaw.entries) {
      final list = (e.value as List<dynamic>? ?? [])
          .map((s) => WorkoutSet.fromJson(Map<String, dynamic>.from(s as Map)))
          .toList();
      sets[e.key] = list;
    }
    return Workout(
      id: json['id'] as String? ?? const Uuid().v4(),
      name: json['name'] as String? ?? '',
      exerciseIds: (json['exerciseIds'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      exerciseSets: sets,
      selectedDay: json['selectedDay'] as String?,
      dumbellExerciseIds: (json['dumbellExerciseIds'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toSet(),
      createdAt: (json['createdAt'] as num?)?.toInt(),
    );
  }
}
