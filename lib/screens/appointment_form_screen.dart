import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

/// 9. Adding appointment page  /  14. Edit appointment page
class AppointmentFormScreen extends StatefulWidget {
  const AppointmentFormScreen({super.key, this.appointment});
  final Appointment? appointment; // non-null = edit

  @override
  State<AppointmentFormScreen> createState() => _AppointmentFormScreenState();
}

class _AppointmentFormScreenState extends State<AppointmentFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _clinic = TextEditingController(text: widget.appointment?.clinic);
  late final _notes = TextEditingController(text: widget.appointment?.notes);
  late String? _petId = widget.appointment?.petId;
  late String? _type = widget.appointment?.type;
  late DateTime? _date = widget.appointment?.date;
  late TimeOfDay? _time = widget.appointment?.time;

  bool get _editing => widget.appointment != null;

  @override
  void dispose() {
    _clinic.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final s = AppState.instance;
    if (_editing) {
      widget.appointment!
        ..petId = _petId!
        ..type = _type!
        ..clinic = _clinic.text.trim()
        ..date = _date!
        ..time = _time!
        ..notes = _notes.text.trim();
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
    showAppSnack(context, 'Appointment saved');
  }

  @override
  Widget build(BuildContext context) {
    final pets = AppState.instance.pets;
    return AppScaffold(
      showBack: true,
      breadcrumb: _editing
          ? 'Reminders › Appointment › Edit'
          : 'Reminders › Add Appointment',
      children: [
        PageTitle(_editing ? 'Edit Appointment' : 'Add Appointment'),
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
                label: 'Appointment Date',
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
                label: 'Appointment Time',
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
        PrimaryButton(label: 'Save Appointment', onPressed: _save),
      ],
    );
  }
}
