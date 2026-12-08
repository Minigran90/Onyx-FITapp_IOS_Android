import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../theme/app_colors.dart';
import '../components/gradient_scaffold.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _name = TextEditingController();
  final _weight = TextEditingController();
  final _height = TextEditingController();
  final _age = TextEditingController();
  String _goal = '';
  String _level = '';
  String _unit = 'kg';

  static const _goals = [
    'Build Muscle',
    'Lose Weight',
    'Get Stronger',
    'Stay Fit',
    'Improve Endurance',
  ];
  static const _levels = ['Beginner', 'Intermediate', 'Advanced'];

  @override
  void dispose() {
    _name.dispose();
    _weight.dispose();
    _height.dispose();
    _age.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final w = double.tryParse(_weight.text) ?? 0;
    final h = double.tryParse(_height.text) ?? 0;
    final a = int.tryParse(_age.text) ?? 0;
    if (_name.text.trim().isEmpty || w <= 0 || h <= 0 || a <= 0 ||
        _goal.isEmpty || _level.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }
    await context.read<AppRepository>().completeSetup(
          name: _name.text.trim(),
          weight: w,
          height: h,
          age: a,
          goal: _goal,
          level: _level,
          unit: _unit,
        );
    if (!mounted) return;
    context.go('/main_tabs');
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Let's Set Up Your Profile",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.white,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Help us personalize your fitness journey',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.gray),
            ),
            const SizedBox(height: 28),
            _input(_name, 'Name'),
            const SizedBox(height: 10),
            _input(_weight, 'Weight', number: true),
            const SizedBox(height: 10),
            _input(_height, 'Height (cm)', number: true),
            const SizedBox(height: 10),
            _input(_age, 'Age', number: true),
            const SizedBox(height: 20),
            const Text('Goal', style: TextStyle(color: AppColors.gray)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _goals
                  .map((g) => ChoiceChip(
                        label: Text(g),
                        selected: _goal == g,
                        selectedColor: AppColors.yellow,
                        labelStyle: TextStyle(
                          color: _goal == g ? AppColors.black : AppColors.white,
                        ),
                        backgroundColor: AppColors.surface,
                        onSelected: (_) => setState(() => _goal = g),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 16),
            const Text('Experience', style: TextStyle(color: AppColors.gray)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _levels
                  .map((l) => ChoiceChip(
                        label: Text(l),
                        selected: _level == l,
                        selectedColor: AppColors.yellow,
                        labelStyle: TextStyle(
                          color: _level == l ? AppColors.black : AppColors.white,
                        ),
                        backgroundColor: AppColors.surface,
                        onSelected: (_) => setState(() => _level = l),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 16),
            const Text('Unit', style: TextStyle(color: AppColors.gray)),
            const SizedBox(height: 8),
            Row(
              children: ['kg', 'lbs']
                  .map((u) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(u),
                          selected: _unit == u,
                          selectedColor: AppColors.yellow,
                          labelStyle: TextStyle(
                            color: _unit == u ? AppColors.black : AppColors.white,
                          ),
                          backgroundColor: AppColors.surface,
                          onSelected: (_) => setState(() => _unit = u),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 32),
            YellowButton(label: 'Continue', onPressed: _save),
          ],
        ),
      ),
    );
  }

  Widget _input(TextEditingController c, String hint, {bool number = false}) {
    return TextField(
      controller: c,
      keyboardType: number
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      style: const TextStyle(color: AppColors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.gray),
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
