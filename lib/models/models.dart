import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

class Pet {
  Pet({
    required this.id,
    required this.name,
    required this.species,
    required this.breed,
    required this.gender,
    required this.dob,
    required this.weightKg,
    this.photoBytes,
    this.dobEstimated = false,
  });
  final String id;
  String name, species, breed, gender;

  /// Date of birth. When [dobEstimated] is true the owner doesn't know the
  /// exact date, so this is an estimate worked out from the age they entered.
  DateTime dob;
  bool dobEstimated;
  double weightKg;
  Uint8List? photoBytes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'species': species,
        'breed': breed,
        'gender': gender,
        'dob': dob.toIso8601String(),
        'dobEstimated': dobEstimated,
        'weightKg': weightKg,
        'photo': photoBytes == null ? null : base64Encode(photoBytes!),
      };

  factory Pet.fromJson(Map<String, dynamic> j) => Pet(
        id: j['id'] as String,
        name: j['name'] as String,
        species: j['species'] as String,
        breed: j['breed'] as String,
        gender: j['gender'] as String,
        dob: DateTime.parse(j['dob'] as String),
        // Pets saved before this option existed don't have the field.
        dobEstimated: (j['dobEstimated'] as bool?) ?? false,
        weightKg: (j['weightKg'] as num).toDouble(),
        photoBytes:
            j['photo'] == null ? null : base64Decode(j['photo'] as String),
      );
}

class MedicalRecord {
  MedicalRecord({
    required this.id,
    required this.petId,
    required this.type,
    required this.date,
    required this.clinic,
    required this.diagnosis,
    required this.medication,
  });
  final String id;
  String petId, type, clinic, diagnosis, medication;
  DateTime date;

  Map<String, dynamic> toJson() => {
        'id': id,
        'petId': petId,
        'type': type,
        'date': date.toIso8601String(),
        'clinic': clinic,
        'diagnosis': diagnosis,
        'medication': medication,
      };

  factory MedicalRecord.fromJson(Map<String, dynamic> j) => MedicalRecord(
        id: j['id'] as String,
        petId: j['petId'] as String,
        type: j['type'] as String,
        date: DateTime.parse(j['date'] as String),
        clinic: j['clinic'] as String,
        diagnosis: j['diagnosis'] as String,
        medication: j['medication'] as String,
      );
}

/// What an appointment looks like to the user right now.
enum ApptStatus { upcoming, inProgress, overdue, completed }

class Appointment {
  Appointment({
    required this.id,
    required this.petId,
    required this.type,
    required this.clinic,
    required this.date,
    required this.time,
    this.notes = '',
    this.status = scheduled,
  });

  /// Values kept in [status] (plain text, so Firestore can save them).
  static const scheduled = 'scheduled';
  static const inProgress = 'in_progress';
  static const completed = 'completed';

  /// How long after the appointment time it still counts as "Ongoing".
  /// After that, if it is not marked as done, it is Overdue.
  /// (Example: appointment at 8:00 -> Ongoing at 8:00, Overdue from 8:01.)
  static const ongoingWindow = Duration(minutes: 1);

  final String id;
  String petId, type, clinic, notes;
  DateTime date;
  TimeOfDay time;

  /// What the user told us: scheduled (default), in_progress or completed.
  String status;

  DateTime get dateTime =>
      DateTime(date.year, date.month, date.day, time.hour, time.minute);

  /// What to show right now, based on the appointment time:
  ///  * Completed - the user pressed "Done"
  ///  * Ongoing   - the user pressed "Ongoing", or it is appointment time
  ///  * Upcoming  - the appointment time hasn't come yet
  ///  * Overdue   - the time has passed and the user hasn't confirmed anything
  ApptStatus statusAt(DateTime now) {
    if (status == completed) return ApptStatus.completed;
    if (status == inProgress) return ApptStatus.inProgress;
    if (now.isBefore(dateTime)) return ApptStatus.upcoming;
    if (now.isBefore(dateTime.add(ongoingWindow))) return ApptStatus.inProgress;
    return ApptStatus.overdue;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'petId': petId,
        'type': type,
        'clinic': clinic,
        'date': date.toIso8601String(),
        'hour': time.hour,
        'minute': time.minute,
        'notes': notes,
        'status': status,
      };

  factory Appointment.fromJson(Map<String, dynamic> j) => Appointment(
        id: j['id'] as String,
        petId: j['petId'] as String,
        type: j['type'] as String,
        clinic: j['clinic'] as String,
        date: DateTime.parse(j['date'] as String),
        time: TimeOfDay(hour: j['hour'] as int, minute: j['minute'] as int),
        notes: (j['notes'] as String?) ?? '',
        // Appointments saved before this option existed don't have the field.
        status: (j['status'] as String?) ?? scheduled,
      );
}

class Vaccine {
  const Vaccine({
    required this.name,
    required this.disease,
    required this.summary,
    required this.why,
    required this.dogsAge,
    required this.catsAge,
    required this.badge,
    required this.badgeImportant,
  });
  final String name, disease, summary, why, dogsAge, catsAge, badge;
  final bool badgeImportant;
}

/// In-app alert sent BY the app (different from a Reminder = appointment the user schedules).
class AppNotification {
  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.trigger,
    required this.timeLabel,
    required this.icon,
    this.appointmentId,
    this.read = false,
  });
  final String id, title, message, trigger, timeLabel;
  final IconData icon;
  final String? appointmentId;
  bool read;
}
