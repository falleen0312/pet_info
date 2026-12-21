import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

/// 6. Adding medical record page (also used by "Edit Medical Information" on 7)
class MedicalRecordFormScreen extends StatefulWidget {
  const MedicalRecordFormScreen({super.key, this.petId, this.record});
  final String? petId; // preselected pet when adding
  final MedicalRecord? record; // non-null = edit

  @override
  State<MedicalRecordFormScreen> createState() =>
      _MedicalRecordFormScreenState();
}

class _MedicalRecordFormScreenState extends State<MedicalRecordFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _clinic = TextEditingController(text: widget.record?.clinic);
  late final _diagnosis = TextEditingController(text: widget.record?.diagnosis);
  late final _medication =
      TextEditingController(text: widget.record?.medication);
  late String? _petId = widget.record?.petId ?? widget.petId;
  late String? _type = widget.record?.type;
  late DateTime? _date = widget.record?.date;

  bool get _editing => widget.record != null;

  @override
  void dispose() {
    _clinic.dispose();
    _diagnosis.dispose();
    _medication.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final s = AppState.instance;
    if (_editing) {
      widget.record!
        ..petId = _petId!
        ..type = _type!
        ..date = _date!
        ..clinic = _clinic.text.trim()
        ..diagnosis = _diagnosis.text.trim()
        ..medication = _medication.text.trim();
            s.updateRecord(widget.record!);  
    } else {
      s.addRecord(MedicalRecord(
        id: newId(),
        petId: _petId!,
        type: _type!,
        date: _date!,
        clinic: _clinic.text.trim(),
        diagnosis: _diagnosis.text.trim(),
        medication: _medication.text.trim(),
      ));
    }
    Navigator.of(context).pop();
    showAppSnack(context, 'Record saved');
  }

  @override
  Widget build(BuildContext context) {
    final pets = AppState.instance.pets;
    return AppScaffold(
      showBack: true,
      breadcrumb: _editing
          ? 'Pets › Medical Records › Edit'
          : 'Pets › Medical Records › Add',
      children: [
        PageTitle(_editing ? 'Edit Medical Record' : 'Add Medical Record'),
        const SectionTitle('Record Information'),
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
                label: 'Record Type',
                hint: 'Select record type',
                value: _type,
                items: const [
                  'General Check-up',
                  'Vaccination',
                  'Treatment',
                  'Surgery',
                  'Lab Test',
                  'Other'
                ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => _type = v,
              ),
              PickerField<DateTime>(
                label: 'Visit Date',
                hint: 'DD/MM/YYYY',
                value: _date,
                display: fmtDate,
                onChanged: (d) => _date = d,
                onPick: (ctx) => showDatePicker(
                  context: ctx,
                  initialDate: _date ?? DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                ),
              ),
              AppTextField(
                  label: 'Veterinarian / Clinic',
                  hint: 'Enter clinic name',
                  controller: _clinic),
              AppTextField(
                  label: 'Diagnosis / Description',
                  hint: 'Enter medical details',
                  controller: _diagnosis,
                  maxLines: 3),
              AppTextField(
                  label: 'Medication / Treatment',
                  hint: 'Enter treatment details',
                  controller: _medication,
                  maxLines: 2,
                  helper: 'Write "None" if no medication was given'),
            ],
          ),
        ),
        PrimaryButton(label: 'Save Records', onPressed: _save),
      ],
    );
  }
}
