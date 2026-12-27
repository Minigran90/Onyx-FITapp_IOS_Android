import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../models/exercise.dart';
import '../../theme/app_colors.dart';
import '../components/gradient_scaffold.dart';
import '../components/muscle_group_image.dart';
import '../utils/muscle_assets.dart';

class ExerciseListScreen extends StatefulWidget {
  const ExerciseListScreen({super.key});

  @override
  State<ExerciseListScreen> createState() => _ExerciseListScreenState();
}

class _ExerciseListScreenState extends State<ExerciseListScreen> {
  String? _filterGroup;

  List<Exercise> _sorted(List<Exercise> source) {
    final list = [...source];
    if (_filterGroup != null) {
      list.retainWhere((e) => e.muscleGroup == _filterGroup);
    }
    list.sort((a, b) {
      final am = (a.muscleGroup ?? '').trim().toLowerCase();
      final bm = (b.muscleGroup ?? '').trim().toLowerCase();
      final ak = am.isEmpty ? '~zzz' : am;
      final bk = bm.isEmpty ? '~zzz' : bm;
      final c = ak.compareTo(bk);
      if (c != 0) return c;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();
    final list = _sorted(repo.exercises);

    return GradientScaffold(
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back, color: AppColors.white),
                    ),
                    const Expanded(
                      child: Text(
                        'Exercises',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _FilterChip(
                      label: 'All',
                      selected: _filterGroup == null,
                      onTap: () => setState(() => _filterGroup = null),
                    ),
                    ...MuscleAssets.primaryGroups
                        .where((g) => g != 'Trapezius')
                        .map(
                          (g) => _FilterChip(
                            label: g,
                            selected: _filterGroup == g,
                            onTap: () => setState(() => _filterGroup = g),
                          ),
                        ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: list.isEmpty
                    ? const Center(
                        child: Text(
                          'No exercises yet',
                          style: TextStyle(color: AppColors.gray),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final e = list[i];
                          return SurfaceCard(
                            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                            onTap: () => _showPreview(context, e),
                            child: Row(
                              children: [
                                MuscleGroupImage(exercise: e, size: 50),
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
                                          fontSize: 18,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      if (e.muscleGroup != null &&
                                          e.muscleGroup!.trim().isNotEmpty)
                                        Text(
                                          e.muscleGroup!,
                                          style: const TextStyle(
                                            color: AppColors.yellow,
                                            fontSize: 14,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.keyboard_arrow_right,
                                  color: AppColors.gray,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 32,
            child: BigActionButton(
              text: 'Add New Exercise',
              textSize: 18,
              onPressed: () => _editSheet(context),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showPreview(BuildContext context, Exercise exercise) async {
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
              Row(
                children: [
                  MuscleGroupImage(exercise: exercise, size: 56),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exercise.name,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (exercise.muscleGroup != null)
                          Text(
                            exercise.muscleGroup!,
                            style: const TextStyle(color: AppColors.yellow),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (exercise.secondaryMuscleGroup != null) ...[
                const SizedBox(height: 12),
                Text(
                  'Secondary: ${exercise.secondaryMuscleGroup}',
                  style: const TextStyle(color: AppColors.gray),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    context.push('/exercise_progress/${exercise.id}');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.surfaceElevated,
                    foregroundColor: AppColors.yellow,
                  ),
                  child: const Text('Progress'),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        await context
                            .read<AppRepository>()
                            .deleteExercise(exercise.id);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.red,
                        side: const BorderSide(color: AppColors.red),
                      ),
                      child: const Text('Delete'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _editSheet(context, existing: exercise);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.yellow,
                        foregroundColor: AppColors.black,
                      ),
                      child: const Text('Edit'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _editSheet(BuildContext context, {Exercise? existing}) async {
    final name = TextEditingController(text: existing?.name ?? '');
    String? muscle = existing?.muscleGroup;
    String? secondary = existing?.secondaryMuscleGroup;

    List<String> secondaryFor(String? primary) {
      switch (primary) {
        case 'Back':
          return ['Upper back', 'Lower back'];
        case 'Chest':
          return ['Chest'];
        case 'Arms':
          return ['Biceps', 'Triceps', 'Forearms', 'Shoulders'];
        case 'Trapezius':
          return ['Trapezius'];
        case 'Legs':
          return ['Quads', 'Hamstrings', 'Calves', 'Glutes'];
        case 'Abs':
          return ['Abs'];
        default:
          return const [
            'Upper back',
            'Lower back',
            'Chest',
            'Abs',
            'Biceps',
            'Triceps',
            'Forearms',
            'Shoulders',
            'Trapezius',
            'Glutes',
            'Hamstrings',
            'Calves',
            'Quads',
          ];
      }
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            final secondaries = secondaryFor(muscle);
            return Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                20,
                24,
                24 + MediaQuery.viewInsetsOf(ctx).bottom,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      existing == null ? 'Add Exercise' : 'Edit Exercise',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _SheetField(
                      controller: name,
                      hint: 'Name',
                    ),
                    const SizedBox(height: 12),
                    _DropdownField(
                      label: muscle ?? 'Muscle Group',
                      options: MuscleAssets.primaryGroups,
                      onSelect: (v) => setLocal(() {
                        muscle = v;
                        final opts = secondaryFor(v);
                        secondary = opts.length == 1 ? opts.first : null;
                      }),
                    ),
                    const SizedBox(height: 12),
                    _DropdownField(
                      label: secondary ?? 'Secondary Muscle Group',
                      options: secondaries,
                      onSelect: (v) => setLocal(() => secondary = v),
                    ),
                    const SizedBox(height: 24),
                    BigActionButton(
                      text: 'Save',
                      textSize: 18,
                      onPressed: () async {
                        if (name.text.trim().isEmpty) return;
                        final ex = Exercise(
                          id: existing?.id,
                          name: name.text.trim(),
                          sets: existing?.sets ?? 0,
                          reps: existing?.reps ?? 0,
                          muscleGroup: muscle,
                          secondaryMuscleGroup: secondary,
                          restSeconds: existing?.restSeconds,
                        );
                        await context.read<AppRepository>().saveExercise(ex);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: AppColors.gray),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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
        backgroundColor: AppColors.surface,
        side: BorderSide.none,
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _SheetField extends StatelessWidget {
  const _SheetField({required this.controller, required this.hint});

  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.black,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.centerLeft,
      child: TextField(
        controller: controller,
        style: const TextStyle(color: AppColors.white),
        cursorColor: AppColors.white,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.gray),
        ),
      ),
    );
  }
}

class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.options,
    required this.onSelect,
  });

  final String label;
  final List<String> options;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.black,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          final picked = await showModalBottomSheet<String>(
            context: context,
            backgroundColor: AppColors.surface,
            builder: (ctx) => SafeArea(
              child: ListView(
                shrinkWrap: true,
                children: options
                    .map(
                      (o) => ListTile(
                        title: Text(
                          o,
                          style: const TextStyle(color: AppColors.white),
                        ),
                        onTap: () => Navigator.pop(ctx, o),
                      ),
                    )
                    .toList(),
              ),
            ),
          );
          if (picked != null) onSelect(picked);
        },
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: options.contains(label)
                        ? AppColors.white
                        : AppColors.gray,
                  ),
                ),
              ),
              const Icon(Icons.expand_more, color: AppColors.gray),
            ],
          ),
        ),
      ),
    );
  }
}
