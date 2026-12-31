import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../models/automation_config.dart';
import '../../models/exercise.dart';
import '../../models/workout.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_typography.dart';
import '../components/gradient_scaffold.dart';

const _kScopeOptions = [
  kScopeFullWorkout,
  'Back',
  'Chest',
  'Arms',
  'Trapezius',
  'Legs',
  'Abs',
  kScopeSelectedExercises,
  kScopeRemainingExercises,
];

class WorkoutLogicScreen extends StatefulWidget {
  const WorkoutLogicScreen({super.key});

  @override
  State<WorkoutLogicScreen> createState() => _WorkoutLogicScreenState();
}

class _WorkoutLogicScreenState extends State<WorkoutLogicScreen> {
  String _title(String type) => switch (type) {
    'dumbbellWeightChange' => 'Dumbbell Weight Change',
    'absSettings' => 'Special',
    'ignoreOneKg' => 'Ignore 1 kg Weight',
    _ => 'Auto Weight Increase',
  };

  String _subtitle(String type) => switch (type) {
    'dumbbellWeightChange' => 'Stepped increase for dumbbells',
    'absSettings' => 'Special rule (e.g. abs)',
    'ignoreOneKg' => '1 kg sets are ignored in stats',
    _ => 'Automatic weight increase after targets',
  };

  IconData _icon(String type) => switch (type) {
    'dumbbellWeightChange' => AppIcons.fitnessCenter,
    'absSettings' => Icons.star_outline,
    'ignoreOneKg' => Icons.visibility_off_outlined,
    _ => Icons.trending_up,
  };

  SurfaceTone _tone(String type) => switch (type) {
    'dumbbellWeightChange' => SurfaceTone.blue,
    'absSettings' => SurfaceTone.lime,
    'ignoreOneKg' => SurfaceTone.violet,
    _ => SurfaceTone.mint,
  };

  Future<void> _persist(AppRepository repo, List<AutomationConfig> list) async {
    await repo.saveAutomations(list);
  }

