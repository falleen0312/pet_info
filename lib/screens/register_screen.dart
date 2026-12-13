import 'package:material_ui/material_ui.dart';

import '../state/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';

/// Register page
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final r = await AuthService.instance.register(
        name: _name.text, email: _email.text, password: _password.text);
    if (!mounted) return;
    if (r.ok) {
      // AuthGate now shows the app underneath; close this page.
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      setState(() {
        _busy = false;
        _error = r.error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      showBack: true,
      breadcrumb: 'Log In › Register',
      children: [
        const PageTitle('Create Account'),
        Text('Register to start tracking your pets.', style: AppText.label),
        const SizedBox(height: 16),
        if (_error != null) ErrorBanner(_error!),
        Form(
          key: _form,
          child: Column(
            children: [
              AppTextField(
                  label: 'Full Name',
                  hint: 'Enter your name',
                  controller: _name),
              AppTextField(
                label: 'Email',
                hint: 'Enter your email',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                validator: validateEmail,
              ),
              AppPasswordField(
                controller: _password,
                hint: 'Create a password',
                helper: 'At least 8 characters',
                validator: (v) => (v == null || v.length < 8)
                    ? 'Use at least 8 characters'
                    : null,
              ),
              AppPasswordField(
                controller: _confirm,
                label: 'Confirm Password',
                hint: 'Re-enter your password',
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Please confirm your password'
                    : (v != _password.text ? 'Passwords do not match' : null),
              ),
            ],
          ),
        ),
        PrimaryButton(
          label: _busy ? 'Creating account…' : 'Create Account',
          onPressed: _busy ? () {} : _submit,
        ),
      ],
    );
  }
}
