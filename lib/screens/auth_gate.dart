import 'package:material_ui/material_ui.dart';

import '../shell/main_shell.dart';
import '../state/auth_service.dart';
import 'login_screen.dart';

/// Shows the Login screen until someone is signed in, then the app.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthService.instance,
      builder: (context, _) => AuthService.instance.isLoggedIn
          ? const MainShell()
          : const LoginScreen(),
    );
  }
}
