import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../data/rest_notifications.dart';
import '../../models/exercise.dart';
import '../../models/history_entry.dart';
import '../../models/workout_set.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_typography.dart';
import '../components/gradient_scaffold.dart';
import '../components/plate_calculator_sheet.dart';
import '../components/rest_timer_banner.dart';
import '../components/simple_bottom_sheet.dart';

/// Manual-only session (no FITpin / BLE) — mirrors Android WorkoutSessionScreen UX.
class WorkoutSessionScreen extends StatefulWidget {
  const WorkoutSessionScreen({super.key, required this.workoutId});

  final String workoutId;

  @override
  State<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends State<WorkoutSessionScreen> {
  Timer? _timer;
  int _elapsed = 0;
  int _restRemaining = 0;
  DateTime? _restEndsAt;
  Map<String, List<WorkoutSet>> _sets = {};
  Map<String, List<bool>> _done = {};
  late final PageController _pageController;
  int _page = 0;
  bool _autoOpenedSave = false;
  bool _hydrated = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.96);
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
      _tickRest();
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
    _hydrated = true;
    setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  String _fmt(int s) {
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    final r = s % 60;
    return '${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${r.toString().padLeft(2, '0')}';
  }

  Future<void> _persist() async {
    await context.read<AppRepository>().updateSessionSets(
          sets: _sets,
          completed: _done,
        );
  }

  List<String> _exerciseIds(AppRepository repo) {
    final workout = repo.workoutById(widget.workoutId);
    return workout?.exerciseIds ?? _sets.keys.toList();
  }

  bool _allSetsCompleted(List<String> ids) {
    if (ids.isEmpty) return false;
    for (final eid in ids) {
      final sets = _sets[eid] ?? const [];
      if (sets.isEmpty) return false;
      final done = _done[eid] ?? const [];
      if (done.length != sets.length || done.any((d) => !d)) return false;
    }
    return true;
  }