  Future<void> _showAddSheet(BuildContext context) async {
    final repo = context.read<AppRepository>();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.gray.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Add automation',
                  style: AppTypography.headlineLarge.copyWith(fontSize: 22),
                ),
                const SizedBox(height: 6),
                Text(
                  'Choose a rule type for your workouts',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.gray,
                  ),
                ),
                const SizedBox(height: 16),
                _AddOption(
                  icon: Icons.trending_up,
                  title: 'Auto Weight Increase',
                  subtitle: 'Adds weight after sets × reps targets',
                  onTap: () async {
                    await _persist(repo, [
                      ...repo.automations,
                      AutomationConfig(),
                    ]);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
                const SizedBox(height: 10),
                _AddOption(
                  icon: AppIcons.fitnessCenter,
                  title: 'Dumbbell Weight Change',
                  subtitle: 'Different increase before and after threshold',
                  onTap: () async {
                    final dumbbellIds = repo.exercises
                        .where((e) => e.name.toLowerCase().contains('dumbbell'))
                        .map((e) => e.id)
                        .toSet();
                    await _persist(repo, [
                      ...repo.automations,
                      AutomationConfig(
                        automationType: 'dumbbellWeightChange',
                        weightThreshold: '10',
                        weightToAddBefore: '2',
                        weightToAdd: '2.5',
                        specialWeightToAdd: '3.5',
                        selectedScope: kScopeSelectedExercises,
                        selectedExerciseIds: dumbbellIds,
                      ),
                    ]);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
                const SizedBox(height: 10),
                _AddOption(
                  icon: Icons.star_outline,
                  title: 'Special',
                  subtitle: 'Rule for selected exercises (e.g. abs)',
                  onTap: () async {
                    final absIds = repo.exercises
                        .where((e) => e.muscleGroup == 'Abs')
                        .map((e) => e.id)
                        .toSet();
                    await _persist(repo, [
                      ...repo.automations,
                      AutomationConfig(
                        automationType: 'absSettings',
                        selectedScope: kScopeSelectedExercises,
                        selectedExerciseIds: absIds,
                      ),
                    ]);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
                const SizedBox(height: 10),
                _AddOption(
                  icon: Icons.visibility_off_outlined,
                  title: 'Ignore 1 kg Weight',
                  subtitle: '1 kg sets are excluded from stats',
                  onTap: () async {
                    await _persist(repo, [
                      ...repo.automations,
                      AutomationConfig(
                        automationType: 'ignoreOneKg',
                        selectedScope: kScopeFullWorkout,
                      ),
                    ]);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Set<String> _remainingExerciseIds(
    List<AutomationConfig> all,
    int currentIndex,
    List<Exercise> exercises,
    List<Workout> workouts,
  ) {
    final covered = <String>{};
    for (var i = 0; i < all.length; i++) {
      if (i == currentIndex) continue;
      final a = all[i];
      if (!a.isEnabled) continue;
      if (a.automationType == 'ignoreOneKg') continue;
      if (a.automationType == 'dumbbellWeightChange') {
        for (final w in workouts) {
          covered.addAll(w.dumbellExerciseIds);
        }
        continue;
      }
      final scope = normalizeAutomationScope(a.selectedScope);
      if (scope == kScopeRemainingExercises) continue;
      if (scope == kScopeFullWorkout) {
        covered.addAll(exercises.map((e) => e.id));
      } else if (scope == kScopeSelectedExercises) {
        covered.addAll(a.selectedExerciseIds);
      } else if (a.automationType == 'absSettings') {
        covered.addAll(
          exercises.where((e) => e.muscleGroup == 'Abs').map((e) => e.id),
        );
      } else {
        covered.addAll(
          exercises
              .where((e) => e.muscleGroup == a.selectedScope)
              .map((e) => e.id),
        );
      }
    }
    return exercises
        .where((e) => !covered.contains(e.id))
        .map((e) => e.id)
        .toSet();
  }

  bool _syncRemainingIds(
    List<AutomationConfig> list,
    List<Exercise> exercises,
    List<Workout> workouts,
  ) {
    var changed = false;
    for (var i = 0; i < list.length; i++) {
      final a = list[i];
      if (normalizeAutomationScope(a.selectedScope) !=
              kScopeRemainingExercises ||
          !a.isEnabled) {
        continue;
      }
      final next = _remainingExerciseIds(list, i, exercises, workouts);
      if (a.selectedExerciseIds.length != next.length ||
          !a.selectedExerciseIds.containsAll(next)) {
        a.selectedExerciseIds = next;
        changed = true;
      }
    }
    return changed;
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();
    var list = repo.automations;
    if (list.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (repo.automations.isEmpty) {
          await repo.saveAutomations(
            List.generate(3, (_) => AutomationConfig()),
          );
        }
      });
    }

    if (_syncRemainingIds(list, repo.exercises, repo.workouts)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _persist(repo, [...repo.automations]);
      });
    }

    return GradientScaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 12, 4),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(AppIcons.arrowBack, color: AppColors.white),
                ),
                Expanded(
                  child: Text(
                    'Workout Logic',
                    style: AppTypography.headlineLarge.copyWith(fontSize: 22),
                  ),
                ),
                Material(
                  color: AppColors.yellow.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                  child: IconButton(
                    onPressed: () => _showAddSheet(context),
                    icon: const Icon(AppIcons.add, color: AppColors.yellow),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'No automations yet',
                            style: AppTypography.bodyLarge.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Add a rule that auto-increases weight or filters stats.',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.gray,
                            ),
                          ),
                          const SizedBox(height: 20),
                          BigActionButton(
                            text: 'Add Automation',
                            textSize: 16,
                            onPressed: () => _showAddSheet(context),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, i) {
                      final a = list[i];
                      return _AutomationCard(
                        automation: a,
                        title: _title(a.automationType),
                        subtitle: _subtitle(a.automationType),
                        icon: _icon(a.automationType),
                        tone: _tone(a.automationType),
                        exercises: repo.exercises,
                        weightUnit: repo.weightUnit,
                        onChanged: () async {
                          if (normalizeAutomationScope(a.selectedScope) ==
                                  kScopeRemainingExercises &&
                              a.isEnabled) {
                            a.selectedExerciseIds = _remainingExerciseIds(
                              list,
                              i,
                              repo.exercises,
                              repo.workouts,
                            );
                          }
                          for (var j = 0; j < list.length; j++) {
                            final other = list[j];
                            if (normalizeAutomationScope(other.selectedScope) ==
                                    kScopeRemainingExercises &&
                                other.isEnabled) {
                              other.selectedExerciseIds = _remainingExerciseIds(
                                list,
                                j,
                                repo.exercises,
                                repo.workouts,
                              );
                            }
                          }
                          await _persist(repo, [...list]);
                        },
                        onDelete: list.length <= 1
                            ? null
                            : () async {
                                final next = [...list]..removeAt(i);
                                await _persist(repo, next);
                              },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _AddOption extends StatelessWidget {
  const _AddOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.outline),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.yellow.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.yellow, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.gray,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.gray),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTypography.bodyMedium.copyWith(
        color: AppColors.gray,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _HintBox extends StatelessWidget {
  const _HintBox(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: AppColors.yellow.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineLime),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 16, color: AppColors.yellow),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 12,
                color: AppColors.bronze,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AutomationCard extends StatefulWidget {
  const _AutomationCard({
    required this.automation,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tone,
    required this.exercises,
    required this.weightUnit,
    required this.onChanged,
    required this.onDelete,
  });

  final AutomationConfig automation;
  final String title;
  final String subtitle;
  final IconData icon;
  final SurfaceTone tone;
  final List<Exercise> exercises;
  final String weightUnit;
  final VoidCallback onChanged;
  final VoidCallback? onDelete;

  @override
  State<_AutomationCard> createState() => _AutomationCardState();
}

class _AutomationCardState extends State<_AutomationCard> {
  AutomationConfig get a => widget.automation;

  List<String> get _scopeChoices {
    if (a.automationType == 'ignoreOneKg' ||
        a.automationType == 'absSettings') {
      return const [kScopeFullWorkout, kScopeSelectedExercises];
    }
    return _kScopeOptions;
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(a.id),
      direction: a.isEnabled || widget.onDelete == null
          ? DismissDirection.none
          : DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.red,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(AppIcons.delete, color: AppColors.white),
      ),
      onDismissed: (_) => widget.onDelete?.call(),
      child: SurfaceCard(
        tone: widget.tone,
        borderRadius: 18,
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.black.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(widget.icon, color: AppColors.yellow, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: AppTypography.bodyLarge.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.gray,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: a.isEnabled,
                  activeThumbColor: AppColors.black,
                  activeTrackColor: AppColors.yellow,
                  inactiveThumbColor: AppColors.white,
                  inactiveTrackColor: AppColors.surfaceHigh,
                  onChanged: (v) {
                    setState(() => a.isEnabled = v);
                    widget.onChanged();
                  },
                ),
                if (widget.onDelete != null && !a.isEnabled)
                  IconButton(
                    onPressed: widget.onDelete,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(AppIcons.delete, color: AppColors.red),
                  ),
              ],
            ),
            if (a.isEnabled) ...[
              const SizedBox(height: 14),
              if (a.automationType != 'dumbbellWeightChange') ...[
                const _SectionLabel('Apply to'),
                const SizedBox(height: 8),
                _ScopeDropdown(
                  value: a.selectedScope,
                  options: _scopeChoices,
                  onChanged: (scope) {
                    setState(() {
                      a.selectedScope = scope;
                      if (scope != kScopeSelectedExercises &&
                          scope != kScopeRemainingExercises) {
                        a.selectedExerciseIds = {};
                      }
                    });
                    widget.onChanged();
                  },
                ),
                if (normalizeAutomationScope(a.selectedScope) ==
                        kScopeSelectedExercises ||
                    normalizeAutomationScope(a.selectedScope) ==
                        kScopeRemainingExercises) ...[
                  const SizedBox(height: 14),
                  _SectionLabel(
                    normalizeAutomationScope(a.selectedScope) ==
                            kScopeRemainingExercises
                        ? 'Remaining · ${a.selectedExerciseIds.length}'
                        : 'Exercises · ${a.selectedExerciseIds.length}',
                  ),
                  const SizedBox(height: 8),
                  _ExercisePicker(
                    exercises: widget.exercises,
                    selected: a.selectedExerciseIds,
                    readOnly:
                        normalizeAutomationScope(a.selectedScope) ==
                        kScopeRemainingExercises,
                    onToggle: (id) {
                      setState(() {
                        if (a.selectedExerciseIds.contains(id)) {
                          a.selectedExerciseIds.remove(id);
                        } else {
                          a.selectedExerciseIds.add(id);
                        }
                      });
                      widget.onChanged();
                    },
                  ),
                ],
                const SizedBox(height: 14),
              ],
              if (a.automationType != 'dumbbellWeightChange' &&
                  a.automationType != 'ignoreOneKg') ...[
                const _SectionLabel('When'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _NumField(
                        label: 'Sets',
                        value: a.targetSets,
                        digitsOnly: true,
                        onChanged: (v) {
                          a.targetSets = v;
                          widget.onChanged();
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _NumField(
                        label: 'Reps',
                        value: a.targetReps,
                        digitsOnly: true,
                        onChanged: (v) {
                          a.targetReps = v;
                          widget.onChanged();
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
              ],
              if (a.automationType == 'dumbbellWeightChange') ...[
                const _SectionLabel('Weights'),
                const SizedBox(height: 8),
                _NumField(
                  label: 'Weight Threshold',
                  value: a.weightThreshold,
                  suffix: widget.weightUnit,
                  onChanged: (v) {
                    a.weightThreshold = v;
                    widget.onChanged();
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _NumField(
                        label: 'Add Before',
                        value: a.weightToAddBefore,
                        suffix: widget.weightUnit,
                        onChanged: (v) {
                          a.weightToAddBefore = v;
                          widget.onChanged();
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _NumField(
                        label: 'Add After',
                        value: a.weightToAdd,
                        suffix: widget.weightUnit,
                        onChanged: (v) {
                          a.weightToAdd = v;
                          widget.onChanged();
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _NumField(
                  label: 'Special Weight to Add',
                  value: a.specialWeightToAdd,
                  suffix: widget.weightUnit,
                  onChanged: (v) {
                    a.specialWeightToAdd = v;
                    widget.onChanged();
                  },
                ),
                const SizedBox(height: 12),
                _HintBox(
                  'Until ${a.weightThreshold} ${widget.weightUnit} add +${a.weightToAddBefore}, then once +${a.specialWeightToAdd}, then +${a.weightToAdd} ${widget.weightUnit}.',
                ),
              ] else if (a.automationType != 'ignoreOneKg') ...[
                const _SectionLabel('Then'),
                const SizedBox(height: 8),
                _NumField(
                  label: 'Add Weight',
                  value: a.weightToAdd,
                  suffix: widget.weightUnit,
                  onChanged: (v) {
                    a.weightToAdd = v;
                    widget.onChanged();
                  },
                ),
                const SizedBox(height: 12),
                _HintBox(
                  a.automationType == 'absSettings'
                      ? 'After ${a.targetReps} reps, weight increases by ${a.weightToAdd} ${widget.weightUnit}.'
                      : 'After ${a.targetSets}×${a.targetReps}, weight increases by ${a.weightToAdd} ${widget.weightUnit}.',
                ),
              ] else ...[
                _HintBox(
                  'Sets with 1 ${widget.weightUnit} are ignored in statistics.',
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _ScopeDropdown extends StatelessWidget {
  const _ScopeDropdown({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.black.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: options.contains(value) ? value : options.first,
          isExpanded: true,
          dropdownColor: AppColors.surfaceElevated,
          icon: const Icon(AppIcons.keyboardArrowDown, color: AppColors.gray),
          style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600),
          items: [
            for (final o in options)
              DropdownMenuItem(
                value: o,
                child: Text(
                  o,
                  style: TextStyle(
                    color: o == value ? AppColors.yellow : AppColors.white,
                    fontWeight: o == value ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

class _ExercisePicker extends StatelessWidget {
  const _ExercisePicker({
    required this.exercises,
    required this.selected,
    required this.readOnly,
    required this.onToggle,
  });

  final List<Exercise> exercises;
  final Set<String> selected;
  final bool readOnly;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    var list = [...exercises];
    if (readOnly) {
      list = list.where((e) => selected.contains(e.id)).toList();
    }
    list.sort((a, b) {
      final aSel = selected.contains(a.id) ? 0 : 1;
      final bSel = selected.contains(b.id) ? 0 : 1;
      if (aSel != bSel) return aSel - bSel;
      return Exercise.compareByMuscleThenName(a, b);
    });

    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: AppColors.black.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.outline),
      ),
      child: list.isEmpty
          ? Center(
              child: Text(
                'No exercises available',
                style: AppTypography.bodyMedium.copyWith(color: AppColors.gray),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 6),
              itemCount: list.length,
              separatorBuilder: (_, _) => Divider(
                height: 1,
                color: AppColors.outline.withValues(alpha: 0.35),
              ),
              itemBuilder: (context, i) {
                final e = list[i];
                final checked = selected.contains(e.id);
                return CheckboxListTile(
                  dense: true,
                  value: checked,
                  activeColor: AppColors.yellow,
                  checkColor: AppColors.black,
                  side: const BorderSide(color: AppColors.gray),
                  title: Text(
                    e.name,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.white,
                      fontWeight: checked ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                  subtitle: e.muscleLabel == null
                      ? null
                      : Text(
                          e.muscleLabel!,
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.gray,
                            fontSize: 11,
                          ),
                        ),
                  controlAffinity: ListTileControlAffinity.leading,
                  enabled: !readOnly,
                  onChanged: readOnly ? null : (_) => onToggle(e.id),
                );
              },
            ),
    );
  }
}

class _NumField extends StatelessWidget {
  const _NumField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.suffix,
    this.digitsOnly = false,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final String? suffix;
  final bool digitsOnly;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 12,
            color: AppColors.gray,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          initialValue: value,
          textAlign: TextAlign.center,
          style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600),
          keyboardType: digitsOnly
              ? TextInputType.number
              : const TextInputType.numberWithOptions(decimal: true),
          cursorColor: AppColors.yellow,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: AppColors.black.withValues(alpha: 0.28),
            suffixText: suffix,
            suffixStyle: AppTypography.bodyMedium.copyWith(
              color: AppColors.yellow,
              fontWeight: FontWeight.w600,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.yellow, width: 1.2),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.outline),
            ),
          ),
          onChanged: (v) {
            if (digitsOnly) {
              if (v.isEmpty || RegExp(r'^\d+$').hasMatch(v)) onChanged(v);
            } else {
              final filtered = v.replaceAll(RegExp(r'[^0-9.]'), '');
              if ('.'.allMatches(filtered).length <= 1) onChanged(filtered);
            }
          },
        ),
      ],
    );
  }
}
