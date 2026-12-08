import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../models/automation_config.dart';
import '../../theme/app_colors.dart';
import '../components/gradient_scaffold.dart';

class WorkoutLogicScreen extends StatelessWidget {
  const WorkoutLogicScreen({super.key});

  String _title(String type) => switch (type) {
        'autoWeightIncrease' => 'Auto Weight Increase',
        'dumbbellWeightChange' => 'Dumbbell Weight Change',
        'absSettings' => 'Abs Settings',
        'ignoreOneKg' => 'Ignore 1 kg',
        _ => type,
      };

  Future<void> _add(BuildContext context) async {
    final repo = context.read<AppRepository>();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Add Automation',
            style: TextStyle(color: AppColors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final t in [
              'autoWeightIncrease',
              'dumbbellWeightChange',
              'absSettings',
              'ignoreOneKg',
            ])
              ListTile(
                title: Text(_title(t),
                    style: const TextStyle(color: AppColors.white)),
                onTap: () async {
                  final list = [...repo.automations, AutomationConfig(automationType: t)];
                  await repo.saveAutomations(list);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();
    final list = repo.automations;

    return GradientScaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.yellow,
        foregroundColor: AppColors.black,
        onPressed: () => _add(context),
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
                const Text('Workout Logic',
                    style: TextStyle(
                        color: AppColors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(
                    child: Text('No automations yet',
                        style: TextStyle(color: AppColors.gray)))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final a = list[i];
                      return SurfaceCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(_title(a.automationType),
                                      style: const TextStyle(
                                          color: AppColors.white,
                                          fontWeight: FontWeight.w600)),
                                ),
                                Switch(
                                  value: a.isEnabled,
                                  activeThumbColor: AppColors.yellow,
                                  onChanged: (v) async {
                                    a.isEnabled = v;
                                    await repo.saveAutomations([...list]);
                                  },
                                ),
                                IconButton(
                                  onPressed: () async {
                                    final next = [...list]..removeAt(i);
                                    await repo.saveAutomations(next);
                                  },
                                  icon: const Icon(Icons.delete_outline,
                                      color: AppColors.red),
                                ),
                              ],
                            ),
                            Text(
                              'Sets ${a.targetSets} · Reps ${a.targetReps} · +${a.weightToAdd} ${repo.weightUnit}',
                              style: const TextStyle(
                                  color: AppColors.gray, fontSize: 13),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: _field(
                                    'Sets',
                                    a.targetSets,
                                    (v) async {
                                      a.targetSets = v;
                                      await repo.saveAutomations([...list]);
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _field(
                                    'Reps',
                                    a.targetReps,
                                    (v) async {
                                      a.targetReps = v;
                                      await repo.saveAutomations([...list]);
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _field(
                                    'Add',
                                    a.weightToAdd,
                                    (v) async {
                                      a.weightToAdd = v;
                                      await repo.saveAutomations([...list]);
                                    },
                                  ),
                                ),
                              ],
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

  Widget _field(String hint, String value, ValueChanged<String> onChanged) {
    return TextFormField(
      initialValue: value,
      style: const TextStyle(color: AppColors.white, fontSize: 13),
      decoration: InputDecoration(
        labelText: hint,
        labelStyle: const TextStyle(color: AppColors.gray, fontSize: 11),
        isDense: true,
        filled: true,
        fillColor: AppColors.black,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
      ),
      onChanged: onChanged,
    );
  }
}
