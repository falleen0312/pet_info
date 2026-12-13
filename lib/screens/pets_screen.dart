import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/notification_bell.dart';
import 'pet_details_screen.dart';
import 'pet_form_screen.dart';

/// 2. Multiple pet profile page
class PetsScreen extends StatelessWidget {
  const PetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final pets = AppState.instance.pets;
        return AppScaffold(
          actions: const [NotificationBell()],
          children: [
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('My Pets', style: AppText.title),
                      const SizedBox(height: 2),
                      Text('Manage your registered pets', style: AppText.label),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const PetFormScreen())),
                  icon: const Icon(Icons.add, size: 20),
                  label: const Text('Add New Pet'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (pets.isEmpty)
              SurfaceCard(
                  child: Text('No pets yet. Tap "Add New Pet" to start.',
                      style: AppText.body)),
            for (final p in pets) _PetCard(pet: p),
          ],
        );
      },
    );
  }
}

class _PetCard extends StatelessWidget {
  const _PetCard({required this.pet});
  final Pet pet;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        children: [
          Row(children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(pet.name, style: AppText.section),
                  const SizedBox(height: 2),
                  Text(pet.species, style: AppText.label),
                  Text(ageText(pet.dob), style: AppText.label),
                ],
              ),
            ),
            PetAvatar(radius: 34, photo: pet.photoBytes),
          ]),
          const SizedBox(height: 12),
          SecondaryButton(
            label: 'View Details',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => PetDetailsScreen(petId: pet.id))),
          ),
        ],
      ),
    );
  }
}
