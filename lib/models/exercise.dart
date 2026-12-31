import 'package:uuid/uuid.dart';

class Exercise {
  final String id;
  final String name;
  final int sets;
  final int reps;
  final String? muscleGroup;
  final String? secondaryMuscleGroup;
  final int? restSeconds;

  Exercise({
    String? id,
    required this.name,
    this.sets = 0,
    this.reps = 0,
    this.muscleGroup,
    this.secondaryMuscleGroup,
    this.restSeconds,
  }) : id = id ?? const Uuid().v4();

  String? get muscleLabel {
    final primary = muscleGroup?.trim() ?? '';
    final secondary = secondaryMuscleGroup?.trim() ?? '';
    if (primary.isEmpty && secondary.isEmpty) return null;
    if (primary.isEmpty) return secondary;
    if (secondary.isEmpty) return primary;
    return '$primary - $secondary';
  }

  static int compareByMuscleThenName(Exercise a, Exercise b) {
    final primary = _sortKey(a.muscleGroup).compareTo(_sortKey(b.muscleGroup));
    if (primary != 0) return primary;
    final secondary = _sortKey(a.secondaryMuscleGroup)
        .compareTo(_sortKey(b.secondaryMuscleGroup));
    if (secondary != 0) return secondary;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }

  static String _sortKey(String? value) {
    final trimmed = (value ?? '').trim().toLowerCase();
    return trimmed.isEmpty ? '~zzz' : trimmed;
  }

  Exercise copyWith({
    String? name,
    int? sets,
    int? reps,
    String? muscleGroup,
    String? secondaryMuscleGroup,
    int? restSeconds,
    bool clearRestSeconds = false,
  }) => Exercise(
    id: id,
    name: name ?? this.name,
    sets: sets ?? this.sets,
    reps: reps ?? this.reps,
    muscleGroup: muscleGroup ?? this.muscleGroup,
    secondaryMuscleGroup: secondaryMuscleGroup ?? this.secondaryMuscleGroup,
    restSeconds: clearRestSeconds ? null : (restSeconds ?? this.restSeconds),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'sets': sets,
    'reps': reps,
    'muscleGroup': muscleGroup,
    'secondaryMuscleGroup': secondaryMuscleGroup,
    if (restSeconds != null) 'restSeconds': restSeconds,
  };

  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
    id: json['id'] as String? ?? const Uuid().v4(),
    name: json['name'] as String? ?? '',
    sets: (json['sets'] as num?)?.toInt() ?? 0,
    reps: (json['reps'] as num?)?.toInt() ?? 0,
    muscleGroup: json['muscleGroup'] as String?,
    secondaryMuscleGroup: json['secondaryMuscleGroup'] as String?,
    restSeconds: (json['restSeconds'] as num?)?.toInt(),
  );
}
