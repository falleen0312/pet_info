import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// A calm "this needs your attention" box: soft amber with dark text.
/// Use ErrorBanner for real errors and this one for friendly nudges.
class NoticeBanner extends StatelessWidget {
  const NoticeBanner(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.secondary.withAlpha(40),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.secondary, width: 1.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.help_outline, color: AppColors.text),
            const SizedBox(width: 8),
            Expanded(
              child: Text(message,
                  style: AppText.label.copyWith(
                      color: AppColors.text, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );
}
