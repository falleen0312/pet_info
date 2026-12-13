import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

/// App data + local saving (on the device, no backend).
/// Every change calls notifyListeners(), which also saves to the device.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  /// true  = every NEW account starts with the sample pets/records (good for demos)
  /// false = every NEW account starts empty
  static const seedNewAccounts = false;

  static const _storagePrefix = 'petinfo_data_v1_';
  String _storageKey = '';
  bool _loaded = false;

  String userName = '';
  String email = '';

  String get firstName {
    final parts = userName.trim().split(RegExp(r'\s+'));
    return (parts.isEmpty || parts.first.isEmpty) ? 'there' : parts.first;
  }

  final List<Pet> pets = [];
  final List<MedicalRecord> records = [];
  final List<Appointment> appointments = [];
  final List<AppNotification> notifications = [];

  static const vaccines = [
    Vaccine(
      name: 'Rabies Vaccine',
      disease: 'Rabies',
      summary: 'Help protect against rabies, a serious viral disease.',
      why:
          'The vaccine helps protect pets against rabies and reduces the risk of spreading this disease to humans and other animals.',
      dogsAge: '12 weeks',
      catsAge: '12 weeks',
      badge: 'Important',
      badgeImportant: true,
    ),
    Vaccine(
      name: 'FeLV Vaccine',
      disease: 'Feline Leukaemia Virus (FeLV)',
      summary: 'Helps protect against feline leukaemia virus.',
      why:
          'FeLV weakens a cat\'s immune system. Vaccination lowers the risk of infection, especially for cats that go outdoors or live with other cats.',
      dogsAge: 'Not applicable',
      catsAge: '8 weeks',
      badge: 'Recommended',
      badgeImportant: false,
    ),
  ];

  // ---------------- Sample data ----------------
  void _seed() {
    _seedData();
    _seedNotifications();
  }

  void _clear() {
    pets.clear();
    records.clear();
    appointments.clear();
    notifications.clear();
  }

  void _seedData() {
    pets
      ..clear()
      ..addAll([
        Pet(
            id: 'p1',
            name: 'Milo',
            species: 'Cat',
            breed: 'Persian',
            gender: 'Male',
            dob: DateTime(2023, 3, 12),
            weightKg: 4.5),
        Pet(
            id: 'p2',
            name: 'Buddy',
            species: 'Dog',
            breed: 'Golden Retriever',
            gender: 'Male',
            dob: DateTime(2024, 6, 20),
            weightKg: 18.0),
      ]);
    records
      ..clear()
      ..addAll([
        MedicalRecord(
            id: 'r1',
            petId: 'p1',
            type: 'General Check-up',
            date: DateTime(2026, 10, 15),
            clinic: 'ABC Veterinary Clinic',
            diagnosis:
                'Routine health examination. Milo is in good overall health.',
            medication: 'No medication required.'),
        MedicalRecord(
            id: 'r2',
            petId: 'p1',
            type: 'Treatment',
            date: DateTime(2026, 6, 10),
            clinic: 'ABC Veterinary Clinic',
            diagnosis: 'Skin irritation treatment.',
            medication: 'Medicated shampoo twice a week for 2 weeks.'),
      ]);
    appointments
      ..clear()
      ..addAll([
        Appointment(
            id: 'a1',
            petId: 'p1',
            type: 'Veterinary Check-up',
            clinic: 'ABC Veterinary Clinic',
            date: DateTime(2026, 11, 5),
            time: const TimeOfDay(hour: 10, minute: 0),
            notes: 'Routine health examination and weight check.'),
        Appointment(
            id: 'a2',
            petId: 'p2',
            type: 'Vaccination',
            clinic: 'ABC Veterinary Clinic',
            date: DateTime(2026, 11, 12),
            time: const TimeOfDay(hour: 14, minute: 0)),
        Appointment(
            id: 'a3',
            petId: 'p1',
            type: 'Dental Check-up',
            clinic: 'ABC Veterinary Clinic',
            date: DateTime(2026, 11, 20),
            time: const TimeOfDay(hour: 11, minute: 0)),
      ]);
  }

  void _seedNotifications() {
    notifications
      ..clear()
      ..addAll([
        AppNotification(
            id: 'n1',
            title: 'Appointment tomorrow',
            message: "Milo's Veterinary Check-up is tomorrow at 10:00 AM.",
            trigger: 'Sent 1 day before an appointment',
            timeLabel: 'Today',
            icon: Icons.event_available_outlined,
            appointmentId: 'a1'),
        AppNotification(
            id: 'n2',
            title: 'Vaccination coming up',
            message: "Buddy's vaccination is on 12 November 2026.",
            trigger: 'Sent 3 days before an appointment',
            timeLabel: 'Yesterday',
            icon: Icons.vaccines_outlined,
            appointmentId: 'a2'),
        AppNotification(
            id: 'n3',
            title: 'Reminder saved',
            message: "Milo's Dental Check-up reminder was added.",
            trigger: 'Sent when you add an appointment',
            timeLabel: '2 days ago',
            icon: Icons.check_circle_outline,
            appointmentId: 'a3',
            read: true),
      ]);
  }

  // ---------------- Saving on the device ----------------
  /// Loads the saved data of one account (called by AuthService on login).
  Future<void> loadForUser({required String email, required String name}) async {
    _loaded = false;
    userName = name;
    this.email = email;
    _storageKey = '$_storagePrefix${email.toLowerCase()}';
    _clear();
    var found = false;
    var savedRead = <String>{};
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null) {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        pets.addAll((m['pets'] as List)
            .map((e) => Pet.fromJson(e as Map<String, dynamic>)));
        records.addAll((m['records'] as List)
            .map((e) => MedicalRecord.fromJson(e as Map<String, dynamic>)));
        appointments.addAll((m['appointments'] as List)
            .map((e) => Appointment.fromJson(e as Map<String, dynamic>)));
        savedRead = (m['readNotifications'] as List).cast<String>().toSet();
        found = true;
      }
    } catch (_) {
      _clear();
      found = false;
    }
    if (!found) {
      if (seedNewAccounts) _seed();
    } else if (seedNewAccounts) {
      _seedNotifications();
      for (final n in notifications) {
        n.read = savedRead.contains(n.id);
      }
    }
    _loaded = true;
  }

  /// Called on log out: forget the account's data in memory (it stays saved on the device).
  void unload() {
    _loaded = false;
    _clear();
    userName = '';
    email = '';
    _storageKey = '';
  }

  Future<void> _save() async {
    if (!_loaded) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _storageKey,
        jsonEncode({
          'pets': pets.map((p) => p.toJson()).toList(),
          'records': records.map((r) => r.toJson()).toList(),
          'appointments': appointments.map((a) => a.toJson()).toList(),
          'readNotifications':
              notifications.where((n) => n.read).map((n) => n.id).toList(),
        }),
      );
    } catch (_) {
      // Saving is best-effort in this prototype.
    }
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
    _save();
  }

  int get unreadCount => notifications.where((n) => !n.read).length;

  // ---------------- Queries ----------------
  Pet? petById(String id) {
    for (final p in pets) {
      if (p.id == id) return p;
    }
    return null;
  }

  MedicalRecord? recordById(String id) {
    for (final r in records) {
      if (r.id == id) return r;
    }
    return null;
  }

  Appointment? appointmentById(String id) {
    for (final a in appointments) {
      if (a.id == id) return a;
    }
    return null;
  }

  List<MedicalRecord> recordsFor(String petId) =>
      records.where((r) => r.petId == petId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  List<Appointment> get upcoming => [...appointments]
    ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

  Appointment? get nextAppointment =>
      upcoming.isEmpty ? null : upcoming.first;

  // ---------------- Commands ----------------
  void addPet(Pet p) {
    pets.add(p);
    notifyListeners();
  }

  void removePet(String id) {
    pets.removeWhere((p) => p.id == id);
    records.removeWhere((r) => r.petId == id);
    appointments.removeWhere((a) => a.petId == id);
    notifyListeners();
  }

  void addRecord(MedicalRecord r) {
    records.add(r);
    notifyListeners();
  }

  void removeRecord(String id) {
    records.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  void addAppointment(Appointment a) {
    appointments.add(a);
    notifyListeners();
  }

  void removeAppointment(String id) {
    appointments.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  void markRead(String id) {
    for (final n in notifications) {
      if (n.id == id) n.read = true;
    }
    notifyListeners();
  }

  void markAllRead() {
    for (final n in notifications) {
      n.read = true;
    }
    notifyListeners();
  }

  /// Call after mutating an existing object in place (edit screens).
  void refresh() => notifyListeners();
}
