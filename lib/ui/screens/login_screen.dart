import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../theme/app_colors.dart';
import '../components/gradient_scaffold.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signUp = false;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final repo = context.read<AppRepository>();
    final err = _signUp
        ? await repo.signUp(_email.text, _password.text)
        : await repo.signIn(_email.text, _password.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = err;
    });
    if (err != null) return;
    if (!repo.isSetupCompleted) {
      context.go('/setup_screen');
    } else {
      context.go('/main_tabs');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _signUp ? 'Create Account' : 'Welcome Back',
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 32,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _signUp
                  ? 'Local account — data stays on this device'
                  : 'Sign in with your local credentials',
              style: const TextStyle(color: AppColors.gray),
            ),
            const SizedBox(height: 32),
            _field(_email, 'Email', TextInputType.emailAddress),
            const SizedBox(height: 12),
            _field(_password, 'Password', TextInputType.visiblePassword,
                obscure: true),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: AppColors.red)),
            ],
            const SizedBox(height: 28),
            YellowButton(
              label: _busy
                  ? 'Please wait…'
                  : (_signUp ? 'Sign Up' : 'Sign In'),
              onPressed: _busy ? null : _submit,
              enabled: !_busy,
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => setState(() => _signUp = !_signUp),
              child: Text(
                _signUp
                    ? 'Already have an account? Sign in'
                    : 'Need an account? Sign up',
                style: const TextStyle(color: AppColors.yellow),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController c,
    String hint,
    TextInputType type, {
    bool obscure = false,
  }) {
    return TextField(
      controller: c,
      obscureText: obscure,
      keyboardType: type,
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
