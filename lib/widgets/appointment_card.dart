import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'appointment_status_chip.dart';
import 'common.dart';

/// Used on Home (1) and Appointments (8).
class AppointmentCard extends StatelessWidget {
  const AppointmentCard(
      {super.key, required this.appointment, required this.onView, this.buttonLabel = 'View Details', this.showButton = true});
  final Appointment appointment;
  final VoidCallback onView;
  final String buttonLabel;
  final bool showButton;

  @override
  Widget build(BuildContext context) {
    final pet = AppState.instance.petById(appointment.petId);
    final status = appointment.statusAt(DateTime.now());
    return SurfaceCard(
      onTap: showButton ? null : onView,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${pet?.name ?? 'Pet'} - ${appointment.type}',
              style: AppText.cardTitle.copyWith(fontSize: 18)),
          const SizedBox(height: 8),
          Row(children: [
            const Icon(Icons.calendar_today_outlined,
                size: 16, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(
                '${fmtDate(appointment.date)} · ${fmtTime(appointment.time)}',
                style: AppText.label),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            const Icon(Icons.location_on_outlined,
                size: 16, color: AppColors.primary),
            const SizedBox(width: 6),
            Expanded(child: Text(appointment.clinic, style: AppText.label)),
          ]),
          const SizedBox(height: 10),
          AppointmentStatusChip(status),
          if (status == ApptStatus.overdue) ...[
            const SizedBox(height: 8),
            Text('Needs your update',
                style: AppText.caption.copyWith(
                    color: AppColors.error, fontWeight: FontWeight.w600)),
          ],
          if (showButton) ...[
            const SizedBox(height: 12),
            SecondaryButton(label: buttonLabel, onPressed: onView),
          ],
        ],
      ),
    );
  }
}
