class WorkoutSet {
  final double weight;
  final int reps;

  const WorkoutSet({this.weight = 0, this.reps = 0});

  WorkoutSet copyWith({double? weight, int? reps}) =>
      WorkoutSet(weight: weight ?? this.weight, reps: reps ?? this.reps);

  Map<String, dynamic> toJson() => {'weight': weight, 'reps': reps};

  factory WorkoutSet.fromJson(Map<String, dynamic> json) => WorkoutSet(
        weight: (json['weight'] as num?)?.toDouble() ?? 0,
        reps: (json['reps'] as num?)?.toInt() ?? 0,
      );
}
