import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'medical_details_screen.dart';
import 'medical_record_form_screen.dart';

/// 5. Medical records page
class MedicalRecordsScreen extends StatelessWidget {
  const MedicalRecordsScreen({super.key, required this.petId});
  final String petId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final s = AppState.instance;
        final pet = s.petById(petId);
        if (pet == null) return const AppScaffold(showBack: true, children: []);
        final records = s.recordsFor(petId);
        return AppScaffold(
          showBack: true,
          breadcrumb: 'Pets › ${pet.name} › Medical Records',
          children: [
            const PageTitle('Medical Records'),
            Text("${pet.name}'s Medical History", style: AppText.title.copyWith(fontSize: 22)),
            const SizedBox(height: 2),
            Text('View and manage ${pet.name}\'s health records.',
                style: AppText.label),
            const SizedBox(height: 16),
            SurfaceCard(
              child: Row(children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(pet.name, style: AppText.section),
                      Text('${pet.species} · ${ageText(pet.dob)}',
                          style: AppText.label),
                    ],
                  ),
                ),
                PetAvatar(radius: 28, photo: pet.photoBytes),
              ]),
            ),
            const SizedBox(height: 4),
            Row(children: [
              Expanded(child: Text('Medical History', style: AppText.section)),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => MedicalRecordFormScreen(petId: petId))),
                icon: const Icon(Icons.add, size: 20),
                label: const Text('Add Record'),
              ),
            ]),
            const SizedBox(height: 12),
            if (records.isEmpty)
              SurfaceCard(
                  child: Text('No medical records yet.', style: AppText.body)),
            for (final r in records)
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(fmtDate(r.date), style: AppText.caption),
                    const SizedBox(height: 4),
                    Text(r.type, style: AppText.section),
                    const SizedBox(height: 2),
                    Text(r.diagnosis,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.label),
                    const SizedBox(height: 12),
                    SecondaryButton(
                      label: 'View Details',
                      onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) =>
                                  MedicalDetailsScreen(recordId: r.id))),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
