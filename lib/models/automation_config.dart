import 'package:uuid/uuid.dart';

const kScopeFullWorkout = 'Full workout';
const kScopeSelectedExercises = 'Selected exercises';
const kScopeRemainingExercises = 'Remaining exercises';

/// Maps legacy Czech scopes (and current English) to canonical English keys.
String normalizeAutomationScope(String scope) {
  switch (scope) {
    case 'Celý trénink':
    case kScopeFullWorkout:
      return kScopeFullWorkout;
    case 'Vybrané cviky':
    case kScopeSelectedExercises:
      return kScopeSelectedExercises;
    case 'Zbytek cviků':
    case kScopeRemainingExercises:
      return kScopeRemainingExercises;
    default:
      return scope;
  }
}

class AutomationConfig {
  final String id;
  bool isEnabled;
  String automationType;
  String targetSets;
  String targetReps;
  String weightToAdd;
  String weightThreshold;
  String weightToAddBefore;
  String secondWeightThreshold;
  String specialWeightToAdd;
  String selectedScope;
  Set<String> selectedExerciseIds;

  AutomationConfig({
    String? id,
    this.isEnabled = false,
    this.automationType = 'autoWeightIncrease',
    this.targetSets = '3',
    this.targetReps = '12',
    this.weightToAdd = '2.5',
    this.weightThreshold = '10',
    this.weightToAddBefore = '2',
    this.secondWeightThreshold = '24',
    this.specialWeightToAdd = '3.5',
    String selectedScope = kScopeFullWorkout,
    Set<String>? selectedExerciseIds,
  })  : id = id ?? const Uuid().v4(),
        selectedScope = normalizeAutomationScope(selectedScope),
        selectedExerciseIds = selectedExerciseIds ?? {};

  Map<String, dynamic> toJson() => {
        'id': id,
        'isEnabled': isEnabled,
        'automationType': automationType,
        'targetSets': targetSets,
        'targetReps': targetReps,
        'weightToAdd': weightToAdd,
        'weightThreshold': weightThreshold,
        'weightToAddBefore': weightToAddBefore,
        'secondWeightThreshold': secondWeightThreshold,
        'specialWeightToAdd': specialWeightToAdd,
        'selectedScope': selectedScope,
        'selectedExerciseIds': selectedExerciseIds.toList(),
      };

  factory AutomationConfig.fromJson(Map<String, dynamic> json) =>
      AutomationConfig(
        id: json['id'] as String?,
        isEnabled: json['isEnabled'] as bool? ?? false,
        automationType: json['automationType'] as String? ?? 'autoWeightIncrease',
        targetSets: json['targetSets'] as String? ?? '3',
        targetReps: json['targetReps'] as String? ?? '12',
        weightToAdd: json['weightToAdd'] as String? ?? '2.5',
        weightThreshold: json['weightThreshold'] as String? ?? '10',
        weightToAddBefore: json['weightToAddBefore'] as String? ?? '2',
        secondWeightThreshold:
            json['secondWeightThreshold'] as String? ?? '24',
        specialWeightToAdd: json['specialWeightToAdd'] as String? ?? '3.5',
        selectedScope: normalizeAutomationScope(
          json['selectedScope'] as String? ?? kScopeFullWorkout,
        ),
        selectedExerciseIds:
            (json['selectedExerciseIds'] as List<dynamic>? ?? [])
                .map((e) => e.toString())
                .toSet(),
      );
}