  void _maybeAutoOpenSave(List<String> ids) {
    if (_autoOpenedSave || !_hydrated) return;
    if (!_allSetsCompleted(ids)) return;
    _autoOpenedSave = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openSessionSheet();
    });
  }

  Future<void> _finish() async {
    await _stopRest();
    if (!mounted) return;
    final entry = await context.read<AppRepository>().finishSession();
    if (!mounted) return;
    context.go('/workout_stats/${entry.workoutId}/${entry.elapsedSeconds}');
  }

  Future<void> _discard() async {
    await _stopRest();
    if (!mounted) return;
    await context.read<AppRepository>().discardSession();
    if (!mounted) return;
    context.go('/main_tabs');
  }

  void _openSessionSheet() {
    showSimpleBottomSheet(
      context: context,
      title: 'Save Session',
      buttons: [
        BottomSheetButton(
          text: 'Save',
          onClick: _finish,
          backgroundColor: AppColors.grayRectangle,
        ),
        BottomSheetButton(
          text: 'Delete workout',
          onClick: _discard,
          backgroundColor: AppColors.red,
        ),
      ],
    );
  }

  void _openExerciseSheet(String exerciseId, Exercise? exercise) {
    final repo = context.read<AppRepository>();
    final sets = _sets[exerciseId] ?? const <WorkoutSet>[];
    final lastWeight = sets.isEmpty ? 0.0 : sets.last.weight;
    showSimpleBottomSheet(
      context: context,
      title: 'Exercise Settings',
      buttons: [
        BottomSheetButton(
          text: 'Add/Remove set',
          onClick: () => _openAddRemoveSetSheet(exerciseId),
          backgroundColor: AppColors.grayRectangle,
        ),
        BottomSheetButton(
          text: 'Add set',
          onClick: () => _addSet(exerciseId),
          backgroundColor: AppColors.grayRectangle,
        ),
        BottomSheetButton(
          text: 'Toggle last set warmup',
          onClick: () => _toggleLastWarmup(exerciseId),
          backgroundColor: AppColors.grayRectangle,
        ),
        BottomSheetButton(
          text: 'Rest time',
          onClick: () => _editExerciseRest(exerciseId, exercise),
          backgroundColor: AppColors.grayRectangle,
        ),
        BottomSheetButton(
          text: 'Plate calculator',
          onClick: () {
            showPlateCalculator(
              context: context,
              totalWeight: lastWeight,
              barWeight: repo.barWeight,
              unit: repo.weightUnit,
            );
          },
          backgroundColor: AppColors.grayRectangle,
        ),
        BottomSheetButton(
          text: 'Remove last set',
          onClick: () => _removeLastSet(exerciseId),
          backgroundColor: AppColors.red,
        ),
      ],
    );
  }

  Future<void> _editExerciseRest(String exerciseId, Exercise? exercise) async {
    if (exercise == null) return;
    final repo = context.read<AppRepository>();
    final controller = TextEditingController(
      text: '${exercise.restSeconds ?? repo.restSeconds}',
    );
    final seconds = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Rest seconds', style: TextStyle(color: AppColors.white)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: AppColors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(ctx, int.tryParse(controller.text.trim())),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (seconds == null || seconds < 0) return;
    await repo.saveExercise(exercise.copyWith(restSeconds: seconds));
  }

  void _openAddRemoveSetSheet(String exerciseId) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: StatefulBuilder(
              builder: (ctx, setLocal) {
                final count = (_sets[exerciseId] ?? []).length;
                final display = count < 1 ? 1 : count;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Add/Remove Set',
                        style: AppTypography.headlineLarge
                            .copyWith(fontSize: 22)),
                    const SizedBox(height: 24),
                    for (var i = 0; i < display; i++) ...[
                      if (i > 0) const SizedBox(height: 12),
                      Material(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: i == 0
                              ? null
                              : () async {
                                  await _removeSetAt(exerciseId, i);
                                  setLocal(() {});
                                },
                          child: Container(
                            height: 56,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            alignment: Alignment.centerLeft,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Set ${i + 1}',
                                    style: AppTypography.bodyLarge
                                        .copyWith(fontWeight: FontWeight.w500),
                                  ),
                                ),
                                if (i > 0)
                                  const Icon(AppIcons.close,
                                      color: AppColors.red, size: 20),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 56,
                      child: Material(
                        color: AppColors.blue,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () async {
                            await _addSet(exerciseId);
                            setLocal(() {});
                          },
                          child: const Center(
                            child: Text(
                              'Add Set',
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> _addSet(String exerciseId) async {
    final sets = List<WorkoutSet>.of(_sets[exerciseId] ?? []);
    final done = List<bool>.of(_done[exerciseId] ?? []);
    final last = sets.isNotEmpty ? sets.last : const WorkoutSet(weight: 20, reps: 12);
    sets.add(WorkoutSet(weight: last.weight, reps: last.reps, kind: last.kind));
    done.add(false);
    setState(() {
      _sets[exerciseId] = sets;
      _done[exerciseId] = done;
    });
    await _persist();
  }

  Future<void> _toggleLastWarmup(String exerciseId) async {
    final sets = List<WorkoutSet>.of(_sets[exerciseId] ?? []);
    if (sets.isEmpty) return;
    final last = sets.last;
    sets[sets.length - 1] = last.copyWith(
      kind: last.isWarmup ? SetKind.working : SetKind.warmup,
    );
    setState(() => _sets[exerciseId] = sets);
    await _persist();
  }

  Future<void> _toggleWarmup(String exerciseId, int index) async {
    final sets = List<WorkoutSet>.of(_sets[exerciseId] ?? []);
    if (index < 0 || index >= sets.length) return;
    final cur = sets[index];
    sets[index] = cur.copyWith(
      kind: cur.isWarmup ? SetKind.working : SetKind.warmup,
    );
    setState(() => _sets[exerciseId] = sets);
    await _persist();
  }

  Future<void> _removeLastSet(String exerciseId) async {
    final sets = List<WorkoutSet>.of(_sets[exerciseId] ?? []);
    if (sets.length <= 1) return;
    await _removeSetAt(exerciseId, sets.length - 1);
  }

  Future<void> _removeSetAt(String exerciseId, int index) async {
    final sets = List<WorkoutSet>.of(_sets[exerciseId] ?? []);
    final done = List<bool>.of(_done[exerciseId] ?? []);
    if (index <= 0 || index >= sets.length) return;
    sets.removeAt(index);
    if (index < done.length) done.removeAt(index);
    setState(() {
      _sets[exerciseId] = sets;
      _done[exerciseId] = done;
    });
    await _persist();
  }

  Future<void> _updateSet(
    String exerciseId,
    int setIndex, {
    double? weight,
    int? reps,
  }) async {
    final sets = List<WorkoutSet>.of(_sets[exerciseId] ?? []);
    if (setIndex < 0 || setIndex >= sets.length) return;
    final cur = sets[setIndex];
    sets[setIndex] = cur.copyWith(
      weight: weight ?? cur.weight,
      reps: reps ?? cur.reps,
    );
    setState(() => _sets[exerciseId] = sets);
    await _persist();
  }

  Future<void> _applyPrevious(
    String exerciseId,
    int setIndex,
    WorkoutSet previous,
  ) async {
    await _updateSet(
      exerciseId,
      setIndex,
      weight: previous.weight,
      reps: previous.reps,
    );
  }

  Future<void> _toggleDone(String exerciseId, int setIndex) async {
    final sets = _sets[exerciseId] ?? [];
    final done = List<bool>.of(_done[exerciseId] ?? []);
    while (done.length < sets.length) {
      done.add(false);
    }
    if (setIndex < 0 || setIndex >= done.length) return;
    final becomingDone = !done[setIndex];
    done[setIndex] = becomingDone;
    setState(() => _done[exerciseId] = done);
    await _persist();
    if (becomingDone) {
      await _startRest(exerciseId, sets[setIndex]);
    }
  }

  Future<void> _startRest(String exerciseId, WorkoutSet set) async {
    final repo = context.read<AppRepository>();
    final exercise = repo.exerciseById(exerciseId);
    final seconds = set.isWarmup
        ? repo.warmupRestSeconds
        : (exercise?.restSeconds ?? repo.restSeconds);
    if (seconds <= 0) return;
    await RestNotifications.instance.requestPermission();
    _restEndsAt = DateTime.now().add(Duration(seconds: seconds));
    _restRemaining = seconds;
    setState(() {});
    await RestNotifications.instance.scheduleRestDone(Duration(seconds: seconds));
  }

  void _tickRest() {
    final ends = _restEndsAt;
    if (ends == null) return;
    final left = ends.difference(DateTime.now()).inSeconds;
    if (left <= 0) {
      _restEndsAt = null;
      _restRemaining = 0;
      RestNotifications.instance.showRestDone();
      HapticFeedback.heavyImpact();
      SystemSound.play(SystemSoundType.alert);
      if (mounted) setState(() {});
      return;
    }
    if (left != _restRemaining && mounted) {
      setState(() => _restRemaining = left);
    }
  }

  Future<void> _addRest() async {
    final ends = _restEndsAt;
    if (ends == null) return;
    _restEndsAt = ends.add(const Duration(seconds: 15));
    _tickRest();
    await RestNotifications.instance.scheduleRestDone(
      _restEndsAt!.difference(DateTime.now()),
    );
  }

  Future<void> _stopRest() async {
    _restEndsAt = null;
    _restRemaining = 0;
    await RestNotifications.instance.cancel();
    if (mounted) setState(() {});
  }

  HistoryEntry? _previous(AppRepository repo) {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    return repo.previousHistoryEntry(widget.workoutId, today);
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();
    final ids = _exerciseIds(repo);
    final previous = _previous(repo);
    _maybeAutoOpenSave(ids);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _openSessionSheet();
      },
      child: GradientScaffold(
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
              child: _TimerCard(
                time: _fmt(_elapsed),
                onSettings: _openSessionSheet,
              ),
            ),
            if (_restRemaining > 0) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: RestTimerBanner(
                  remainingSeconds: _restRemaining,
                  onSkip: _stopRest,
                  onAdd: _addRest,
                ),
              ),
            ],
            const SizedBox(height: 12),
            _ExerciseProgressDots(
              ids: ids,
              sets: _sets,
              done: _done,
              currentPage: _page,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ids.isEmpty
                  ? const Center(
                      child: Text(
                        'No exercises in this workout',
                        style: TextStyle(color: AppColors.gray),
                      ),
                    )
                  : PageView.builder(
                      controller: _pageController,
                      itemCount: ids.length,
                      onPageChanged: (i) => setState(() => _page = i),
                      itemBuilder: (context, page) {
                        final eid = ids[page];
                        final ex = repo.exerciseById(eid);
                        final sets = _sets[eid] ?? const <WorkoutSet>[];
                        final done = _done[eid] ?? const <bool>[];
                        final prevSets =
                            previous?.exerciseSets[eid] ?? const <WorkoutSet>[];
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(8, 0, 8, 20),
                          child: _SessionExerciseCard(
                            exercise: ex,
                            exerciseId: eid,
                            sets: sets,
                            done: done,
                            previousSets: prevSets,
                            highlighted: page == _page,
                            onSettings: () => _openExerciseSheet(eid, ex),
                            onUpdateSet: (i, w, r) =>
                                _updateSet(eid, i, weight: w, reps: r),
                            onToggleDone: (i) => _toggleDone(eid, i),
                            onToggleWarmup: (i) => _toggleWarmup(eid, i),
                            onApplyPrevious: (i, prev) =>
                                _applyPrevious(eid, i, prev),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimerCard extends StatelessWidget {
  const _TimerCard({required this.time, required this.onSettings});

  final String time;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(AppIcons.schedule, color: AppColors.white, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              time,
              style: AppTypography.bodyLarge.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: onSettings,
              borderRadius: BorderRadius.circular(14),
              child: const SizedBox(
                width: 40,
                height: 40,
                child: Icon(AppIcons.tune, color: AppColors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseProgressDots extends StatelessWidget {
  const _ExerciseProgressDots({
    required this.ids,
    required this.sets,
    required this.done,
    required this.currentPage,
  });

  final List<String> ids;
  final Map<String, List<WorkoutSet>> sets;
  final Map<String, List<bool>> done;
  final int currentPage;

  @override
  Widget build(BuildContext context) {
    if (ids.isEmpty) return const SizedBox.shrink();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < ids.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Builder(builder: (_) {
            final eid = ids[i];
            final s = sets[eid] ?? const [];
            final d = done[eid] ?? const [];
            final allDone =
                s.isNotEmpty && d.length == s.length && d.every((x) => x);
            final isCurrent = i == currentPage;
            final color = isCurrent
                ? AppColors.white
                : allDone
                    ? AppColors.green
                    : AppColors.gray;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              width: isCurrent ? 10 : 8,
              height: isCurrent ? 10 : 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            );
          }),
        ],
      ],
    );
  }
}

class _SessionExerciseCard extends StatelessWidget {
  const _SessionExerciseCard({
    required this.exercise,
    required this.exerciseId,
    required this.sets,
    required this.done,
    required this.previousSets,
    required this.highlighted,
    required this.onSettings,
    required this.onUpdateSet,
    required this.onToggleDone,
    required this.onToggleWarmup,
    required this.onApplyPrevious,
  });

  final Exercise? exercise;
  final String exerciseId;
  final List<WorkoutSet> sets;
  final List<bool> done;
  final List<WorkoutSet> previousSets;
  final bool highlighted;
  final VoidCallback onSettings;
  final void Function(int index, double? weight, int? reps) onUpdateSet;
  final ValueChanged<int> onToggleDone;
  final ValueChanged<int> onToggleWarmup;
  final void Function(int index, WorkoutSet previous) onApplyPrevious;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 280),
      opacity: highlighted ? 1 : 0.7,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.grayRectangle,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(AppIcons.fitnessCenter,
                      color: AppColors.yellow, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise?.name ?? exerciseId,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyLarge.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Number of sets: ${sets.length}  ·  tap number for warmup',
                        style: AppTypography.bodyMedium,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onSettings,
                  icon: const Icon(AppIcons.tune, color: AppColors.white),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const _KgRepsHeader(),
            const SizedBox(height: 4),
            Expanded(
              child: sets.length > 3
                  ? ListView.separated(
                      itemCount: sets.length,
                      separatorBuilder: (_, _) => const _SetDivider(),
                      itemBuilder: (context, i) => _SetRow(
                        index: i,
                        set: sets[i],
                        previous: i < previousSets.length ? previousSets[i] : null,
                        completed: i < done.length && done[i],
                        onUpdateSet: onUpdateSet,
                        onToggleDone: onToggleDone,
                        onToggleWarmup: onToggleWarmup,
                        onApplyPrevious: onApplyPrevious,
                      ),
                    )
                  : Column(
                      children: [
                        for (var i = 0; i < sets.length; i++) ...[
                          if (i > 0) const _SetDivider(),
                          _SetRow(
                            index: i,
                            set: sets[i],
                            previous:
                                i < previousSets.length ? previousSets[i] : null,
                            completed: i < done.length && done[i],
                            onUpdateSet: onUpdateSet,
                            onToggleDone: onToggleDone,
                            onToggleWarmup: onToggleWarmup,
                            onApplyPrevious: onApplyPrevious,
                          ),
                        ],
                      ],
                    ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _KgRepsHeader extends StatelessWidget {
  const _KgRepsHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(width: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'kg',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyLarge
                      .copyWith(color: AppColors.gray, fontSize: 16),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Text(
                  'reps',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyLarge
                      .copyWith(color: AppColors.gray, fontSize: 16),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 72,
                child: Text(
                  'prev',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyLarge
                      .copyWith(color: AppColors.gray, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        const SizedBox(width: 40),
      ],
    );
  }
}

class _SetDivider extends StatelessWidget {
  const _SetDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Container(height: 2, color: AppColors.surface),
    );
  }
}

class _SetRow extends StatefulWidget {
  const _SetRow({
    required this.index,
    required this.set,
    required this.previous,
    required this.completed,
    required this.onUpdateSet,
    required this.onToggleDone,
    required this.onToggleWarmup,
    required this.onApplyPrevious,
  });

  final int index;
  final WorkoutSet set;
  final WorkoutSet? previous;
  final bool completed;
  final void Function(int index, double? weight, int? reps) onUpdateSet;
  final ValueChanged<int> onToggleDone;
  final ValueChanged<int> onToggleWarmup;
  final void Function(int index, WorkoutSet previous) onApplyPrevious;

  @override
  State<_SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<_SetRow> {
  late TextEditingController _weight;
  late TextEditingController _reps;

  String _fmtWeight(double w) =>
      w % 1 == 0 ? w.toInt().toString() : w.toStringAsFixed(1);

  @override
  void initState() {
    super.initState();
    _weight = TextEditingController(text: _fmtWeight(widget.set.weight));
    _reps = TextEditingController(text: widget.set.reps.toString());
  }

  @override
  void didUpdateWidget(covariant _SetRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.set.weight != widget.set.weight &&
        !_weight.value.composing.isValid) {
      final next = _fmtWeight(widget.set.weight);
      if (_weight.text != next) _weight.text = next;
    }
    if (oldWidget.set.reps != widget.set.reps && !_reps.value.composing.isValid) {
      final next = widget.set.reps.toString();
      if (_reps.text != next) _reps.text = next;
    }
  }

  @override
  void dispose() {
    _weight.dispose();
    _reps.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final borderColor =
        widget.completed
            ? AppColors.green
            : AppColors.gray.withValues(alpha: 0.3);
    final checkBg = widget.completed ? AppColors.green : AppColors.surface;
    final checkIcon =
        widget.completed ? AppColors.white : AppColors.green;
    final prev = widget.previous;
    final prevLabel = prev == null
        ? '—'
        : '${_fmtWeight(prev.weight)}×${prev.reps}';

    return Row(
      children: [
        GestureDetector(
          onTap: () => widget.onToggleWarmup(widget.index),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: borderColor, width: 2),
            ),
            alignment: Alignment.center,
            child: Text(
              widget.set.isWarmup ? 'W' : '${widget.index + 1}',
              style: AppTypography.bodyLarge.copyWith(
                fontWeight: FontWeight.w500,
                color: widget.set.isWarmup ? AppColors.yellow : AppColors.white,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Row(
            children: [
              Expanded(child: _valueField(_weight, isDecimal: true, onChanged: (v) {
                final w = double.tryParse(v.replaceAll(',', '.'));
                if (w != null) widget.onUpdateSet(widget.index, w, null);
              })),
              const SizedBox(
                width: 18,
                child: Text(
                  '×',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.gray, fontSize: 16),
                ),
              ),
              Expanded(child: _valueField(_reps, isDecimal: false, onChanged: (v) {
                final r = int.tryParse(v);
                if (r != null) widget.onUpdateSet(widget.index, null, r);
              })),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: prev == null
                    ? null
                    : () => widget.onApplyPrevious(widget.index, prev),
                child: SizedBox(
                  width: 72,
                  child: Text(
                    prevLabel,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: prev == null ? AppColors.gray : AppColors.yellow,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: () => widget.onToggleDone(widget.index),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: checkBg, shape: BoxShape.circle),
            child: Icon(AppIcons.check, color: checkIcon, size: 25),
          ),
        ),
      ],
    );
  }

  Widget _valueField(
    TextEditingController controller, {
    required bool isDecimal,
    required ValueChanged<String> onChanged,
  }) {
    return SizedBox(
      height: 40,
      child: TextField(
        controller: controller,
        keyboardType: isDecimal
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.number,
        textAlign: TextAlign.center,
        style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w500),
        cursorColor: AppColors.white,
        decoration: const InputDecoration(
          isDense: true,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 10),
          hintText: '0',
          hintStyle: TextStyle(color: AppColors.gray),
        ),
        onChanged: (v) {
          if (isDecimal) {
            final sanitized = v.replaceAll(',', '.').replaceAll(RegExp(r'[^0-9.]'), '');
            if (sanitized != v) {
              controller.value = TextEditingValue(
                text: sanitized,
                selection: TextSelection.collapsed(offset: sanitized.length),
              );
            }
            if (_validDecimal(sanitized)) onChanged(sanitized);
          } else {
            final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
            if (digits != v) {
              controller.value = TextEditingValue(
                text: digits,
                selection: TextSelection.collapsed(offset: digits.length),
              );
            }
            onChanged(digits);
          }
        },
      ),
    );
  }

  bool _validDecimal(String value) {
    if (value.isEmpty) return true;
    var dots = 0;
    for (final ch in value.codeUnits) {
      final c = String.fromCharCode(ch);
      if (c == '.') {
        dots++;
      } else if (c.compareTo('0') < 0 || c.compareTo('9') > 0) {
        return false;
      }
    }
    return dots <= 1;
  }
}
