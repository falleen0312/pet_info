import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'medical_records_screen.dart';
import 'pet_form_screen.dart';

/// 4. Pet details page
class PetDetailsScreen extends StatelessWidget {
  const PetDetailsScreen({super.key, required this.petId});
  final String petId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final pet = AppState.instance.petById(petId);
        if (pet == null) return const AppScaffold(showBack: true, children: []);
        return AppScaffold(
          showBack: true,
          breadcrumb: 'Pets › ${pet.name}',
          actionLabel: 'Edit',
          onAction: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => PetFormScreen(pet: pet))),
          children: [
            const PageTitle('Pet Details'),
            Center(child: PetAvatar(radius: 56, photo: pet.photoBytes)),
            const SizedBox(height: 12),
            Text(pet.name,
                textAlign: TextAlign.center, style: AppText.section),
            Text('${pet.species} · ${ageText(pet.dob)}',
                textAlign: TextAlign.center, style: AppText.label),
            const SectionTitle('Pet Information'),
            InfoCard(rows: [
              ('Pet Name', pet.name),
              ('Species', pet.species),
              ('Breed', pet.breed),
              ('Gender', pet.gender),
              ('Date of Birth', pet.dobEstimated ? 'Not known (about ${ageText(pet.dob)})' : fmtDate(pet.dob)),
              ('Weight', '${pet.weightKg} kg'),
            ]),
            const SizedBox(height: 4),
            PrimaryButton(
              label: 'View Medical Records',
              icon: Icons.folder_outlined,
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => MedicalRecordsScreen(petId: pet.id))),
            ),
            const SizedBox(height: 12),
            DangerButton(
              label: 'Delete Pet',
              icon: Icons.delete_outline,
              onPressed: () async {
                final nav = Navigator.of(context);
                final ok = await confirmDialog(
                  context,
                  title: 'Delete ${pet.name}?',
                  message:
                      'This also removes ${pet.name}\'s medical records and appointments.',
                  confirmLabel: 'Delete',
                  destructive: true,
                );
                if (!ok) return;
                nav.pop();
                AppState.instance.removePet(pet.id);
              },
            ),
          ],
        );
      },
    );
  }
}
