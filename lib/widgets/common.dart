import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

// ───────────────────────── Page scaffold ─────────────────────────

/// Standard page: app bar (PetInfo title OR Back button) + scrolling body.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.appBarTitle = 'PetInfo',
    this.showBack = false,
    this.actionLabel,
    this.onAction,
    this.actions = const [],
    this.breadcrumb,
    required this.children,
  });

  final List<Widget> actions;
  final String? breadcrumb; // e.g. "Pets › Milo › Medical Records"
  final String appBarTitle;
  final bool showBack;
  final String? actionLabel;
  final VoidCallback? onAction;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leadingWidth: showBack ? 112 : null,
        leading: showBack
            ? Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: TextButton.icon(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back, size: 20),
                    label: const Text('Back'),
                    style: TextButton.styleFrom(
                        foregroundColor: AppColors.text,
                        textStyle: AppText.cardTitle),
                  ),
                ),
              )
            : null,
        title: showBack ? null : Text(appBarTitle),
        actions: [
          ...actions,
          if (actionLabel == null) const SizedBox(width: 8),
          if (actionLabel != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.tonal(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFE3E8EE),
                  foregroundColor: AppColors.text,
                ),
                child: Text(actionLabel!),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          if (breadcrumb != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(breadcrumb!, style: AppText.caption),
            ),
          ...children,
        ],
      ),
    );
  }
}

class PageTitle extends StatelessWidget {
  const PageTitle(this.text, {super.key, this.center = false});
  final String text;
  final bool center;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(text,
            textAlign: center ? TextAlign.center : TextAlign.start,
            style: AppText.title),
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 10),
        child: Text(text, style: AppText.section),
      );
}

// ───────────────────────── Cards ─────────────────────────

class SurfaceCard extends StatelessWidget {
  const SurfaceCard(
      {super.key, required this.child, this.onTap, this.margin});
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets? margin;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return Container(
      width: double.infinity,
      margin: margin ?? const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: radius,
        border: Border.all(color: AppColors.divider),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    );
  }
}

/// Label / value rows inside a white card (Pet Information, Medical Information…).
class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.rows});
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 120,
                    child: Text(rows[i].$1,
                        style: AppText.label
                            .copyWith(fontWeight: FontWeight.w600)),
                  ),
                  Expanded(child: Text(rows[i].$2, style: AppText.label)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class PetAvatar extends StatelessWidget {
  const PetAvatar({super.key, this.radius = 32, this.photo});
  final double radius;
  final Uint8List? photo; // pet photo; paw icon when null
  @override
  Widget build(BuildContext context) => Container(
        width: radius * 2,
        height: radius * 2,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.primaryTint,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.primary, width: 1.5),
        ),
        child: photo != null
            ? Image.memory(photo!,
                fit: BoxFit.cover,
                width: radius * 2,
                height: radius * 2,
                gaplessPlayback: true)
            : Icon(Icons.pets, size: radius, color: AppColors.primary),
      );
}

enum ChipKind { upcoming, completed, important, recommended }

/// Status badge. Never relies on colour alone: always icon + text.
class StatusChip extends StatelessWidget {
  const StatusChip(this.label, this.kind, {super.key});
  final String label;
  final ChipKind kind;

  @override
  Widget build(BuildContext context) {
    late Color bg, fg;
    late IconData icon;
    switch (kind) {
      case ChipKind.upcoming:
        bg = AppColors.secondary; // Dark Slate text on amber = AA
        fg = AppColors.text;
        icon = Icons.schedule;
      case ChipKind.completed:
        bg = AppColors.primaryTint;
        fg = AppColors.primary;
        icon = Icons.check_circle_outline;
      case ChipKind.important:
        bg = Colors.white;
        fg = AppColors.error;
        icon = Icons.error_outline;
      case ChipKind.recommended:
        bg = AppColors.secondary;
        fg = AppColors.text;
        icon = Icons.thumb_up_alt_outlined;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: kind == ChipKind.important
            ? Border.all(color: AppColors.error)
            : null,
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: fg),
        const SizedBox(width: 4),
        Text(label,
            style: AppText.caption
                .copyWith(color: fg, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

// ───────────────────────── Buttons (min 48dp) ─────────────────────────

class PrimaryButton extends StatelessWidget {
  const PrimaryButton(
      {super.key, required this.label, required this.onPressed, this.icon});
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 48,
        child: icon == null
            ? ElevatedButton(onPressed: onPressed, child: Text(label))
            : ElevatedButton.icon(
                onPressed: onPressed,
                icon: Icon(icon, size: 20),
                label: Text(label)),
      );
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton(
      {super.key, required this.label, required this.onPressed, this.icon});
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 48,
        child: icon == null
            ? OutlinedButton(onPressed: onPressed, child: Text(label))
            : OutlinedButton.icon(
                onPressed: onPressed,
                icon: Icon(icon, size: 20),
                label: Text(label)),
      );
}

/// Destructive action: coral + icon + text label (never colour alone).
class DangerButton extends StatelessWidget {
  const DangerButton(
      {super.key,
      required this.label,
      required this.onPressed,
      this.icon = Icons.cancel_outlined});
  final String label;
  final VoidCallback onPressed;
  final IconData icon;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 48,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 20),
          label: Text(label),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.error,
            side: const BorderSide(color: AppColors.error, width: 1.5),
          ),
        ),
      );
}

// ───────────────────────── Form fields ─────────────────────────
// Label sits ABOVE the field, helper text below, errors = icon + text.

