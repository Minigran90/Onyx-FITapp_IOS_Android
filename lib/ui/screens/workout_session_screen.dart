import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../models/workout_set.dart';
import '../../theme/app_colors.dart';
import '../components/gradient_scaffold.dart';

/// Manual-only session (no FITpin / BLE).
class WorkoutSessionScreen extends StatefulWidget {
  const WorkoutSessionScreen({super.key, required this.workoutId});

  final String workoutId;

  @override
  State<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends State<WorkoutSessionScreen> {
  Timer? _timer;
  int _elapsed = 0;
  Map<String, List<WorkoutSet>> _sets = {};
  Map<String, List<bool>> _done = {};

  @override
  void initState() {
    super.initState();
    final repo = context.read<AppRepository>();
    if (repo.activeWorkoutId != widget.workoutId) {
      final w = repo.workoutById(widget.workoutId);
      if (w != null) {
        repo.startSession(w).then((_) {
          if (!mounted) return;
          _hydrate();
        });
      }
    } else {
      _hydrate();
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final start = context.read<AppRepository>().activeStartTime;
      if (start == null) return;
      setState(() {
        _elapsed =
            ((DateTime.now().millisecondsSinceEpoch - start) / 1000).round();
      });
    });
  }

  void _hydrate() {
    final repo = context.read<AppRepository>();
    _sets = {
      for (final e in repo.activeSets.entries) e.key: List.of(e.value),
    };
    _done = {
      for (final e in repo.activeCompleted.entries) e.key: List.of(e.value),
    };
    setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _fmt(int s) {
    final m = s ~/ 60;
    final r = s % 60;
    return '${m.toString().padLeft(2, '0')}:${r.toString().padLeft(2, '0')}';
  }

  Future<void> _persist() async {
    await context.read<AppRepository>().updateSessionSets(
          sets: _sets,
          completed: _done,
        );
  }

  Future<void> _finish() async {
    final entry = await context.read<AppRepository>().finishSession();
    if (!mounted) return;
    context.go('/workout_stats/${entry.workoutId}/${entry.elapsedSeconds}');
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();
    final workout = repo.workoutById(widget.workoutId);
    final ids = workout?.exerciseIds ?? _sets.keys.toList();

    return GradientScaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.close, color: AppColors.white),
                ),
                Expanded(
                  child: Text(
                    repo.activeWorkoutName ?? workout?.name ?? 'Session',
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                Text(_fmt(_elapsed),
                    style: const TextStyle(
                        color: AppColors.yellow,
                        fontWeight: FontWeight.w700,
                        fontSize: 16)),
                const SizedBox(width: 8),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Manual entry — enter weight & reps per set',
                  style: TextStyle(color: AppColors.gray, fontSize: 12)),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              itemCount: ids.length,
              itemBuilder: (context, i) {
                final eid = ids[i];
                final ex = repo.exerciseById(eid);
                final sets = _sets[eid] ?? [];
                final done = _done[eid] ?? [];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ex?.name ?? eid,
                            style: const TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 16)),
                        const SizedBox(height: 8),
                        ...List.generate(sets.length, (si) {
                          final s = sets[si];
                          final checked = si < done.length && done[si];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Checkbox(
                                  value: checked,
                                  activeColor: AppColors.green,
                                  onChanged: (v) async {
                                    setState(() {
                                      while (done.length <= si) {
                                        done.add(false);
                                      }
                                      done[si] = v ?? false;
                                      _done[eid] = done;
                                    });
                                    await _persist();
                                  },
                                ),
                                Text('Set ${si + 1}',
                                    style: const TextStyle(
                                        color: AppColors.gray, fontSize: 12)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _numField(
                                    '${s.weight}',
                                    'kg',
                                    (v) async {
                                      final w = double.tryParse(v) ?? 0;
                                      setState(() {
                                        sets[si] = s.copyWith(weight: w);
                                        _sets[eid] = sets;
                                      });
                                      await _persist();
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _numField(
                                    '${s.reps}',
                                    'reps',
                                    (v) async {
                                      final r = int.tryParse(v) ?? 0;
                                      setState(() {
                                        sets[si] = s.copyWith(reps: r);
                                        _sets[eid] = sets;
                                      });
                                      await _persist();
                                    },
                                  ),
                                ),
                                IconButton(
                                  onPressed: () async {
                                    setState(() {
                                      sets.add(const WorkoutSet());
                                      done.add(false);
                                      _sets[eid] = sets;
                                      _done[eid] = done;
                                    });
                                    await _persist();
                                  },
                                  icon: const Icon(Icons.add,
                                      color: AppColors.yellow, size: 20),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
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
                    onPressed: () async {
                      await repo.discardSession();
                      if (!context.mounted) return;
                      context.go('/main_tabs');
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.red,
                      side: const BorderSide(color: AppColors.red),
                    ),
                    child: const Text('Discard'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _finish,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.yellow,
                      foregroundColor: AppColors.black,
                    ),
                    child: const Text('Finish'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _numField(String initial, String hint, ValueChanged<String> onChanged) {
    return TextFormField(
      initialValue: initial,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(color: AppColors.white, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.gray, fontSize: 12),
        isDense: true,
        filled: true,
        fillColor: AppColors.black,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      ),
      onChanged: onChanged,
    );
  }
}
