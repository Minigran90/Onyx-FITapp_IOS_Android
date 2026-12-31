import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../models/exercise.dart';
import '../../models/workout_set.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_typography.dart';
import '../components/gradient_scaffold.dart';
import '../components/plate_calculator_sheet.dart';
import '../components/simple_bottom_sheet.dart';

/// Manual-only session (no FITpin / BLE) — mirrors Android WorkoutSessionScreen UX.
class WorkoutSessionScreen extends StatefulWidget {
  const WorkoutSessionScreen({super.key, required this.workoutId});

  final String workoutId;

  @override
  State<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends State<WorkoutSessionScreen> {
  Timer? _persistDebounce;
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
  }

  void _hydrate() {
    final repo = context.read<AppRepository>();
    _sets = {
      for (final e in repo.activeSets.entries) e.key: List.of(e.value),
    };
    _done = {
      for (final e in _sets.entries)
        e.key: [
          for (var i = 0; i < e.value.length; i++)
            i < (repo.activeCompleted[e.key]?.length ?? 0) &&
                repo.activeCompleted[e.key]![i],
        ],
    };
    _hydrated = true;
    setState(() {});
  }

  @override
  void dispose() {
    if (_persistDebounce?.isActive ?? false) {
      _persistDebounce?.cancel();
      _persist();
    }
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _persist() async {
    await context.read<AppRepository>().updateSessionSets(
          sets: _sets,
          completed: _done,
        );
  }

  void _schedulePersist() {
    _persistDebounce?.cancel();
    _persistDebounce = Timer(const Duration(milliseconds: 280), _persist);
  }

  List<String> _exerciseIds(AppRepository repo) {
    final workout = repo.workoutById(widget.workoutId);
    final ids = workout?.exerciseIds ?? _sets.keys.toList();
    if (!_hydrated) return ids;
    return [for (final id in ids) if (_sets.containsKey(id)) id];
  }

  bool _exerciseSetsCompleted(String exerciseId) {
    final sets = _sets[exerciseId] ?? const <WorkoutSet>[];
    if (sets.isEmpty) return false;
    final done = _done[exerciseId] ?? const <bool>[];
    for (var i = 0; i < sets.length; i++) {
      if (i >= done.length || !done[i]) return false;
    }
    return true;
  }

  bool _isLastExercise(String exerciseId) {
    final ids = _exerciseIds(context.read<AppRepository>());
    return ids.isNotEmpty && ids.last == exerciseId;
  }

  void _maybeAutoOpenSaveForLastExercise(String exerciseId) {
    if (!_hydrated || !mounted) return;
    if (!_isLastExercise(exerciseId) || !_exerciseSetsCompleted(exerciseId)) {
      if (_isLastExercise(exerciseId)) _autoOpenedSave = false;
      return;
    }
    if (_autoOpenedSave) return;
    _autoOpenedSave = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!_isLastExercise(exerciseId) || !_exerciseSetsCompleted(exerciseId)) {
        return;
      }
      _openSessionSheet();
    });
  }

  Future<void> _finish() async {
    final entry = await context.read<AppRepository>().finishSession();
    if (!mounted) return;
    context.go('/workout_stats/${entry.workoutId}/${entry.elapsedSeconds}');
  }

  Future<void> _discard() async {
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

  void _openExerciseSheet(String exerciseId) {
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
          text: 'Remove exercise',
          onClick: () => _removeExerciseFromSession(exerciseId),
          backgroundColor: AppColors.red,
        ),
      ],
    );
  }

  Future<void> _removeExerciseFromSession(String exerciseId) async {
    if (!_sets.containsKey(exerciseId)) return;
    final repo = context.read<AppRepository>();
    final ids = _exerciseIds(repo);
    final removedIndex = ids.indexOf(exerciseId);
    setState(() {
      _sets.remove(exerciseId);
      _done.remove(exerciseId);
      final nextCount = ids.length - 1;
      if (nextCount <= 0) {
        _page = 0;
      } else if (_page > removedIndex) {
        _page -= 1;
      } else if (_page >= nextCount) {
        _page = nextCount - 1;
      }
    });
    if (_pageController.hasClients && ids.length > 1) {
      _pageController.jumpToPage(_page);
    }
    await _persist();
  }

  void _openAddRemoveSetSheet(String exerciseId) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: StatefulBuilder(
              builder: (ctx, setLocal) {
                final count = (_sets[exerciseId] ?? []).length;
                final display = count < 1 ? 1 : count;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppColors.gray.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    Text(
                      'Add/Remove Set',
                      style: AppTypography.titleLarge.copyWith(fontSize: 20),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: mathMin(
                        display * 52.0 + (display > 1 ? display - 1 : 0),
                        MediaQuery.sizeOf(ctx).height * 0.45,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.outline),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ListView.separated(
                          itemCount: display,
                          separatorBuilder: (_, _) => Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.outline.withValues(alpha: 0.55),
                          ),
                          itemBuilder: (context, i) {
                            final canRemove = i > 0;
                            return Material(
                              color: const Color(0x00000000),
                              child: InkWell(
                                onTap: canRemove
                                    ? () async {
                                        await _removeSetAt(exerciseId, i);
                                        setLocal(() {});
                                      }
                                    : null,
                                child: SizedBox(
                                  height: 52,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            'Set ${i + 1}',
                                            style: AppTypography.bodyLarge
                                                .copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        if (canRemove)
                                          const Icon(
                                            AppIcons.close,
                                            color: AppColors.red,
                                            size: 20,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Material(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () async {
                          await _addSet(exerciseId);
                          setLocal(() {});
                        },
                        child: Container(
                          height: 52,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.outline),
                          ),
                          child: Text(
                            'Add set',
                            style: AppTypography.bodyLarge.copyWith(
                              color: AppColors.yellow,
                              fontWeight: FontWeight.w600,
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
    sets.add(WorkoutSet(weight: last.weight, reps: last.reps));
    done.add(false);
    setState(() {
      _sets[exerciseId] = sets;
      _done[exerciseId] = done;
    });
    await _persist();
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
    _maybeAutoOpenSaveForLastExercise(exerciseId);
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
    _sets[exerciseId] = sets;
    _schedulePersist();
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
    if (mounted) setState(() {});
  }

  Future<void> _toggleDone(String exerciseId, int setIndex) async {
    final sets = _sets[exerciseId] ?? [];
    final done = List<bool>.of(_done[exerciseId] ?? []);
    while (done.length < sets.length) {
      done.add(false);
    }
    if (setIndex < 0 || setIndex >= done.length) return;
    done[setIndex] = !done[setIndex];
    setState(() => _done[exerciseId] = done);
    await _persist();
    _maybeAutoOpenSaveForLastExercise(exerciseId);
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.read<AppRepository>();
    final ids = _exerciseIds(repo);
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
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
              child: _TimerCard(onSettings: _openSessionSheet),
            ),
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
                        final prevSets = repo.previousSetsForExercise(
                          eid,
                          beforeOrOnDate: today,
                          excludeWorkoutId: widget.workoutId,
                        );
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(8, 0, 8, 20),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final needed =
                                  _SessionExerciseCard.heightFor(sets.length);
                              final overflow = needed > constraints.maxHeight;
                              return Align(
                                alignment: Alignment.topCenter,
                                child: SizedBox(
                                  width: double.infinity,
                                  height: overflow
                                      ? constraints.maxHeight
                                      : needed,
                                  child: _SessionExerciseCard(
                                    exercise: ex,
                                    exerciseId: eid,
                                    sets: sets,
                                    done: done,
                                    previousSets: prevSets,
                                    highlighted: page == _page,
                                    expandSets: overflow,
                                    onSettings: () => _openExerciseSheet(eid),
                                    onUpdateSet: (i, w, r) =>
                                        _updateSet(eid, i, weight: w, reps: r),
                                    onToggleDone: (i) => _toggleDone(eid, i),
                                    onApplyPrevious: (i, prev) =>
                                        _applyPrevious(eid, i, prev),
                                  ),
                                ),
                              );
                            },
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

double mathMin(double a, double b) => a < b ? a : b;

class _TimerCard extends StatefulWidget {
  const _TimerCard({required this.onSettings});

  final VoidCallback onSettings;

  @override
  State<_TimerCard> createState() => _TimerCardState();
}

class _TimerCardState extends State<_TimerCard> {
  Timer? _timer;
  int _elapsed = 0;

  String _fmt(int s) {
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    final r = s % 60;
    return '${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${r.toString().padLeft(2, '0')}';
  }

  void _tick() {
    final start = context.read<AppRepository>().activeStartTime;
    if (start == null) return;
    final next =
        ((DateTime.now().millisecondsSinceEpoch - start) / 1000).round();
    if (next != _elapsed && mounted) setState(() => _elapsed = next);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _tick();
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          const Icon(AppIcons.schedule, color: AppColors.white, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              _fmt(_elapsed),
              style: AppTypography.bodyLarge.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          InkWell(
            onTap: widget.onSettings,
            borderRadius: BorderRadius.circular(14),
            child: const SizedBox(
              width: 40,
              height: 40,
              child: Icon(AppIcons.tune, color: AppColors.white),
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
    required this.expandSets,
    required this.onSettings,
    required this.onUpdateSet,
    required this.onToggleDone,
    required this.onApplyPrevious,
  });

  final Exercise? exercise;
  final String exerciseId;
  final List<WorkoutSet> sets;
  final List<bool> done;
  final List<WorkoutSet> previousSets;
  final bool highlighted;
  final bool expandSets;
  final VoidCallback onSettings;
  final void Function(int index, double? weight, int? reps) onUpdateSet;
  final ValueChanged<int> onToggleDone;
  final void Function(int index, WorkoutSet previous) onApplyPrevious;

  static const _headerHeight = 72.0;
  static const _setRowHeight = 40.0;
  static const _dividerHeight = 11.0;

  static double heightFor(int setCount) {
    final sets = setCount < 1 ? 1 : setCount;
    return 16 +
        2 +
        _headerHeight +
        8 +
        22 +
        sets * _setRowHeight +
        (sets - 1) * _dividerHeight +
        8;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 280),
      opacity: highlighted ? 1 : 0.7,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 500),
        decoration: BoxDecoration(
          color: AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.outline),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: expandSets ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: _headerHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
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
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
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
                          'Number of sets: ${sets.length}',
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
            ),
            const SizedBox(height: 4),
            const _KgRepsHeader(),
            const SizedBox(height: 4),
            if (expandSets)
              Expanded(
                child: ListView.builder(
                  itemCount: sets.length,
                  itemBuilder: (context, i) => _setItem(i),
                ),
              )
            else
              Column(
                children: [
                  for (var i = 0; i < sets.length; i++) _setItem(i),
                ],
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _setItem(int i) {
    return Column(
      children: [
        if (i > 0) const _SetDivider(),
        _SetRow(
          key: ValueKey('${exerciseId}_$i'),
          index: i,
          set: sets[i],
          previous: i < previousSets.length ? previousSets[i] : null,
          completed: i < done.length && done[i],
          onUpdateSet: onUpdateSet,
          onToggleDone: onToggleDone,
          onApplyPrevious: onApplyPrevious,
        ),
      ],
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
      child: Container(
        height: 1,
        color: AppColors.outline.withValues(alpha: 0.35),
      ),
    );
  }
}

class _SetRow extends StatefulWidget {
  const _SetRow({
    super.key,
    required this.index,
    required this.set,
    required this.previous,
    required this.completed,
    required this.onUpdateSet,
    required this.onToggleDone,
    required this.onApplyPrevious,
  });

  final int index;
  final WorkoutSet set;
  final WorkoutSet? previous;
  final bool completed;
  final void Function(int index, double? weight, int? reps) onUpdateSet;
  final ValueChanged<int> onToggleDone;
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
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 2),
          ),
          alignment: Alignment.center,
          child: Text(
            '${widget.index + 1}',
            style: AppTypography.bodyLarge.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.white,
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
