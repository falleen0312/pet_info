import 'package:material_ui/material_ui.dart';

import '../shell/main_shell.dart';
import '../state/app_state.dart';
import '../state/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// 15. Profile page
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    return AppScaffold(
      appBarTitle: 'Me',
      children: [
        const SizedBox(height: 8),
        const Center(child: PetAvatar(radius: 52)),
        const SizedBox(height: 12),
        Text(s.userName,
            textAlign: TextAlign.center, style: AppText.section),
        Text(s.email, textAlign: TextAlign.center, style: AppText.label),
        const SectionTitle('Account Information'),
        _MenuTile(
          icon: Icons.person_outline,
          label: 'Personal Information',
          onTap: () => showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text('Personal Information', style: AppText.section),
              content: Text('Name: ${s.userName}\nEmail: ${s.email}',
                  style: AppText.body),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Close'))
              ],
            ),
          ),
        ),
        _MenuTile(
          icon: Icons.pets,
          label: 'Manage My Pets',
          onTap: () => MainShell.of(context)?.goToTab(MainShellState.tabPets),
        ),
        const SizedBox(height: 12),
        DangerButton(
          label: 'Log Out',
          icon: Icons.logout,
          onPressed: () async {
            final ok = await confirmDialog(context,
                title: 'Log out?',
                message: 'You will need to log in again to see your pets.',
                confirmLabel: 'Log Out',
                destructive: true);
            if (ok) await AuthService.instance.logout();
          },
        ),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile(
      {required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SurfaceCard(
        onTap: onTap,
        child: Row(children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: AppText.cardTitle)),
          const Icon(Icons.chevron_right, color: AppColors.text),
        ]),
      );
}
