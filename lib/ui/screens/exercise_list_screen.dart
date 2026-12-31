import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../models/exercise.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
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
    list.sort(Exercise.compareByMuscleThenName);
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
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppColors.white,
                      ),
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
                            onTap: () => _editSheet(context, existing: e),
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
                                      if (e.muscleLabel != null)
                                        Text(
                                          e.muscleLabel!,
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

  Future<void> _editSheet(BuildContext context, {Exercise? existing}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _ExerciseEditSheet(existing: existing),
    );
  }
}

class _ExerciseEditSheet extends StatefulWidget {
  const _ExerciseEditSheet({this.existing});

  final Exercise? existing;

  @override
  State<_ExerciseEditSheet> createState() => _ExerciseEditSheetState();
}

class _ExerciseEditSheetState extends State<_ExerciseEditSheet> {
  late final TextEditingController _name;
  late String? _muscle;
  late String? _secondary;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _muscle = widget.existing?.muscleGroup;
    _secondary = widget.existing?.secondaryMuscleGroup;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  List<String> _secondaryFor(String? primary) {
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

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) return;
    final existing = widget.existing;
    final ex = Exercise(
      id: existing?.id,
      name: _name.text.trim(),
      sets: existing?.sets ?? 0,
      reps: existing?.reps ?? 0,
      muscleGroup: _muscle,
      secondaryMuscleGroup: _secondary,
      restSeconds: existing?.restSeconds,
    );
    await context.read<AppRepository>().saveExercise(ex);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null) return;
    final repo = context.read<AppRepository>();
    Navigator.pop(context);
    await repo.deleteExercise(existing.id);
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    final secondaries = _secondaryFor(_muscle);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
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
                existing == null ? 'Add Exercise' : 'Edit Exercise',
                style: AppTypography.titleLarge,
              ),
              const SizedBox(height: 16),
              _SheetGroup(
                children: [
                  _SheetField(
                    controller: _name,
                    label: 'Name',
                    hint: 'Exercise name',
                  ),
                  const _SheetDivider(),
                  _DropdownField(
                    label: 'Muscle Group',
                    value: _muscle,
                    placeholder: 'Select muscle group',
                    options: MuscleAssets.primaryGroups,
                    onSelect: (v) => setState(() {
                      _muscle = v;
                      final opts = _secondaryFor(v);
                      _secondary = opts.length == 1 ? opts.first : null;
                    }),
                  ),
                  const _SheetDivider(),
                  _DropdownField(
                    label: 'Secondary Muscle Group',
                    value: _secondary,
                    placeholder: 'Select secondary group',
                    options: secondaries,
                    onSelect: (v) => setState(() => _secondary = v),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ListenableBuilder(
                listenable: _name,
                builder: (_, _) {
                  final canSave = _name.text.trim().isNotEmpty;
                  return BigActionButton(
                    text: 'Save',
                    textSize: 18,
                    enabled: canSave,
                    onPressed: canSave ? _save : null,
                  );
                },
              ),
              if (existing != null) ...[
                const SizedBox(height: 12),
                _SheetGroup(
                  borderColor: AppColors.red.withValues(alpha: 0.35),
                  children: [
                    _SheetAction(
                      label: 'Delete',
                      color: AppColors.red,
                      onTap: _delete,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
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

class _SheetGroup extends StatelessWidget {
  const _SheetGroup({
    required this.children,
    this.borderColor = AppColors.outline,
  });

  final List<Widget> children;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class _SheetDivider extends StatelessWidget {
  const _SheetDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: AppColors.outline.withValues(alpha: 0.55),
    );
  }
}

class _SheetAction extends StatelessWidget {
  const _SheetAction({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0x00000000),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 52,
          width: double.infinity,
          child: Center(
            child: Text(
              label,
              style: AppTypography.bodyLarge.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetField extends StatelessWidget {
  const _SheetField({
    required this.controller,
    required this.label,
    required this.hint,
  });

  final TextEditingController controller;
  final String label;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.bodyMedium.copyWith(fontSize: 12)),
          TextField(
            controller: controller,
            style: const TextStyle(color: AppColors.white, fontSize: 16),
            cursorColor: AppColors.white,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              hintText: hint,
              hintStyle: const TextStyle(color: AppColors.gray, fontSize: 16),
              contentPadding: const EdgeInsets.only(top: 6),
            ),
          ),
        ],
      ),
    );
  }
}

class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.value,
    required this.placeholder,
    required this.options,
    required this.onSelect,
  });

  final String label;
  final String? value;
  final String placeholder;
  final List<String> options;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null && value!.isNotEmpty;
    return Material(
      color: const Color(0x00000000),
      child: InkWell(
        onTap: () async {
          final picked = await showModalBottomSheet<String>(
            context: context,
            backgroundColor: AppColors.surfaceElevated,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            builder: (ctx) => SafeArea(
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
                    Text(label, style: AppTypography.titleLarge),
                    const SizedBox(height: 16),
                    _SheetGroup(
                      children: [
                        for (var i = 0; i < options.length; i++) ...[
                          _PickerRow(
                            label: options[i],
                            selected: options[i] == value,
                            onTap: () => Navigator.pop(ctx, options[i]),
                          ),
                          if (i < options.length - 1) const _SheetDivider(),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
          if (picked != null) onSelect(picked);
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AppTypography.bodyMedium.copyWith(fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      hasValue ? value! : placeholder,
                      style: TextStyle(
                        color: hasValue ? AppColors.white : AppColors.gray,
                        fontSize: 16,
                      ),
                    ),
                  ],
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

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0x00000000),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 52,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: AppTypography.bodyLarge.copyWith(
                      color: selected ? AppColors.yellow : AppColors.white,
                      fontWeight: selected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ),
                if (selected)
                  const Icon(Icons.check, color: AppColors.yellow, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
