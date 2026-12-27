import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../models/workout.dart';
import '../../models/workout_set.dart';
import '../../theme/app_colors.dart';
import '../components/gradient_scaffold.dart';
import '../components/muscle_group_image.dart';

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
      for (final e in (w?.exerciseSets.entries ?? <MapEntry<String, List<WorkoutSet>>>[]))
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

  void _goBack() {
    final originatedFromCreate = widget.origin == 'create';
    if (originatedFromCreate) {
      context.go('/main_tabs');
      return;
    }
    context.pop();
  }

  Future<void> _addExercises() async {
    final repo = context.read<AppRepository>();
    final available =
        repo.exercises.where((e) => !_ids.contains(e.id)).toList()
          ..sort((a, b) {
            final am = (a.muscleGroup ?? '').toLowerCase();
            final bm = (b.muscleGroup ?? '').toLowerCase();
            final c = am.compareTo(bm);
            if (c != 0) return c;
            return a.name.toLowerCase().compareTo(b.name.toLowerCase());
          });

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          builder: (ctx, scrollController) {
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
                                  _ids = [..._ids, e.id];
                                  _sets[e.id] = [
                                    const WorkoutSet(weight: 20, reps: 12),
                                  ];
                                });
                                await _persist();
                                if (ctx.mounted) Navigator.pop(ctx);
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
                                        if (e.muscleGroup != null)
                                          Text(
                                            e.muscleGroup!,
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

    return GradientScaffold(
      floatingActionButton: _ids.isNotEmpty
          ? FloatingActionButton(
              backgroundColor: AppColors.yellow,
              foregroundColor: AppColors.black,
              onPressed: _addExercises,
              child: const Icon(Icons.add),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Row(
              children: [
                IconButton(
                  onPressed: () async {
                    await _persist();
                    if (!mounted) return;
                    _goBack();
                  },
                  icon: const Icon(Icons.arrow_back, color: AppColors.white),
                ),
                const Spacer(),
                Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  child: IconButton(
                    onPressed: _showDayPicker,
                    icon: const Icon(Icons.tune, color: AppColors.white),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                const Text(
                  'Workout name',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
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
                if (_day != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Day: $_day',
                    style: const TextStyle(color: AppColors.gray),
                  ),
                ],
                const SizedBox(height: 24),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Workout',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Material(
                      color: const Color(0x00000000),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: _addExercises,
                        child: const SizedBox(
                          height: 40,
                          width: 128,
                          child: ActionButton(
                            text: 'Add Exercise',
                            textSize: 14,
                            borderRadius: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_ids.isEmpty)
                  const SizedBox(
                    height: 200,
                    child: Center(
                      child: Text(
                        'No workout',
                        style: TextStyle(color: AppColors.white, fontSize: 16),
                      ),
                    ),
                  )
                else
                  ReorderableListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _ids.length,
                    onReorderItem: (a, b) async {
                      setState(() {
                        final item = _ids.removeAt(a);
                        _ids.insert(b, item);
                      });
                      await _persist();
                    },
                    itemBuilder: (context, i) {
                      final eid = _ids[i];
                      final ex = repo.exerciseById(eid);
                      final isDb = _dumbells.contains(eid);
                      final sets = _sets[eid] ?? const <WorkoutSet>[];
                      return Padding(
                        key: ValueKey(eid),
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SurfaceCard(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.drag_handle,
                                    color: AppColors.gray,
                                  ),
                                  const SizedBox(width: 8),
                                  if (ex != null)
                                    MuscleGroupImage(exercise: ex, size: 40)
                                  else
                                    const Icon(
                                      Icons.fitness_center,
                                      color: AppColors.yellow,
                                    ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      ex?.name ?? eid,
                                      style: const TextStyle(
                                        color: AppColors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  FilterChip(
                                    label: const Text('DB'),
                                    selected: isDb,
                                    selectedColor: AppColors.orange,
                                    labelStyle: TextStyle(
                                      color: isDb
                                          ? AppColors.black
                                          : AppColors.white,
                                      fontSize: 11,
                                    ),
                                    backgroundColor: AppColors.black,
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
                                    icon: const Icon(
                                      Icons.close,
                                      color: AppColors.gray,
                                    ),
                                  ),
                                ],
                              ),
                              if (sets.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  '${sets.length} sets · avg ${sets.map((s) => s.reps).fold(0, (a, b) => a + b) ~/ sets.length} reps',
                                  style: const TextStyle(
                                    color: AppColors.gray,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: BigActionButton(
              text: 'Preview',
              textSize: 18,
              onPressed: () async {
                await _persist();
                if (!mounted) return;
                if (!context.mounted) return;
                context.push('/workout_preview/${widget.workoutId}');
              },
            ),
          ),
        ],
      ),
    );
  }
}
