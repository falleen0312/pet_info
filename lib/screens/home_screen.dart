import 'package:material_ui/material_ui.dart';

import '../shell/main_shell.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/appointment_card.dart';
import '../widgets/common.dart';
import '../widgets/notification_bell.dart';
import 'appointment_details_screen.dart';
import 'medical_records_screen.dart';
import 'pet_form_screen.dart';

/// 1. Home page
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static bool _launchAlertShown = false;

  @override
  void initState() {
    super.initState();
    // Pop-up style alert once per app launch (usability finding: notifications).
    if (_launchAlertShown) return;
    _launchAlertShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final s = AppState.instance;
      final next = s.nextAppointment;
      if (next == null) return;
      final pet = s.petById(next.petId);
      final nav = Navigator.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          duration: const Duration(seconds: 8),
          showCloseIcon: true,
          closeIconColor: Colors.white,
          content: Text(
              'Reminder: ${pet?.name ?? 'Your pet'} – ${next.type}, ${fmtDate(next.date)} at ${fmtTime(next.time)}'),
          action: SnackBarAction(
            label: 'View',
            textColor: AppColors.secondary,
            onPressed: () => nav.push(MaterialPageRoute(
                builder: (_) =>
                    AppointmentDetailsScreen(appointmentId: next.id))),
          ),
        ));
    });
  }

  Future<void> _openMedicalRecords(BuildContext context) async {
    final pets = AppState.instance.pets;
    final nav = Navigator.of(context);
    if (pets.isEmpty) {
      showAppSnack(context, 'Add a pet first to see medical records');
      return;
    }
    MaterialPageRoute<void> routeFor(String id) => MaterialPageRoute(
        builder: (_) => MedicalRecordsScreen(petId: id));
    if (pets.length == 1) {
      nav.push(routeFor(pets.first.id));
      return;
    }
    final id = await showModalBottomSheet<String>(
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
              Text("Whose medical records?", style: AppText.section),
              const SizedBox(height: 8),
              for (final p in pets)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: PetAvatar(radius: 22, photo: p.photoBytes),
                  title: Text(p.name, style: AppText.cardTitle),
                  subtitle: Text('${p.species} · ${ageText(p.dob)}',
                      style: AppText.label),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pop(ctx, p.id),
                ),
            ],
          ),
        ),
      ),
    );
    if (id != null) nav.push(routeFor(id));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final s = AppState.instance;
        final next = s.nextAppointment;
        return AppScaffold(
          actions: const [NotificationBell()],
          children: [
            const SizedBox(height: 8),
            Text('Hello, ${s.firstName}!', style: AppText.title),
            const SizedBox(height: 4),
            Text("Manage your pets' information.", style: AppText.label),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                  child: _StatCard(
                      value: '${s.pets.length} Pets',
                      label: 'Registered pets',
                      icon: Icons.pets)),
              const SizedBox(width: 12),
              Expanded(
                  child: _StatCard(
                      value: '${s.appointments.length} Upcoming',
                      label: 'Appointment',
                      icon: Icons.calendar_month)),
            ]),
            const SectionTitle('Quick Access'),
            _MedicalRecordsShortcut(onTap: () => _openMedicalRecords(context)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: _QuickTile(
                  icon: Icons.vaccines_outlined,
                  label: 'Pet Vaccines',
                  onTap: () => MainShell.of(context)
                      ?.goToTab(MainShellState.tabGuide),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickTile(
                  icon: Icons.add_circle_outline,
                  label: 'Add New Pet',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const PetFormScreen())),
                ),
              ),
            ]),
            const SizedBox(height: 4),
            const SectionTitle('Upcoming Appointment'),
            if (next != null)
              AppointmentCard(
                appointment: next,
                onView: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) =>
                        AppointmentDetailsScreen(appointmentId: next.id))),
              )
            else
              SurfaceCard(
                child: Text('No upcoming appointments.', style: AppText.body),
              ),
          ],
        );
      },
    );
  }
}

class _MedicalRecordsShortcut extends StatelessWidget {
  const _MedicalRecordsShortcut({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(40),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.folder_outlined, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Medical Records',
                      style: AppText.section.copyWith(color: Colors.white)),
                  Text("View your pets' health history",
                      style: AppText.label.copyWith(color: Colors.white)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white),
          ]),
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile(
      {required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SurfaceCard(
        margin: EdgeInsets.zero,
        onTap: onTap,
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 26),
            const SizedBox(height: 8),
            Text(label,
                textAlign: TextAlign.center, style: AppText.cardTitle),
          ],
        ),
      );
}

class _StatCard extends StatelessWidget {
  const _StatCard(
      {required this.value, required this.label, required this.icon});
  final String value, label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => SurfaceCard(
        margin: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(height: 8),
            Text(value,
                style: AppText.section.copyWith(color: AppColors.primary)),
            Text(label, style: AppText.caption),
          ],
        ),
      );
}
