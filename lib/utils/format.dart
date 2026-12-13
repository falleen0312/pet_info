import 'package:material_ui/material_ui.dart';

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July',
  'August', 'September', 'October', 'November', 'December'
];

String fmtDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

String fmtTime(TimeOfDay t) {
  final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
  final m = t.minute.toString().padLeft(2, '0');
  return '$h:$m ${t.period == DayPeriod.am ? 'AM' : 'PM'}';
}

String ageText(DateTime dob) {
  final now = DateTime.now();
  var years = now.year - dob.year;
  if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
    years--;
  }
  if (years >= 1) return '$years ${years == 1 ? 'year' : 'years'} old';
  var months = (now.year - dob.year) * 12 + now.month - dob.month;
  if (now.day < dob.day) months--;
  if (months < 0) months = 0;
  return '$months ${months == 1 ? 'month' : 'months'} old';
}

String newId() => DateTime.now().microsecondsSinceEpoch.toString();
