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
  });
  final String id;
  String name, species, breed, gender;
  DateTime dob;
  double weightKg;
  Uint8List? photoBytes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'species': species,
        'breed': breed,
        'gender': gender,
        'dob': dob.toIso8601String(),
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

class Appointment {
  Appointment({
    required this.id,
    required this.petId,
    required this.type,
    required this.clinic,
    required this.date,
    required this.time,
    this.notes = '',
  });
  final String id;
  String petId, type, clinic, notes;
  DateTime date;
  TimeOfDay time;

  DateTime get dateTime =>
      DateTime(date.year, date.month, date.day, time.hour, time.minute);

  Map<String, dynamic> toJson() => {
        'id': id,
        'petId': petId,
        'type': type,
        'clinic': clinic,
        'date': date.toIso8601String(),
        'hour': time.hour,
        'minute': time.minute,
        'notes': notes,
      };

  factory Appointment.fromJson(Map<String, dynamic> j) => Appointment(
        id: j['id'] as String,
        petId: j['petId'] as String,
        type: j['type'] as String,
        clinic: j['clinic'] as String,
        date: DateTime.parse(j['date'] as String),
        time: TimeOfDay(hour: j['hour'] as int, minute: j['minute'] as int),
        notes: (j['notes'] as String?) ?? '',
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
