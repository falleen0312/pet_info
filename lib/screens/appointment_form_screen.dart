import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

/// 9. Adding appointment page  /  14. Edit appointment page
/// Also used to RESCHEDULE an overdue appointment (reschedule: true).
class AppointmentFormScreen extends StatefulWidget {
  const AppointmentFormScreen(
      {super.key, this.appointment, this.reschedule = false});
  final Appointment? appointment; // non-null = edit

  /// true = opened from an overdue appointment. The date and time start empty,
  /// so a new (future) one has to be picked.
  final bool reschedule;

  @override
  State<AppointmentFormScreen> createState() => _AppointmentFormScreenState();
}

class _AppointmentFormScreenState extends State<AppointmentFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _clinic = TextEditingController(text: widget.appointment?.clinic);
  late final _notes = TextEditingController(text: widget.appointment?.notes);
  late String? _petId = widget.appointment?.petId;
  late String? _type = widget.appointment?.type;
  late DateTime? _date =
      widget.reschedule ? null : widget.appointment?.date;
  late TimeOfDay? _time =
      widget.reschedule ? null : widget.appointment?.time;

  bool get _editing => widget.appointment != null;

  @override
  void dispose() {
    _clinic.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    if (widget.reschedule) {
      final when = DateTime(
          _date!.year, _date!.month, _date!.day, _time!.hour, _time!.minute);
      if (!when.isAfter(DateTime.now())) {
        showAppSnack(context, 'Please pick a date and time in the future');
        return;
      }
    }
    final s = AppState.instance;
    if (_editing) {
      widget.appointment!
        ..petId = _petId!
        ..type = _type!
        ..clinic = _clinic.text.trim()
        ..date = _date!
        ..time = _time!
        ..notes = _notes.text.trim();
      if (widget.reschedule) {
        widget.appointment!.status = Appointment.scheduled;
      }
      s.updateAppointment(widget.appointment!);
    } else {
      s.addAppointment(Appointment(
        id: newId(),
        petId: _petId!,
        type: _type!,
        clinic: _clinic.text.trim(),
        date: _date!,
        time: _time!,
        notes: _notes.text.trim(),
      ));
    }
    Navigator.of(context).pop();
    showAppSnack(context,
        widget.reschedule ? 'Appointment rescheduled' : 'Appointment saved');
  }

  @override
  Widget build(BuildContext context) {
    final pets = AppState.instance.pets;
    return AppScaffold(
      showBack: true,
      breadcrumb: widget.reschedule
          ? 'Reminders › Appointment › Reschedule'
          : _editing
              ? 'Reminders › Appointment › Edit'
              : 'Reminders › Add Appointment',
      children: [
        PageTitle(widget.reschedule
            ? 'Reschedule Appointment'
            : _editing
                ? 'Edit Appointment'
                : 'Add Appointment'),
        const SectionTitle('Appointment Information'),
        Form(
          key: _form,
          child: Column(
            children: [
              AppDropdown<String>(
                label: 'Select Pet',
                hint: 'Choose pet',
                value: _petId,
                items: [
                  for (final p in pets)
                    DropdownMenuItem(value: p.id, child: Text(p.name))
                ],
                onChanged: (v) => _petId = v,
              ),
              AppDropdown<String>(
                label: 'Appointment Type',
                hint: 'Select appointment type',
                value: _type,
                items: const [
                  'Veterinary Check-up',
                  'Vaccination',
                  'Dental Check-up',
                  'Grooming',
                  'Surgery',
                  'Other'
                ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => _type = v,
              ),
              AppTextField(
                  label: 'Veterinary Clinic',
                  hint: 'Enter clinic name',
                  controller: _clinic),
              PickerField<DateTime>(
                label: widget.reschedule ? 'New Appointment Date' : 'Appointment Date',
                hint: 'DD/MM/YYYY',
                value: _date,
                display: fmtDate,
                onChanged: (d) => _date = d,
                onPick: (ctx) => showDatePicker(
                  context: ctx,
                  initialDate: _date ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                ),
              ),
              PickerField<TimeOfDay>(
                label: widget.reschedule ? 'New Appointment Time' : 'Appointment Time',
                hint: 'Select time',
                icon: Icons.access_time,
                value: _time,
                display: fmtTime,
                onChanged: (t) => _time = t,
                onPick: (ctx) => showTimePicker(
                    context: ctx,
                    initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0)),
              ),
              AppTextField(
                  label: 'Notes',
                  hint: 'Enter additional details',
                  controller: _notes,
                  isRequired: false,
                  maxLines: 3,
                  helper: 'Optional'),
            ],
          ),
        ),
        PrimaryButton(
            label: widget.reschedule ? 'Save New Time' : 'Save Appointment',
            onPressed: _save),
      ],
    );
  }
}
