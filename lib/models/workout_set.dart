enum SetKind { working, warmup }

class WorkoutSet {
  final double weight;
  final int reps;
  final SetKind kind;

  const WorkoutSet({
    this.weight = 0,
    this.reps = 0,
    this.kind = SetKind.working,
  });

  bool get isWarmup => kind == SetKind.warmup;
  bool get isWorking => kind != SetKind.warmup;

  WorkoutSet copyWith({double? weight, int? reps, SetKind? kind}) => WorkoutSet(
        weight: weight ?? this.weight,
        reps: reps ?? this.reps,
        kind: kind ?? this.kind,
      );

  Map<String, dynamic> toJson() => {
        'weight': weight,
        'reps': reps,
        if (kind != SetKind.working) 'kind': kind.name,
      };

  factory WorkoutSet.fromJson(Map<String, dynamic> json) {
    final raw = (json['kind'] ?? json['type'])?.toString().toLowerCase();
    return WorkoutSet(
      weight: (json['weight'] as num?)?.toDouble() ?? 0,
      reps: (json['reps'] as num?)?.toInt() ?? 0,
      kind: raw == 'warmup' ? SetKind.warmup : SetKind.working,
    );
  }
}
