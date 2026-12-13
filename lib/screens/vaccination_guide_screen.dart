import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/notification_bell.dart';
import 'vaccination_details_screen.dart';

/// 11. Vaccination information page (Vaccines tab)
class VaccinationGuideScreen extends StatelessWidget {
  const VaccinationGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      actions: const [NotificationBell()],
      children: [
        const SizedBox(height: 8),
        Text('Pet Vaccinations', style: AppText.title),
        const SizedBox(height: 2),
        Text('Find out which vaccines your pet needs and when to get them.',
            style: AppText.label),
        const SizedBox(height: 16),
        for (final v in AppState.vaccines)
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Icon(Icons.vaccines_outlined,
                      color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(child: Text(v.name, style: AppText.section)),
                ]),
                const SizedBox(height: 6),
                Text(v.summary, style: AppText.label),
                const SizedBox(height: 12),
                SecondaryButton(
                  label: 'View Details',
                  onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => VaccinationDetailsScreen(vaccine: v))),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
