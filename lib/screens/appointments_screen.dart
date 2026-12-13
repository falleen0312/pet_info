import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/appointment_card.dart';
import '../widgets/common.dart';
import '../widgets/notification_bell.dart';
import 'appointment_details_screen.dart';
import 'appointment_form_screen.dart';

/// 8. Appointment page (Reminders tab)
class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});

  void _open(BuildContext context, String id) =>
      Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => AppointmentDetailsScreen(appointmentId: id)));

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final list = AppState.instance.upcoming;
        final next = list.isEmpty ? null : list.first;
        final others = list.skip(1).toList();
        return AppScaffold(
          actions: const [NotificationBell()],
          children: [
            const SizedBox(height: 8),
            Text('Appointment Reminders', style: AppText.title),
            const SizedBox(height: 2),
            Text.rich(
              TextSpan(children: [
                const TextSpan(
                    text: 'Appointments you schedule.'),
              ]),
              style: AppText.label,
            ),
            const SectionTitle('Upcoming Appointment'),
            if (next != null)
              AppointmentCard(
                  appointment: next, onView: () => _open(context, next.id))
            else
              SurfaceCard(
                  child: Text('No upcoming appointments.', style: AppText.body)),
            const SizedBox(height: 4),
            Row(children: [
              Expanded(child: Text('All Reminders', style: AppText.section)),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const AppointmentFormScreen())),
                icon: const Icon(Icons.add, size: 20),
                label: const Text('Add Appointment'),
              ),
            ]),
            const SizedBox(height: 12),
            // Every card now has a visible "View Details" button.
            for (final a in others)
              AppointmentCard(
                  appointment: a, onView: () => _open(context, a.id)),
          ],
        );
      },
    );
  }
}
