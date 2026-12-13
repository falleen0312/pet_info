import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'appointment_form_screen.dart';

/// 10. Appointment details page
class AppointmentDetailsScreen extends StatelessWidget {
  const AppointmentDetailsScreen({super.key, required this.appointmentId});
  final String appointmentId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final s = AppState.instance;
        final a = s.appointmentById(appointmentId);
        if (a == null) return const AppScaffold(showBack: true, children: []);
        final pet = s.petById(a.petId);
        return AppScaffold(
          showBack: true,
          breadcrumb: 'Reminders › Appointment Details',
          actionLabel: 'Edit',
          onAction: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => AppointmentFormScreen(appointment: a))),
          children: [
            Text("${pet?.name ?? 'Pet'}'s Appointment", style: AppText.title),
            const SizedBox(height: 8),
            const Align(
                alignment: Alignment.centerLeft,
                child: StatusChip('Upcoming', ChipKind.upcoming)),
            const SectionTitle('Appointment Information'),
            InfoCard(rows: [
              ('Pet Name', pet?.name ?? '-'),
              ('Appointment', a.type),
              ('Date', fmtDate(a.date)),
              ('Time', fmtTime(a.time)),
              ('Clinic', a.clinic),
              ('Additional Notes', a.notes.isEmpty ? '-' : a.notes),
            ]),
            const SizedBox(height: 8),
            DangerButton(
              label: 'Cancel Appointment',
              onPressed: () async {
                final nav = Navigator.of(context);
                final ok = await confirmDialog(
                  context,
                  title: 'Cancel appointment?',
                  message:
                      'This will remove ${pet?.name ?? 'the pet'}\'s ${a.type.toLowerCase()} on ${fmtDate(a.date)}.',
                  confirmLabel: 'Cancel Appointment',
                  destructive: true,
                );
                if (!ok) return;
                nav.pop();
                s.removeAppointment(a.id);
              },
            ),
          ],
        );
      },
    );
  }
}
