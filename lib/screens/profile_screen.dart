import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../shell/main_shell.dart';
import '../state/app_state.dart';
import '../state/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

enum _PhotoAction { camera, gallery, remove }

/// 15. Profile page
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  /// Lets the user take / choose / remove their profile picture.
  Future<void> _changePhoto(BuildContext context) async {
    final hasPhoto = AppState.instance.profilePhoto != null;
    final action = await showModalBottomSheet<_PhotoAction>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Profile photo', style: AppText.section),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.photo_camera_outlined,
                    color: AppColors.primary),
                title: Text('Take a photo', style: AppText.body),
                onTap: () => Navigator.pop(ctx, _PhotoAction.camera),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.photo_library_outlined,
                    color: AppColors.primary),
                title: Text('Choose from gallery', style: AppText.body),
                onTap: () => Navigator.pop(ctx, _PhotoAction.gallery),
              ),
              if (hasPhoto)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.delete_outline,
                      color: AppColors.error),
                  title: Text('Remove photo',
                      style: AppText.body.copyWith(color: AppColors.error)),
                  onTap: () => Navigator.pop(ctx, _PhotoAction.remove),
                ),
            ],
          ),
        ),
      ),
    );
    if (action == null) return;
    if (action == _PhotoAction.remove) {
      AppState.instance.setProfilePhoto(null);
      return;
    }
    try {
      final file = await ImagePicker().pickImage(
        source: action == _PhotoAction.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 80,
      );
      if (file == null) return;
      final Uint8List bytes = await file.readAsBytes();
      AppState.instance.setProfilePhoto(bytes);
    } catch (_) {
      if (context.mounted) {
        showAppSnack(
            context, 'Could not open the camera or gallery on this device');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final s = AppState.instance;
        return AppScaffold(
          appBarTitle: 'Me',
          children: [
            const SizedBox(height: 8),
            Center(
              child: GestureDetector(
                onTap: () => _changePhoto(context),
                child: Stack(
                  children: [
                    PetAvatar(radius: 52, photo: s.profilePhoto),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                            color: AppColors.primary, shape: BoxShape.circle),
                        child: const Icon(Icons.photo_camera,
                            size: 20, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Center(
              child: TextButton(
                onPressed: () => _changePhoto(context),
                child: Text(s.profilePhoto == null
                    ? 'Add Profile Photo'
                    : 'Change Profile Photo'),
              ),
            ),
            const SizedBox(height: 4),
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
              onTap: () =>
                  MainShell.of(context)?.goToTab(MainShellState.tabPets),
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
      },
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
