import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// Where an appointment stands: Upcoming, Ongoing, Overdue or Completed.
/// Always icon + text, never colour alone.
class AppointmentStatusChip extends StatelessWidget {
  const AppointmentStatusChip(this.status, {super.key});
  final ApptStatus status;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case ApptStatus.upcoming:
        return const StatusChip('Upcoming', ChipKind.upcoming);
      case ApptStatus.overdue:
        return const StatusChip('Overdue', ChipKind.important);
      case ApptStatus.completed:
        return const StatusChip('Completed', ChipKind.completed);
      case ApptStatus.inProgress:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.play_circle_outline,
                size: 14, color: Colors.white),
            const SizedBox(width: 4),
            Text('Ongoing',
                style: AppText.caption
                    .copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
          ]),
        );
    }
  }
}
