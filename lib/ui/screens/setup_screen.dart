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
  late final TextEditingController _name;
  late final TextEditingController _weight;
  late final TextEditingController _height;
  late final TextEditingController _age;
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
  void initState() {
    super.initState();
    final repo = context.read<AppRepository>();
    _name = TextEditingController(text: repo.userName ?? '');
    _weight = TextEditingController(
      text: (repo.weight != null && repo.weight! > 0)
          ? '${repo.weight}'
          : '',
    );
    _height = TextEditingController(
      text: (repo.height != null && repo.height! > 0)
          ? '${repo.height}'
          : '',
    );
    _age = TextEditingController(
      text: (repo.age != null && repo.age! > 0) ? '${repo.age}' : '',
    );
    _goal = repo.fitnessGoal ?? '';
    _level = repo.experienceLevel ?? '';
    _unit = repo.weightUnit.isNotEmpty ? repo.weightUnit : 'kg';
  }

  @override
  void dispose() {
    _name.dispose();
    _weight.dispose();
    _height.dispose();
    _age.dispose();
    super.dispose();
  }

  bool get _isValid {
    final w = double.tryParse(_weight.text);
    final h = double.tryParse(_height.text);
    final a = int.tryParse(_age.text);
    return _name.text.trim().isNotEmpty &&
        w != null &&
        w > 0 &&
        h != null &&
        h > 0 &&
        a != null &&
        a > 0 &&
        _goal.isNotEmpty &&
        _level.isNotEmpty;
  }

  Future<void> _save() async {
    if (!_isValid) return;
    await context.read<AppRepository>().completeSetup(
          name: _name.text.trim(),
          weight: double.parse(_weight.text),
          height: double.parse(_height.text),
          age: int.parse(_age.text),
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
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Let's Set Up Your Profile",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.white,
                fontSize: 32,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Help us personalize your fitness journey',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.gray, fontSize: 16),
            ),
            const SizedBox(height: 32),
            _ModernInputField(
              controller: _name,
              placeholder: 'Username',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            _ModernInputField(
              controller: _weight,
              placeholder: 'Enter your weight',
              unit: _unit,
              number: true,
              decimal: true,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            _ModernInputField(
              controller: _height,
              placeholder: 'Enter your height',
              unit: 'cm',
              number: true,
              decimal: true,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            _ModernInputField(
              controller: _age,
              placeholder: 'Enter your age',
              unit: 'years',
              number: true,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 24),
            const Text(
              'Weight Unit',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: ['kg', 'lbs'].map((u) {
                final selected = _unit == u;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: u == 'kg' ? 12 : 0),
                    child: SizedBox(
                      height: 50,
                      child: Material(
                        color: selected ? AppColors.yellow : AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => setState(() => _unit = u),
                          child: Center(
                            child: Text(
                              u,
                              style: TextStyle(
                                color: selected
                                    ? AppColors.black
                                    : AppColors.white,
                                fontSize: 16,
                                fontWeight: selected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            const Text(
              'Fitness Goal',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ..._goals.map(
              (g) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _GoalButton(
                  text: g,
                  selected: _goal == g,
                  onTap: () => setState(() => _goal = g),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Experience Level',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ..._levels.map(
              (l) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _GoalButton(
                  text: l,
                  selected: _level == l,
                  onTap: () => setState(() => _level = l),
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (!_isValid)
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Text(
                  'Please fill in all fields to continue',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.red, fontSize: 14),
                ),
              ),
            BigActionButton(
              text: 'Continue',
              onPressed: _save,
              enabled: _isValid,
              textSize: 18,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _ModernInputField extends StatelessWidget {
  const _ModernInputField({
    required this.controller,
    required this.placeholder,
    this.unit,
    this.number = false,
    this.decimal = false,
    this.onChanged,
  });

  final TextEditingController controller;
  final String placeholder;
  final String? unit;
  final bool number;
  final bool decimal;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              keyboardType: number
                  ? TextInputType.numberWithOptions(decimal: decimal)
                  : TextInputType.text,
              style: const TextStyle(color: AppColors.white, fontSize: 16),
              cursorColor: AppColors.white,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: placeholder,
                hintStyle:
                    const TextStyle(color: AppColors.gray, fontSize: 16),
              ),
            ),
          ),
          if (unit != null) ...[
            const SizedBox(width: 8),
            Text(
              unit!,
              style: const TextStyle(color: AppColors.gray, fontSize: 16),
            ),
          ],
        ],
      ),
    );
  }
}

class _GoalButton extends StatelessWidget {
  const _GoalButton({
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: Material(
        color: selected ? AppColors.surface : AppColors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: selected
              ? const BorderSide(color: AppColors.yellow, width: 2)
              : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: selected ? AppColors.yellow : AppColors.gray,
                fontSize: 16,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
