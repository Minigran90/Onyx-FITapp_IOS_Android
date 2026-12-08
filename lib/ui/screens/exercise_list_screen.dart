import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../models/exercise.dart';
import '../../theme/app_colors.dart';
import '../components/gradient_scaffold.dart';
import '../utils/muscle_assets.dart';

class ExerciseListScreen extends StatelessWidget {
  const ExerciseListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();
    final list = [...repo.exercises]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return GradientScaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.yellow,
        foregroundColor: AppColors.black,
        onPressed: () => _editDialog(context),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back, color: AppColors.white),
                ),
                const Text('Exercises',
                    style: TextStyle(
                        color: AppColors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(
                    child: Text('No exercises yet',
                        style: TextStyle(color: AppColors.gray)))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final e = list[i];
                      final asset = MuscleAssets.forExercise(
                          e.muscleGroup, e.secondaryMuscleGroup);
                      return SurfaceCard(
                        onTap: () => _editDialog(context, existing: e),
                        child: Row(
                          children: [
                            if (asset != null)
                              Image.asset(asset, width: 48, height: 48)
                            else
                              const Icon(Icons.fitness_center,
                                  color: AppColors.yellow, size: 40),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(e.name,
                                      style: const TextStyle(
                                          color: AppColors.white,
                                          fontWeight: FontWeight.w600)),
                                  Text(
                                    [
                                      if (e.muscleGroup != null) e.muscleGroup!,
                                      if (e.secondaryMuscleGroup != null)
                                        e.secondaryMuscleGroup!,
                                      if (e.sets > 0) '${e.sets}×${e.reps}',
                                    ].join(' · '),
                                    style: const TextStyle(
                                        color: AppColors.gray, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => repo.deleteExercise(e.id),
                              icon: const Icon(Icons.delete_outline,
                                  color: AppColors.red),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _editDialog(BuildContext context, {Exercise? existing}) async {
    final name = TextEditingController(text: existing?.name ?? '');
    final sets = TextEditingController(text: '${existing?.sets ?? 3}');
    final reps = TextEditingController(text: '${existing?.reps ?? 10}');
    String? muscle = existing?.muscleGroup;
    String? secondary = existing?.secondaryMuscleGroup;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(existing == null ? 'Add exercise' : 'Edit exercise',
              style: const TextStyle(color: AppColors.white)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  style: const TextStyle(color: AppColors.white),
                  decoration: const InputDecoration(
                    hintText: 'Name',
                    hintStyle: TextStyle(color: AppColors.gray),
                  ),
                ),
                TextField(
                  controller: sets,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: AppColors.white),
                  decoration: const InputDecoration(
                    hintText: 'Sets',
                    hintStyle: TextStyle(color: AppColors.gray),
                  ),
                ),
                TextField(
                  controller: reps,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: AppColors.white),
                  decoration: const InputDecoration(
                    hintText: 'Reps',
                    hintStyle: TextStyle(color: AppColors.gray),
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: muscle,
                  dropdownColor: AppColors.surface,
                  style: const TextStyle(color: AppColors.white),
                  decoration: const InputDecoration(
                    labelText: 'Muscle group',
                    labelStyle: TextStyle(color: AppColors.gray),
                  ),
                  items: MuscleAssets.primaryGroups
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (v) => setLocal(() => muscle = v),
                ),
                TextField(
                  controller: TextEditingController(text: secondary ?? ''),
                  style: const TextStyle(color: AppColors.white),
                  onChanged: (v) => secondary = v,
                  decoration: const InputDecoration(
                    hintText: 'Secondary muscle (optional)',
                    hintStyle: TextStyle(color: AppColors.gray),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: AppColors.gray)),
            ),
            TextButton(
              onPressed: () async {
                if (name.text.trim().isEmpty) return;
                final ex = Exercise(
                  id: existing?.id,
                  name: name.text.trim(),
                  sets: int.tryParse(sets.text) ?? 0,
                  reps: int.tryParse(reps.text) ?? 0,
                  muscleGroup: muscle,
                  secondaryMuscleGroup:
                      secondary?.trim().isEmpty == true ? null : secondary?.trim(),
                );
                await context.read<AppRepository>().saveExercise(ex);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save', style: TextStyle(color: AppColors.yellow)),
            ),
          ],
        ),
      ),
    );
  }
}
