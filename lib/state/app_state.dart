import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart'
    show CollectionReference, FirebaseFirestore;
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';

/// App data, stored in Cloud Firestore under the signed-in user:
///   users/{uid}/pets/{id}
///   users/{uid}/records/{id}
///   users/{uid}/appointments/{id}
///
/// Firestore listeners keep the lists below up to date in real time, so the
/// screens (which listen to this ChangeNotifier) rebuild automatically.
/// Writes show up instantly, even offline, and sync when the connection returns.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  String _uid = '';
  final List<StreamSubscription<dynamic>> _subs = [];

  String userName = '';
  String email = '';

  String get firstName {
    final parts = userName.trim().split(RegExp(r'\s+'));
    return (parts.isEmpty || parts.first.isEmpty) ? 'there' : parts.first;
  }

  final List<Pet> pets = [];
  final List<MedicalRecord> records = [];
  final List<Appointment> appointments = [];

  /// In-app notifications are not stored in Firestore (kept in memory only).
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

  // ---------------- Firestore plumbing ----------------
  CollectionReference<Map<String, dynamic>> _col(String name) =>
      _db.collection('users').doc(_uid).collection(name);

  /// Called by AuthService after a user signs in.
  /// Starts the live listeners and waits for the first data to arrive so the
  /// Home screen already has its pets/appointments when it appears.
  Future<void> start(User user) async {
    _stopListening();
    _clearData();
    _uid = user.uid;
    userName = (user.displayName ?? '').trim();
    email = user.email ?? '';
    try {
      await Future.wait([
        _listen<Pet>('pets', pets, Pet.fromJson),
        _listen<MedicalRecord>('records', records, MedicalRecord.fromJson),
        _listen<Appointment>(
            'appointments', appointments, Appointment.fromJson),
      ]).timeout(const Duration(seconds: 8));
    } on TimeoutException {
      debugPrint('Firestore: first load took too long, continuing anyway.');
    }
    notifyListeners();
  }

  /// Called on log out: stop listening and forget this user's data in memory.
  /// (The data itself stays safe in Firestore.)
  void unload() {
    _stopListening();
    _clearData();
    userName = '';
    email = '';
    _uid = '';
  }

  void _stopListening() {
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
  }

  void _clearData() {
    pets.clear();
    records.clear();
    appointments.clear();
    notifications.clear();
  }

  /// Keeps [target] in sync with one Firestore collection.
  /// The returned future completes when the first snapshot has arrived.
  Future<void> _listen<T>(
    String name,
    List<T> target,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final firstLoad = Completer<void>();
    final sub = _col(name).snapshots().listen(
      (snap) {
        final items = <T>[];
        for (final d in snap.docs) {
          try {
            items.add(fromJson({...d.data(), 'id': d.id}));
          } catch (e) {
            debugPrint('Skipping unreadable "$name" document ${d.id}: $e');
          }
        }
        target
          ..clear()
          ..addAll(items);
        if (!firstLoad.isCompleted) firstLoad.complete();
        notifyListeners();
      },
      onError: (Object e) {
        // Most common cause: security rules not published (permission-denied).
        debugPrint('Firestore "$name" listener error: $e');
        if (!firstLoad.isCompleted) firstLoad.complete();
      },
    );
    _subs.add(sub);
    return firstLoad.future;
  }

  /// Fire-and-forget write. The UI updates from the local cache immediately,
  /// so we don't make the user wait for the server.
  void _write(Future<void> op) {
    op.catchError((Object e) {
      debugPrint('Firestore write failed: $e');
    });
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

  // ---------------- Commands: pets ----------------
  void addPet(Pet p) {
    pets.add(p);
    notifyListeners();
    _write(_col('pets').doc(p.id).set(p.toJson()));
  }

  /// Call after changing fields of an existing pet (edit screen).
  void updatePet(Pet p) {
    notifyListeners();
    _write(_col('pets').doc(p.id).set(p.toJson()));
  }

  /// Deletes the pet AND its medical records and appointments.
  void removePet(String id) {
    final batch = _db.batch();
    batch.delete(_col('pets').doc(id));
    for (final r in records.where((r) => r.petId == id)) {
      batch.delete(_col('records').doc(r.id));
    }
    for (final a in appointments.where((a) => a.petId == id)) {
      batch.delete(_col('appointments').doc(a.id));
    }
    pets.removeWhere((p) => p.id == id);
    records.removeWhere((r) => r.petId == id);
    appointments.removeWhere((a) => a.petId == id);
    notifyListeners();
    _write(batch.commit());
  }

  // ---------------- Commands: medical records ----------------
  void addRecord(MedicalRecord r) {
    records.add(r);
    notifyListeners();
    _write(_col('records').doc(r.id).set(r.toJson()));
  }

  void updateRecord(MedicalRecord r) {
    notifyListeners();
    _write(_col('records').doc(r.id).set(r.toJson()));
  }

  void removeRecord(String id) {
    records.removeWhere((r) => r.id == id);
    notifyListeners();
    _write(_col('records').doc(id).delete());
  }

  // ---------------- Commands: appointments ----------------
  void addAppointment(Appointment a) {
    appointments.add(a);
    notifyListeners();
    _write(_col('appointments').doc(a.id).set(a.toJson()));
  }

  void updateAppointment(Appointment a) {
    notifyListeners();
    _write(_col('appointments').doc(a.id).set(a.toJson()));
  }

  void removeAppointment(String id) {
    appointments.removeWhere((a) => a.id == id);
    notifyListeners();
    _write(_col('appointments').doc(id).delete());
  }

  // ---------------- Notifications (in memory only) ----------------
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

  /// Only redraws the screens. It does NOT save anything: edit screens must
  /// call updatePet / updateAppointment / updateRecord instead.
  void refresh() => notifyListeners();
}
