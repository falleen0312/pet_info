import 'package:material_ui/material_ui.dart';

import '../state/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';
import 'register_screen.dart';

/// Login page
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final r = await AuthService.instance
        .login(email: _email.text, password: _password.text);
    if (!mounted) return;
    // On success AuthGate swaps to the app, so only failures are handled here.
    if (!r.ok) {
      setState(() {
        _busy = false;
        _error = r.error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            Center(
              child: Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                    color: AppColors.primary, shape: BoxShape.circle),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Image.asset('assets/images/paw_white.png'),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('PetInfo',
                textAlign: TextAlign.center,
                style: AppText.title.copyWith(fontSize: 28)),
            const SizedBox(height: 4),
            Text("Keep your pets' health records and appointments in one place.",
                textAlign: TextAlign.center, style: AppText.label),
            const SizedBox(height: 32),
            Text('Log In', style: AppText.section),
            const SizedBox(height: 12),
            if (_error != null) ErrorBanner(_error!),
            Form(
              key: _form,
              child: Column(
                children: [
                  AppTextField(
                    label: 'Email',
                    hint: 'Enter your email',
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    validator: validateEmail,
                  ),
                  AppPasswordField(controller: _password),
                ],
              ),
            ),
            PrimaryButton(
              label: _busy ? 'Logging in…' : 'Log In',
              onPressed: _busy ? () {} : _submit,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Don't have an account?", style: AppText.label),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const RegisterScreen())),
                  child: const Text('Register'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
