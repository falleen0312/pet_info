import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/appointment_status_chip.dart';
import '../widgets/common.dart';
import '../widgets/notice_banner.dart';
import 'appointment_form_screen.dart';

/// 10. Appointment details page
class AppointmentDetailsScreen extends StatelessWidget {
  const AppointmentDetailsScreen({super.key, required this.appointmentId});
  final String appointmentId;

  /// "Are you sure it's done?" pop-up. Returns true only if the user confirms.
  Future<bool> _confirmDone(
      BuildContext context, String petName, String type) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Mark as done?', style: AppText.section),
        content: Text(
            'Confirm that $petName\'s ${type.toLowerCase()} appointment has been completed.',
            style: AppText.body),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Not yet')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Yes, it\'s done')),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final s = AppState.instance;
        final a = s.appointmentById(appointmentId);
        if (a == null) return const AppScaffold(showBack: true, children: []);
        final pet = s.petById(a.petId);
        final status = a.statusAt(DateTime.now());
        final done = status == ApptStatus.completed;
        return AppScaffold(
          showBack: true,
          breadcrumb: 'Reminders › Appointment Details',
          actionLabel: 'Edit',
          onAction: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => AppointmentFormScreen(appointment: a))),
          children: [
            Text("${pet?.name ?? 'Pet'}'s Appointment", style: AppText.title),
            const SizedBox(height: 8),
            Align(
                alignment: Alignment.centerLeft,
                child: AppointmentStatusChip(status)),
            if (status == ApptStatus.overdue) ...[
              const SizedBox(height: 12),
              const NoticeBanner(
                  'Did this appointment happen? Mark it as done or reschedule it.'),
            ],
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
            if (!done) ...[
              PrimaryButton(
                label: 'Mark as Done',
                icon: Icons.check_circle_outline,
                onPressed: () async {
                  final ok = await _confirmDone(
                      context, pet?.name ?? 'the pet', a.type);
                  if (!ok || !context.mounted) return;
                  s.setAppointmentStatus(a, Appointment.completed);
                  showAppSnack(context, 'Appointment marked as done');
                },
              ),
              const SizedBox(height: 12),
              if (status == ApptStatus.overdue) ...[
                SecondaryButton(
                  label: 'Reschedule',
                  icon: Icons.calendar_month_outlined,
                  onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => AppointmentFormScreen(
                              appointment: a, reschedule: true))),
                ),
                const SizedBox(height: 12),
              ],
            ],
            DangerButton(
              label: done ? 'Delete Appointment' : 'Cancel Appointment',
              onPressed: () async {
                final nav = Navigator.of(context);
                final ok = await confirmDialog(
                  context,
                  title: done ? 'Delete appointment?' : 'Cancel appointment?',
                  message:
                      'This will remove ${pet?.name ?? 'the pet'}\'s ${a.type.toLowerCase()} on ${fmtDate(a.date)}.',
                  confirmLabel:
                      done ? 'Delete Appointment' : 'Cancel Appointment',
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
