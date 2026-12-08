import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../models/workout.dart';
import '../../theme/app_colors.dart';
import '../components/gradient_scaffold.dart';

class CreateWorkoutScreen extends StatefulWidget {
  const CreateWorkoutScreen({super.key});

  @override
  State<CreateWorkoutScreen> createState() => _CreateWorkoutScreenState();
}

class _CreateWorkoutScreenState extends State<CreateWorkoutScreen> {
  final _name = TextEditingController();
  String? _day;
  final _selected = <String>{};

  static const _days = ['Po', 'Út', 'St', 'Čt', 'Pá', 'So', 'Ne'];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a workout name')),
      );
      return;
    }
    final w = Workout(
      name: _name.text.trim(),
      exerciseIds: _selected.toList(),
      selectedDay: _day,
    );
    await context.read<AppRepository>().saveWorkout(w);
    if (!mounted) return;
    context.go('/workout_detail/${w.id}?origin=create');
  }

  @override
  Widget build(BuildContext context) {
    final exercises = context.watch<AppRepository>().exercises;
    return GradientScaffold(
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
                const Text('Create Workout',
                    style: TextStyle(
                        color: AppColors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: _name,
                  style: const TextStyle(color: AppColors.white),
                  decoration: InputDecoration(
                    hintText: 'Workout name',
                    hintStyle: const TextStyle(color: AppColors.gray),
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Day', style: TextStyle(color: AppColors.gray)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _days
                      .map((d) => ChoiceChip(
                            label: Text(d),
                            selected: _day == d,
                            selectedColor: AppColors.yellow,
                            labelStyle: TextStyle(
                              color:
                                  _day == d ? AppColors.black : AppColors.white,
                            ),
                            backgroundColor: AppColors.surface,
                            onSelected: (_) =>
                                setState(() => _day = _day == d ? null : d),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 16),
                const Text('Exercises',
                    style: TextStyle(color: AppColors.gray)),
                const SizedBox(height: 8),
                if (exercises.isEmpty)
                  const Text('Add exercises first from the Exercises list.',
                      style: TextStyle(color: AppColors.gray))
                else
                  ...exercises.map(
                    (e) => CheckboxListTile(
                      value: _selected.contains(e.id),
                      activeColor: AppColors.yellow,
                      checkColor: AppColors.black,
                      title: Text(e.name,
                          style: const TextStyle(color: AppColors.white)),
                      subtitle: Text(e.muscleGroup ?? '',
                          style: const TextStyle(color: AppColors.gray)),
                      onChanged: (v) => setState(() {
                        if (v == true) {
                          _selected.add(e.id);
                        } else {
                          _selected.remove(e.id);
                        }
                      }),
                    ),
                  ),
                const SizedBox(height: 24),
                YellowButton(label: 'Create', onPressed: _save),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
