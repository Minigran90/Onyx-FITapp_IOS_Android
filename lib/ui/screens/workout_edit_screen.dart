import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../models/workout.dart';
import '../../theme/app_colors.dart';
import '../components/gradient_scaffold.dart';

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

  static const _days = ['Po', 'Út', 'St', 'Čt', 'Pá', 'So', 'Ne'];

  @override
  void initState() {
    super.initState();
    final w = context.read<AppRepository>().workoutById(widget.workoutId);
    _workout = w;
    _name = TextEditingController(text: w?.name ?? '');
    _day = w?.selectedDay;
    _ids = List.of(w?.exerciseIds ?? []);
    _dumbells = Set.of(w?.dumbellExerciseIds ?? {});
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
    );
    await context.read<AppRepository>().saveWorkout(updated);
    _workout = updated;
  }

  Future<void> _addExercises() async {
    final repo = context.read<AppRepository>();
    final available = repo.exercises.where((e) => !_ids.contains(e.id)).toList();
    final pick = <String>{};
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Add exercises',
              style: TextStyle(color: AppColors.white)),
          content: SizedBox(
            width: double.maxFinite,
            child: available.isEmpty
                ? const Text('No more exercises',
                    style: TextStyle(color: AppColors.gray))
                : ListView(
                    shrinkWrap: true,
                    children: available
                        .map((e) => CheckboxListTile(
                              value: pick.contains(e.id),
                              activeColor: AppColors.yellow,
                              title: Text(e.name,
                                  style:
                                      const TextStyle(color: AppColors.white)),
                              onChanged: (v) => setLocal(() {
                                if (v == true) {
                                  pick.add(e.id);
                                } else {
                                  pick.remove(e.id);
                                }
                              }),
                            ))
                        .toList(),
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child:
                  const Text('Cancel', style: TextStyle(color: AppColors.gray)),
            ),
            TextButton(
              onPressed: () async {
                setState(() => _ids = [..._ids, ...pick]);
                await _persist();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child:
                  const Text('Add', style: TextStyle(color: AppColors.yellow)),
            ),
          ],
        ),
      ),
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
            child: const Text('Workout not found',
                style: TextStyle(color: AppColors.red)),
          ),
        ),
      );
    }

    return GradientScaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back, color: AppColors.white),
                ),
                Expanded(
                  child: TextField(
                    controller: _name,
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                    decoration: const InputDecoration(border: InputBorder.none),
                    onChanged: (_) => _persist(),
                  ),
                ),
                IconButton(
                  onPressed: () async {
                    await repo.deleteWorkout(widget.workoutId);
                    if (!context.mounted) return;
                    context.go('/main_tabs');
                  },
                  icon: const Icon(Icons.delete_outline, color: AppColors.red),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              children: _days
                  .map((d) => ChoiceChip(
                        label: Text(d),
                        selected: _day == d,
                        selectedColor: AppColors.yellow,
                        labelStyle: TextStyle(
                          color: _day == d ? AppColors.black : AppColors.white,
                        ),
                        backgroundColor: AppColors.surface,
                        onSelected: (_) async {
                          setState(() => _day = _day == d ? null : d);
                          await _persist();
                        },
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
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
                return SurfaceCard(
                  key: ValueKey(eid),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.drag_handle, color: AppColors.gray),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(ex?.name ?? eid,
                            style: const TextStyle(color: AppColors.white)),
                      ),
                      FilterChip(
                        label: const Text('DB'),
                        selected: _dumbells.contains(eid),
                        selectedColor: AppColors.orange,
                        labelStyle: TextStyle(
                          color: _dumbells.contains(eid)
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
                          });
                          await _persist();
                        },
                        icon: const Icon(Icons.close, color: AppColors.gray),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _addExercises,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.yellow,
                      side: const BorderSide(color: AppColors.yellow),
                    ),
                    child: const Text('Add exercise'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () =>
                        context.push('/workout_preview/${widget.workoutId}'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.yellow,
                      foregroundColor: AppColors.black,
                    ),
                    child: const Text('Preview'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