class FieldShell extends StatelessWidget {
  const FieldShell(
      {super.key,
      required this.label,
      required this.child,
      this.helper,
      this.errorText});
  final String label;
  final Widget child;
  final String? helper;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.label),
          const SizedBox(height: 6),
          child,
          if (errorText != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.error_outline,
                      size: 16, color: AppColors.error),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(errorText!,
                        style: AppText.caption.copyWith(
                            color: AppColors.error,
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            )
          else if (helper != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(helper!, style: AppText.caption),
            ),
        ],
      ),
    );
  }
}

final _errBorder = OutlineInputBorder(
  borderRadius: BorderRadius.circular(AppTheme.radius),
  borderSide: const BorderSide(color: AppColors.error, width: 2),
);

class AppTextField extends FormField<String> {
  AppTextField({
    super.key,
    required String label,
    required String hint,
    required TextEditingController controller,
    String? helper,
    TextInputType? keyboardType,
    int maxLines = 1,
    bool isRequired = true,
    String? suffixText,
    String? Function(String?)? validator,
  }) : super(
          initialValue: controller.text,
          validator: validator ??
              (v) => isRequired && (v == null || v.trim().isEmpty)
                  ? 'Please fill in this field'
                  : null,
          builder: (state) => FieldShell(
            label: label,
            helper: helper,
            errorText: state.errorText,
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              maxLines: maxLines,
              minLines: maxLines,
              onChanged: state.didChange,
              style: AppText.body,
              decoration: InputDecoration(
                hintText: hint,
                suffixText: suffixText,
                enabledBorder: state.hasError ? _errBorder : null,
              ),
            ),
          ),
        );
}

class AppDropdown<T> extends FormField<T> {
  AppDropdown({
    super.key,
    required String label,
    required String hint,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
    T? value,
    String? helper,
  }) : super(
          initialValue: value,
          validator: (v) => v == null ? 'Please choose an option' : null,
          builder: (state) => FieldShell(
            label: label,
            helper: helper,
            errorText: state.errorText,
            child: InputDecorator(
              isEmpty: state.value == null,
              decoration: InputDecoration(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                enabledBorder: state.hasError ? _errBorder : null,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<T>(
                  value: state.value,
                  isExpanded: true,
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                  icon: const Icon(Icons.keyboard_arrow_down,
                      color: AppColors.text),
                  hint: Text(hint,
                      style: AppText.body.copyWith(color: AppColors.textMuted)),
                  style: AppText.body,
                  items: items,
                  onChanged: (v) {
                    state.didChange(v);
                    onChanged(v);
                  },
                ),
              ),
            ),
          ),
        );
}

/// Tap-to-pick field (date / time).
class PickerField<T> extends FormField<T> {
  PickerField({
    super.key,
    required String label,
    required String hint,
    required String Function(T) display,
    required Future<T?> Function(BuildContext) onPick,
    required ValueChanged<T> onChanged,
    T? value,
    IconData icon = Icons.calendar_today_outlined,
    String? helper,
  }) : super(
          initialValue: value,
          validator: (v) => v == null ? 'Please select a value' : null,
          builder: (state) => FieldShell(
            label: label,
            helper: helper,
            errorText: state.errorText,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppTheme.radius),
              onTap: () async {
                final picked = await onPick(state.context);
                if (picked != null) {
                  state.didChange(picked);
                  onChanged(picked);
                }
              },
              child: InputDecorator(
                isEmpty: state.value == null,
                decoration: InputDecoration(
                  hintText: hint,
                  suffixIcon: Icon(icon, color: AppColors.text),
                  enabledBorder: state.hasError ? _errBorder : null,
                ),
                child: Text(
                  state.value == null ? '' : display(state.value as T),
                  style: AppText.body,
                ),
              ),
            ),
          ),
        );
}

// ───────────────────────── Dialog / snackbar ─────────────────────────

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title, style: AppText.section),
      content: Text(message, style: AppText.body),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep')),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(
              foregroundColor:
                  destructive ? AppColors.error : AppColors.primary),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

void showAppSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Password input with show/hide toggle (label above, icon + text errors).
class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    required this.controller,
    this.label = 'Password',
    this.hint = 'Enter your password',
    this.helper,
    this.validator,
  });
  final TextEditingController controller;
  final String label, hint;
  final String? helper;
  final String? Function(String?)? validator;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      initialValue: widget.controller.text,
      validator: widget.validator ??
          (v) => (v == null || v.isEmpty) ? 'Please enter your password' : null,
      builder: (state) => FieldShell(
        label: widget.label,
        helper: widget.helper,
        errorText: state.errorText,
        child: TextField(
          controller: widget.controller,
          obscureText: _hidden,
          onChanged: state.didChange,
          style: AppText.body,
          decoration: InputDecoration(
            hintText: widget.hint,
            enabledBorder: state.hasError ? _errBorder : null,
            suffixIcon: IconButton(
              tooltip: _hidden ? 'Show password' : 'Hide password',
              icon: Icon(
                  _hidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: AppColors.text),
              onPressed: () => setState(() => _hidden = !_hidden),
            ),
          ),
        ),
      ),
    );
  }
}

/// Form-level error (icon + text, never colour alone).
class ErrorBanner extends StatelessWidget {
  const ErrorBanner(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.error, width: 1.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error),
            const SizedBox(width: 8),
            Expanded(
              child: Text(message,
                  style: AppText.label.copyWith(
                      color: AppColors.error, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );
}
