import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

enum _PhotoAction { camera, gallery, remove }

/// 3. Adding pet profile page  /  13. Edit pet profile page
class PetFormScreen extends StatefulWidget {
  const PetFormScreen({super.key, this.pet});
  final Pet? pet; // null = add, non-null = edit

  @override
  State<PetFormScreen> createState() => _PetFormScreenState();
}

class _PetFormScreenState extends State<PetFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.pet?.name);
  late final _breed = TextEditingController(text: widget.pet?.breed);
  late final _weight = TextEditingController(
      text: widget.pet == null ? '' : widget.pet!.weightKg.toString());
  late String? _species = widget.pet?.species;
  late String? _gender = widget.pet?.gender;
  late DateTime? _dob = widget.pet?.dob;
  late Uint8List? _photo = widget.pet?.photoBytes;

  // "I don't know the exact date of birth" -> the owner gives an approximate age.
  bool get _wasEstimated => widget.pet?.dobEstimated ?? false;
  late bool _unknownDob = _wasEstimated;
  late final _ageYears = TextEditingController(
      text: _wasEstimated ? _ageParts(widget.pet!.dob).$1.toString() : '');
  late final _ageMonths = TextEditingController(
      text: _wasEstimated ? _ageParts(widget.pet!.dob).$2.toString() : '');

  bool get _editing => widget.pet != null;

  /// Splits an age into (whole years, extra months).
  static (int, int) _ageParts(DateTime dob) {
    final now = DateTime.now();
    var months = (now.year - dob.year) * 12 + now.month - dob.month;
    if (now.day < dob.day) months--;
    if (months < 0) months = 0;
    return (months ~/ 12, months % 12);
  }

  String? _validateYears(String? v) {
    final y = int.tryParse((v ?? '').trim());
    if (y == null || y < 0 || y > 40) return 'Enter years (0 if none)';
    final m = int.tryParse(_ageMonths.text.trim()) ?? 0;
    if (y == 0 && m == 0) return 'Enter an approximate age';
    return null;
  }

  String? _validateMonths(String? v) {
    final m = int.tryParse((v ?? '').trim());
    return (m == null || m < 0 || m > 11) ? 'Enter 0 to 11' : null;
  }

  @override
  void dispose() {
    _name.dispose();
    _breed.dispose();
    _weight.dispose();
    _ageYears.dispose();
    _ageMonths.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final action = await showModalBottomSheet<_PhotoAction>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pet photo', style: AppText.section),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.photo_camera_outlined,
                    color: AppColors.primary),
                title: Text('Take a photo', style: AppText.body),
                onTap: () => Navigator.pop(ctx, _PhotoAction.camera),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.photo_library_outlined,
                    color: AppColors.primary),
                title: Text('Choose from gallery', style: AppText.body),
                onTap: () => Navigator.pop(ctx, _PhotoAction.gallery),
              ),
              if (_photo != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.delete_outline,
                      color: AppColors.error),
                  title: Text('Remove photo',
                      style: AppText.body.copyWith(color: AppColors.error)),
                  onTap: () => Navigator.pop(ctx, _PhotoAction.remove),
                ),
            ],
          ),
        ),
      ),
    );
    if (action == null) return;
    if (action == _PhotoAction.remove) {
      setState(() => _photo = null);
      return;
    }
    try {
      final file = await ImagePicker().pickImage(
        source: action == _PhotoAction.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _photo = bytes);
    } catch (_) {
      if (mounted) {
        showAppSnack(
            context, 'Could not open the camera or gallery on this device');
      }
    }
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final s = AppState.instance;
    final w = double.parse(_weight.text.trim());

    // Exact date, or an estimate worked out from the approximate age
    // (the 1st of the month, so the age shown matches what was entered).
    final DateTime dob;
    if (_unknownDob) {
      final total = int.parse(_ageYears.text.trim()) * 12 +
          int.parse(_ageMonths.text.trim());
      final now = DateTime.now();
      dob = DateTime(now.year, now.month - total, 1);
    } else {
      dob = _dob!;
    }

    if (_editing) {
      final p = widget.pet!;
      p
        ..name = _name.text.trim()
        ..species = _species!
        ..breed = _breed.text.trim()
        ..gender = _gender!
        ..dob = dob
        ..dobEstimated = _unknownDob
        ..weightKg = w
        ..photoBytes = _photo;
      s.updatePet(p);
    } else {
      s.addPet(Pet(
        id: newId(),
        name: _name.text.trim(),
        species: _species!,
        breed: _breed.text.trim(),
        gender: _gender!,
        dob: dob,
        dobEstimated: _unknownDob,
        weightKg: w,
        photoBytes: _photo,
      ));
    }
    Navigator.of(context).pop();
    showAppSnack(context, _editing ? 'Pet updated' : 'Pet saved');
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      showBack: true,
      breadcrumb:
          _editing ? 'Pets › ${widget.pet!.name} › Edit' : 'Pets › Add New Pet',
      children: [
        PageTitle(_editing ? 'Edit Pet' : 'Add New Pet'),
        Center(
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickPhoto,
                child: Stack(
                  children: [
                    PetAvatar(radius: 52, photo: _photo),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                            color: AppColors.primary, shape: BoxShape.circle),
                        child: const Icon(Icons.photo_camera,
                            size: 20, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: _pickPhoto,
                child:
                    Text(_photo == null ? 'Add Pet Photo' : 'Change Pet Photo'),
              ),
            ],
          ),
        ),
        const SectionTitle('Pet Information'),
        Form(
          key: _form,
          child: Column(
            children: [
              AppTextField(
                  label: 'Pet Name',
                  hint: 'Enter pet name',
                  controller: _name),
              AppDropdown<String>(
                label: 'Species',
                hint: 'Select species',
                value: _species,
                items: const ['Cat', 'Dog', 'Rabbit', 'Bird', 'Other']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => _species = v,
              ),
              AppTextField(
                  label: 'Pet Breed',
                  hint: 'Enter breed',
                  controller: _breed),
              AppDropdown<String>(
                label: 'Gender',
                hint: 'Select gender',
                value: _gender,
                items: const ['Male', 'Female']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => _gender = v,
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppColors.primary,
                title: Text("I don't know the exact date of birth",
                    style: AppText.body),
                subtitle: Text('An approximate age is fine.',
                    style: AppText.caption),
                value: _unknownDob,
                onChanged: (v) => setState(() => _unknownDob = v ?? false),
              ),
              const SizedBox(height: 8),
              if (_unknownDob)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: 'Approximate Age',
                        hint: '0',
                        suffixText: 'years',
                        controller: _ageYears,
                        keyboardType: TextInputType.number,
                        validator: _validateYears,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        label: 'And',
                        hint: '0',
                        suffixText: 'months',
                        controller: _ageMonths,
                        keyboardType: TextInputType.number,
                        validator: _validateMonths,
                      ),
                    ),
                  ],
                )
              else
                PickerField<DateTime>(
                  label: 'Date of Birth',
                  hint: 'DD/MM/YYYY',
                  value: _dob,
                  display: fmtDate,
                  onChanged: (d) => _dob = d,
                  onPick: (ctx) => showDatePicker(
                    context: ctx,
                    initialDate: _dob ?? DateTime.now(),
                    firstDate: DateTime(1995),
                    lastDate: DateTime.now(),
                  ),
                ),
              AppTextField(
                label: 'Weight',
                hint: 'Enter weight',
                suffixText: 'kg',
                controller: _weight,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                helper: 'Example: 4.5',
                validator: (v) {
                  final n = double.tryParse((v ?? '').trim());
                  return (n == null || n <= 0)
                      ? 'Enter a valid weight in kg'
                      : null;
                },
              ),
            ],
          ),
        ),
        PrimaryButton(
            label: _editing ? 'Save Changes' : 'Save Pet', onPressed: _save),
      ],
    );
  }
}
