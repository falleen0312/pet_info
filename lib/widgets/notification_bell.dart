import 'package:material_ui/material_ui.dart';

import '../screens/notifications_screen.dart';
import '../state/app_state.dart';

/// Bell icon with unread count – one general hub for app notifications.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final n = AppState.instance.unreadCount;
        return IconButton(
          tooltip: n == 0 ? 'Notifications' : 'Notifications, $n unread',
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => const NotificationsScreen())),
          icon: Badge(
            isLabelVisible: n > 0,
            label: Text('$n'),
            child: const Icon(Icons.notifications_outlined, size: 26),
          ),
        );
      },
    );
  }
}
