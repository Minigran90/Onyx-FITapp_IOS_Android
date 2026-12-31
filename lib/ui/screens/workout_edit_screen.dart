import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../models/exercise.dart';
import '../../models/workout.dart';
import '../../models/workout_set.dart';
import '../../theme/app_colors.dart';
import '../components/gradient_scaffold.dart';
import '../components/muscle_group_image.dart';
import '../utils/muscle_assets.dart';

class WorkoutEditScreen extends StatefulWidget {
  const WorkoutEditScreen({
    super.key,
    required this.workoutId,
    this.origin = '',
  });

  final String workoutId;
  final String origin;

  @override
  State<WorkoutEditScreen> createState() => _WorkoutEditScreenState();
}

class _WorkoutEditScreenState extends State<WorkoutEditScreen> {
  late TextEditingController _name;
  Workout? _workout;
  String? _day;
  List<String> _ids = [];
  Set<String> _dumbells = {};
  Map<String, List<WorkoutSet>> _sets = {};

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _dayLabels = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  void initState() {
    super.initState();
    final repo = context.read<AppRepository>();
    final w = repo.workoutById(widget.workoutId);
    _workout = w;
    _name = TextEditingController(text: w?.name ?? '');
    _day = w?.selectedDay;
    _ids = List.of(w?.exerciseIds ?? []);
    _dumbells = Set.of(w?.dumbellExerciseIds ?? {});
    _sets = {
      for (final e
          in (w?.exerciseSets.entries ??
              <MapEntry<String, List<WorkoutSet>>>[]))
        e.key: List.of(e.value),
    };
    for (final id in _ids) {
      if (_sets[id] == null || _sets[id]!.isEmpty) {
        _sets[id] = [const WorkoutSet(weight: 20, reps: 12)];
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _persist() async {
    final base = _workout;
    if (base == null) return;
    final updated = base.copyWith(
      name: _name.text.trim().isEmpty ? base.name : _name.text.trim(),
      exerciseIds: _ids,
      selectedDay: _day,
      dumbellExerciseIds: _dumbells,
      exerciseSets: _sets,
    );
    await context.read<AppRepository>().saveWorkout(updated);
    _workout = updated;
  }

  Future<void> _moveExercise(String eid, int delta) async {
    final from = _ids.indexOf(eid);
    final to = from + delta;
    if (from < 0 || to < 0 || to >= _ids.length) return;
    setState(() {
      final item = _ids.removeAt(from);
      _ids.insert(to, item);
    });
    await _persist();
  }

  Widget _moveArrow({required IconData icon, required VoidCallback onPressed}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: SizedBox(
        width: 22,
        height: 16,
        child: Icon(icon, color: AppColors.gray, size: 18),
      ),
    );
  }

  Future<void> _leave() async {
    final router = GoRouter.of(context);
    await _persist();
    _goBack(router);
  }

  void _goBack(GoRouter router) {
    if (widget.origin == 'create') {
      router.go('/main_tabs');
      return;
    }
    if (router.canPop()) {
      router.pop();
      return;
    }
    if (widget.origin == 'template') {
      router.go('/workout_templates');
      return;
    }
    router.go('/workout_preview/${widget.workoutId}');
  }

  List<Exercise> _availableExercises(AppRepository repo) {
    return repo.exercises.where((e) => !_ids.contains(e.id)).toList()
      ..sort(Exercise.compareByMuscleThenName);
  }

  Workout? _sourceWorkoutForExercise(AppRepository repo, String exerciseId) {
    Workout? source;
    for (final workout in repo.workouts) {
      if (workout.id == widget.workoutId) continue;
      if (!workout.exerciseIds.contains(exerciseId)) continue;
      if (source == null || workout.createdAt > source.createdAt) {
        source = workout;
      }
    }
    return source;
  }

  void _applyAddedExercise(AppRepository repo, String exerciseId) {
    final source = _sourceWorkoutForExercise(repo, exerciseId);
    final copiedSets = source?.exerciseSets[exerciseId];
    final today = DateTime.now();
    final date =
        '${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final latest = repo.previousSetsForExercise(
      exerciseId,
      beforeOrOnDate: date,
    );
    final baseSets = (copiedSets != null && copiedSets.isNotEmpty)
        ? [for (final set in copiedSets) set.copyWith()]
        : (latest.isNotEmpty
              ? [for (final set in latest) set.copyWith()]
              : [const WorkoutSet(weight: 20, reps: 12)]);
    _ids = [..._ids, exerciseId];
    _sets[exerciseId] = baseSets;
    if (source?.dumbellExerciseIds.contains(exerciseId) ?? false) {
      _dumbells.add(exerciseId);
    } else {
      _dumbells.remove(exerciseId);
    }
  }

  Future<void> _addExercises() async {
    final repo = context.read<AppRepository>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        String? filterGroup;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          builder: (ctx, scrollController) {
            return StatefulBuilder(
              builder: (ctx, setLocal) {
                final available = [
                  for (final e in _availableExercises(repo))
                    if (filterGroup == null || e.muscleGroup == filterGroup) e,
                ];
                return Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(24, 20, 24, 12),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Add Exercise',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 44,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          _MuscleFilterChip(
                            label: 'All',
                            selected: filterGroup == null,
                            onTap: () => setLocal(() => filterGroup = null),
                          ),
                          for (final group in MuscleAssets.primaryGroups)
                            if (group != 'Trapezius')
                              _MuscleFilterChip(
                                label: group,
                                selected: filterGroup == group,
                                onTap: () =>
                                    setLocal(() => filterGroup = group),
                              ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: available.isEmpty
                          ? const Center(
                              child: Text(
                                'No more exercises',
                                style: TextStyle(color: AppColors.gray),
                              ),
                            )
                          : ListView.separated(
                              controller: scrollController,
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                              itemCount: available.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (_, i) {
                                final e = available[i];
                                return SurfaceCard(
                                  padding: const EdgeInsets.all(12),
                                  onTap: () async {
                                    setState(() {
                                      _applyAddedExercise(repo, e.id);
                                    });
                                    await _persist();
                                    if (ctx.mounted) setLocal(() {});
                                  },
                                  child: Row(
                                    children: [
                                      MuscleGroupImage(exercise: e, size: 44),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              e.name,
                                              style: const TextStyle(
                                                color: AppColors.white,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            if (e.muscleLabel != null)
                                              Text(
                                                e.muscleLabel!,
                                                style: const TextStyle(
                                                  color: AppColors.yellow,
                                                  fontSize: 13,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      const Icon(
                                        Icons.add,
                                        color: AppColors.yellow,
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _exerciseCard(AppRepository repo, int i) {
    final eid = _ids[i];
    final ex = repo.exerciseById(eid);
    final isDb = _dumbells.contains(eid);
    return SurfaceCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (i > 0)
                _moveArrow(
                  icon: Icons.keyboard_arrow_up,
                  onPressed: () => _moveExercise(eid, -1),
                ),
              ReorderableDragStartListener(
                index: i,
                child: const Icon(
                  Icons.drag_handle,
                  color: AppColors.gray,
                  size: 20,
                ),
              ),
              if (i < _ids.length - 1)
                _moveArrow(
                  icon: Icons.keyboard_arrow_down,
                  onPressed: () => _moveExercise(eid, 1),
                ),
            ],
          ),
          const SizedBox(width: 2),
          if (ex != null)
            MuscleGroupImage(exercise: ex, size: 52)
          else
            const Icon(Icons.fitness_center, color: AppColors.yellow, size: 52),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              ex?.name ?? eid,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          FilterChip(
            label: const Text('DB'),
            selected: isDb,
            selectedColor: AppColors.orange,
            labelStyle: TextStyle(
              color: isDb ? AppColors.black : AppColors.white,
              fontSize: 11,
            ),
            backgroundColor: AppColors.black,
            showCheckmark: false,
            onSelected: (v) async {
              setState(() {
                if (v) {
                  _dumbells.add(eid);
                } else {
                  _dumbells.remove(eid);
                }
              });
              await _persist();
            },
          ),
          IconButton(
            onPressed: () async {
              setState(() {
                _ids.removeAt(i);
                _dumbells.remove(eid);
                _sets.remove(eid);
              });
              await _persist();
            },
            icon: const Icon(Icons.close, color: AppColors.red),
          ),
        ],
      ),
    );
  }

  Future<void> _showDayPicker() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Workout day',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(_days.length, (i) {
                  final short = _days[i];
                  final selected = _day == short || _day == _dayLabels[i];
                  return ChoiceChip(
                    label: Text(_dayLabels[i]),
                    selected: selected,
                    selectedColor: AppColors.yellow,
                    labelStyle: TextStyle(
                      color: selected ? AppColors.black : AppColors.white,
                    ),
                    backgroundColor: AppColors.black,
                    onSelected: (_) async {
                      setState(() => _day = selected ? null : short);
                      await _persist();
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();
    if (_workout == null) {
      return GradientScaffold(
        body: Center(
          child: TextButton(
            onPressed: () => context.pop(),
            child: const Text(
              'Workout not found',
              style: TextStyle(color: AppColors.red),
            ),
          ),
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _leave();
      },
      child: GradientScaffold(
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppColors.yellow,
          foregroundColor: AppColors.black,
          onPressed: _addExercises,
          child: const Icon(Icons.add),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _leave,
                    icon: const Icon(Icons.arrow_back, color: AppColors.white),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: _showDayPicker,
                    icon: const Icon(
                      Icons.calendar_month,
                      color: AppColors.white,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Workout name',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (_day != null)
                        Text(
                          'Day: $_day',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 56,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.centerLeft,
                    child: TextField(
                      controller: _name,
                      style: const TextStyle(color: AppColors.white),
                      cursorColor: AppColors.white,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Workout name',
                        hintStyle: TextStyle(color: AppColors.gray),
                      ),
                      onChanged: (_) => _persist(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Workout',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_ids.isEmpty)
                    const SizedBox(
                      height: 200,
                      child: Center(
                        child: Text(
                          'No workout',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    )
                  else
                    ReorderableListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _ids.length,
                      buildDefaultDragHandles: false,
                      proxyDecorator: (child, index, animation) {
                        return Material(
                          type: MaterialType.transparency,
                          child: _exerciseCard(repo, index),
                        );
                      },
                      onReorderItem: (a, b) async {
                        setState(() {
                          final item = _ids.removeAt(a);
                          _ids.insert(b, item);
                        });
                        await _persist();
                      },
                      itemBuilder: (context, i) {
                        return Padding(
                          key: ValueKey(_ids[i]),
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _exerciseCard(repo, i),
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MuscleFilterChip extends StatelessWidget {
  const _MuscleFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        selectedColor: AppColors.yellow,
        labelStyle: TextStyle(
          color: selected ? AppColors.black : AppColors.white,
          fontSize: 13,
        ),
        backgroundColor: AppColors.black,
        side: BorderSide.none,
        onSelected: (_) => onTap(),
      ),
    );
  }
}
