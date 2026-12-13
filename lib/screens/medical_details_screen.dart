import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'medical_record_form_screen.dart';

/// 7. Medical details page
class MedicalDetailsScreen extends StatelessWidget {
  const MedicalDetailsScreen({super.key, required this.recordId});
  final String recordId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final s = AppState.instance;
        final r = s.recordById(recordId);
        if (r == null) return const AppScaffold(showBack: true, children: []);
        final pet = s.petById(r.petId);
        return AppScaffold(
          showBack: true,
          breadcrumb: 'Pets › ${pet?.name ?? 'Pet'} › Medical Records',
          children: [
            PageTitle(r.type),
            const Align(
                alignment: Alignment.centerLeft,
                child: StatusChip('Completed', ChipKind.completed)),
            const SectionTitle('Medical Information'),
            InfoCard(rows: [
              ('Pet', pet?.name ?? '-'),
              ('Veterinary Clinic', r.clinic),
              ('Diagnosis / Description', r.diagnosis),
              ('Medication / Treatment', r.medication),
              ('Visit Date', fmtDate(r.date)),
            ]),
            const SizedBox(height: 8),
            PrimaryButton(
              label: 'Edit Medical Information',
              icon: Icons.edit_outlined,
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => MedicalRecordFormScreen(record: r))),
            ),
            const SizedBox(height: 12),
            DangerButton(
              label: 'Delete Record',
              icon: Icons.delete_outline,
              onPressed: () async {
                final nav = Navigator.of(context);
                final ok = await confirmDialog(
                  context,
                  title: 'Delete this record?',
                  message: 'This medical record will be removed.',
                  confirmLabel: 'Delete',
                  destructive: true,
                );
                if (!ok) return;
                nav.pop();
                s.removeRecord(r.id);
              },
            ),
          ],
        );
      },
    );
  }
}
