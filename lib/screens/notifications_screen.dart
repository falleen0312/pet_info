import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'appointment_details_screen.dart';

/// Notifications hub (opened from the bell icon).
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final s = AppState.instance;
        return AppScaffold(
          showBack: true,
          actionLabel: s.unreadCount > 0 ? 'Mark all read' : null,
          onAction: s.markAllRead,
          children: [
            const PageTitle('Notifications'),
            Text('Alerts the app sends you.', style: AppText.label),
            const SizedBox(height: 16),
            const SectionTitle('Recent'),
            if (s.notifications.isEmpty)
              SurfaceCard(
                  child: Text('You have no notifications.',
                      style: AppText.body)),
            for (final n in s.notifications) _NotificationTile(n: n),
          ],
        );
      },
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.n});
  final AppNotification n;

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    return SurfaceCard(
      onTap: () {
        s.markRead(n.id);
        final id = n.appointmentId;
        if (id == null) return;
        if (s.appointmentById(id) != null) {
          Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => AppointmentDetailsScreen(appointmentId: id)));
        } else {
          showAppSnack(context, 'That appointment is no longer scheduled');
        }
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
                color: AppColors.primaryTint, shape: BoxShape.circle),
            child: Icon(n.icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(child: Text(n.title, style: AppText.cardTitle)),
                  if (!n.read)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                          color: AppColors.secondary,
                          borderRadius: BorderRadius.circular(12)),
                      child: Text('New',
                          style: AppText.caption.copyWith(
                              color: AppColors.text,
                              fontWeight: FontWeight.w600)),
                    ),
                ]),
                const SizedBox(height: 4),
                Text(n.message, style: AppText.label),
                const SizedBox(height: 6),
                Text('${n.trigger} · ${n.timeLabel}', style: AppText.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
