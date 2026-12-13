import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// 12. Vaccination details page
class VaccinationDetailsScreen extends StatelessWidget {
  const VaccinationDetailsScreen({super.key, required this.vaccine});
  final Vaccine vaccine;

  @override
  Widget build(BuildContext context) {
    final v = vaccine;
    return AppScaffold(
      showBack: true,
      breadcrumb: 'Vaccines › ${v.name}',
      children: [
        Text(v.name, style: AppText.title),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: StatusChip(
              v.badge, v.badgeImportant ? ChipKind.important : ChipKind.recommended),
        ),
        const SizedBox(height: 8),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('What is ${v.disease}?', style: AppText.section),
              const SizedBox(height: 6),
              Text(v.summary, style: AppText.body),
              const SizedBox(height: 20),
              Text('Why is it Important?', style: AppText.section),
              const SizedBox(height: 6),
              Text(v.why, style: AppText.body),
              const SizedBox(height: 20),
              Text('At What Age Can Pets Receive the Vaccine?',
                  style: AppText.section),
              const SizedBox(height: 10),
              _AgeRow('Dogs', v.dogsAge),
              const SizedBox(height: 6),
              _AgeRow('Cats', v.catsAge),
            ],
          ),
        ),
      ],
    );
  }
}

class _AgeRow extends StatelessWidget {
  const _AgeRow(this.species, this.age);
  final String species, age;
  @override
  Widget build(BuildContext context) => Row(children: [
        SizedBox(
            width: 120,
            child: Text(species,
                style: AppText.body.copyWith(fontWeight: FontWeight.w600))),
        Text(age, style: AppText.body),
      ]);
}
