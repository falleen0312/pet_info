import 'package:material_ui/material_ui.dart';

import 'screens/auth_gate.dart';
import 'state/auth_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService.instance.init(); // restores the last logged-in account
  runApp(const PetInfoApp());
}

class PetInfoApp extends StatelessWidget {
  const PetInfoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PetInfo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AuthGate(),
    );
  }
}
