import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart'
    show CollectionReference, FieldValue, FirebaseFirestore, SetOptions;
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import '../utils/format.dart';
import 'notification_service.dart';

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
  Timer? _ticker;

  String userName = '';
  String email = '';

  /// Profile picture (shown on the Me page). Null = none chosen yet.
  Uint8List? profilePhoto;

  /// Phone reminders wait until the first load is finished, so they know
  /// the pets' names.
  bool _initialLoadDone = false;

  String get firstName {
    final parts = userName.trim().split(RegExp(r'\s+'));
    return (parts.isEmpty || parts.first.isEmpty) ? 'there' : parts.first;
  }

  final List<Pet> pets = [];
  final List<MedicalRecord> records = [];
  final List<Appointment> appointments = [];

  /// The list shown on the bell / Notifications screen.
  /// It is not stored anywhere: it is worked out from the appointments
  /// (see _rebuildNotifications). Only the "read" marks are saved, on the device.
  final List<AppNotification> notifications = [];
  final Set<String> _readIds = {};
  String _notifSig = '';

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
    await _loadRead();
    try {
      await Future.wait([
        _listenProfile(),
        _listen<Pet>('pets', pets, Pet.fromJson, onData: _onDataChanged),
        _listen<MedicalRecord>('records', records, MedicalRecord.fromJson),
        _listen<Appointment>(
            'appointments', appointments, Appointment.fromJson,
            onData: _onDataChanged),
      ]).timeout(const Duration(seconds: 8));
    } on TimeoutException {
      debugPrint('Firestore: first load took too long, continuing anyway.');
    }
    _initialLoadDone = true;
    _rebuildNotifications();
    _syncReminders();
    // Reminders become "due" as time passes, so check again every 10 seconds.
    _ticker = Timer.periodic(const Duration(seconds: 10), (_) {
      if (_rebuildNotifications()) notifyListeners();
    });
    notifyListeners();
  }

  /// Called on log out: stop listening and forget this user's data in memory.
  /// (The data itself stays safe in Firestore.)
  void unload() {
    _stopListening();
    _clearData();
    NotificationService.instance.cancelAll();
    userName = '';
    email = '';
    _uid = '';
  }

  void _stopListening() {
    _ticker?.cancel();
    _ticker = null;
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
    _readIds.clear();
    _notifSig = '';
    profilePhoto = null;
    _initialLoadDone = false;
  }

  /// Keeps [target] in sync with one Firestore collection.
  /// The returned future completes when the first snapshot has arrived.
  Future<void> _listen<T>(
    String name,
    List<T> target,
    T Function(Map<String, dynamic>) fromJson, {
    void Function()? onData,
  }) {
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
        onData?.call();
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

  /// Profile picture: kept as text in the user's own Firestore document.
  Future<void> _listenProfile() {
    final firstLoad = Completer<void>();
    final sub = _db.collection('users').doc(_uid).snapshots().listen(
      (snap) {
        final text = snap.data()?['photo'] as String?;
        Uint8List? bytes;
        if (text != null && text.isNotEmpty) {
          try {
            bytes = base64Decode(text);
          } catch (_) {
            bytes = null;
          }
        }
        profilePhoto = bytes;
        if (!firstLoad.isCompleted) firstLoad.complete();
        notifyListeners();
      },
      onError: (Object e) {
        debugPrint('Firestore profile listener error: $e');
        if (!firstLoad.isCompleted) firstLoad.complete();
      },
    );
    _subs.add(sub);
    return firstLoad.future;
  }

  /// Saves the profile picture (or removes it when [bytes] is null).
  void setProfilePhoto(Uint8List? bytes) {
    profilePhoto = bytes;
    notifyListeners();
    _write(_db.collection('users').doc(_uid).set(
      {'photo': bytes == null ? FieldValue.delete() : base64Encode(bytes)},
      SetOptions(merge: true),
    ));
  }

  /// Pets or appointments changed: refresh the bell list and phone reminders.
  void _onDataChanged() {
    _rebuildNotifications();
    if (_initialLoadDone) _syncReminders();
  }

  /// Keeps the phone's scheduled reminders in step with the appointments.
  void _syncReminders() {
    NotificationService.instance.rescheduleAll(
      appointments,
      {for (final p in pets) p.id: p.name},
    );
  }

  /// Fire-and-forget write. The UI updates from the local cache immediately,
  /// so we don't make the user wait for the server.
  void _write(Future<void> op) {
    op.catchError((Object e) {
      debugPrint('Firestore write failed: $e');
    });
  }

  // ---------------- In-app notifications (bell) ----------------
  /// Works out the bell list from the appointments:
  ///  * "Reminder saved" for appointments added in the last 24 hours
  ///  * one reminder for each entry of NotificationService.reminderOffsets,
  ///    from the moment it is due until the appointment starts
  /// Returns true if the list changed (so the caller should notify listeners).
  bool _rebuildNotifications() {
    final now = DateTime.now();
    final found = <(DateTime, AppNotification)>[];

    for (final a in appointments) {
      final pet = petById(a.petId)?.name ?? 'Your pet';
      final what = "$pet's ${a.type}";
      final when = '${fmtDate(a.date)} at ${fmtTime(a.time)}';

      final created = _createdAt(a);
      if (created != null &&
          !created.isAfter(now) &&
          now.difference(created) < const Duration(hours: 24)) {
        final id = '${a.id}_saved';
        found.add((
          created,
          AppNotification(
            id: id,
            title: 'Reminder saved',
            message: '$what reminder was added for $when.',
            trigger: 'Sent when you add an appointment',
            timeLabel: _ago(created, now),
            icon: Icons.check_circle_outline,
            appointmentId: a.id,
            read: _readIds.contains(id),
          )
        ));
      }

      final st = a.statusAt(now);
      if (a.status == Appointment.scheduled &&
          !now.isBefore(a.dateTime) &&
          now.difference(a.dateTime) < const Duration(days: 7)) {
        // 1) At the appointment time.
        final nowId = '${a.id}_now';
        found.add((
          a.dateTime,
          AppNotification(
            id: nowId,
            title: 'Appointment now',
            message:
                '$what is scheduled for now ($when). Mark it as done when it is finished.',
            trigger: 'Sent at the appointment time',
            timeLabel: _ago(a.dateTime, now),
            icon: Icons.alarm,
            appointmentId: a.id,
            read: _readIds.contains(nowId),
          )
        ));
        // 2) A few minutes later, if the user still hasn't confirmed.
        if (st == ApptStatus.overdue) {
          final overdueAt = a.dateTime.add(Appointment.ongoingWindow);
          final id = '${a.id}_overdue';
          found.add((
            overdueAt,
            AppNotification(
              id: id,
              title: 'Did the appointment happen?',
              message:
                  '$what was scheduled for $when. Tap to update it.',
              trigger: 'Sent when an appointment is overdue',
              timeLabel: _ago(overdueAt, now),
              icon: Icons.warning_amber_rounded,
              appointmentId: a.id,
              read: _readIds.contains(id),
            )
          ));
        }
      }
      if (st != ApptStatus.upcoming) continue; // reminders only before it starts
      for (var i = 0; i < NotificationService.reminderOffsets.length; i++) {
        final (offset, label) = NotificationService.reminderOffsets[i];
        final due = a.dateTime.subtract(offset);
        if (due.isAfter(now)) continue; // not due yet
        final id = '${a.id}_r$i';
        found.add((
          due,
          AppNotification(
            id: id,
            title: 'Appointment $label',
            message: '$what is $label ($when).',
            trigger:
                'Sent ${label.replaceFirst('in ', '')} before an appointment',
            timeLabel: _ago(due, now),
            icon: a.type == 'Vaccination'
                ? Icons.vaccines_outlined
                : Icons.event_available_outlined,
            appointmentId: a.id,
            read: _readIds.contains(id),
          )
        ));
      }
    }

    found.sort((x, y) => y.$1.compareTo(x.$1)); // newest first
    final items = [for (final f in found) f.$2];
    final sig = items.map((n) => '${n.id}|${n.timeLabel}|${n.read}').join(',');
    if (sig == _notifSig) return false;
    _notifSig = sig;
    notifications
      ..clear()
      ..addAll(items);
    return true;
  }

  /// Appointment ids made by newId() are timestamps, so they tell us when
  /// the appointment was added.
  DateTime? _createdAt(Appointment a) {
    final micros = int.tryParse(a.id);
    if (micros == null) return null;
    try {
      return DateTime.fromMicrosecondsSinceEpoch(micros);
    } catch (_) {
      return null;
    }
  }

  String _ago(DateTime t, DateTime now) {
    final d = now.difference(t);
    if (d.inMinutes < 1) return 'Just now';
    if (d.inMinutes < 60) return '${d.inMinutes} min ago';
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(t.year, t.month, t.day);
    final days = today.difference(day).inDays;
    if (days <= 0) return 'Today';
    if (days == 1) return 'Yesterday';
    return '$days days ago';
  }

  String get _readKey => 'petinfo_read_notifications_$_uid';

  Future<void> _loadRead() async {
    _readIds.clear();
    try {
      final prefs = await SharedPreferences.getInstance();
      _readIds.addAll(prefs.getStringList(_readKey) ?? const <String>[]);
    } catch (e) {
      debugPrint('Could not load read notifications: $e');
    }
  }

  Future<void> _saveRead() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_readKey, _readIds.toList());
    } catch (e) {
      debugPrint('Could not save read notifications: $e');
    }
  }

  int get unreadCount => notifications.where((n) => !n.read).length;

  void markRead(String id) {
    _readIds.add(id);
    _rebuildNotifications();
    _saveRead();
    notifyListeners();
  }

  void markAllRead() {
    _readIds.addAll(notifications.map((n) => n.id));
    _rebuildNotifications();
    _saveRead();
    notifyListeners();
  }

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

  /// Appointments that are not finished yet (upcoming, in progress or overdue).
  List<Appointment> get upcoming =>
      appointments.where((a) => a.status != Appointment.completed).toList()
        ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

  /// Finished appointments, newest first.
  List<Appointment> get completedAppointments =>
      appointments.where((a) => a.status == Appointment.completed).toList()
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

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
    _onDataChanged();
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
    _onDataChanged();
    NotificationService.instance
        .showSaved(a, petById(a.petId)?.name ?? 'Your pet');
    notifyListeners();
    _write(_col('appointments').doc(a.id).set(a.toJson()));
  }

  void updateAppointment(Appointment a) {
    _onDataChanged();
    notifyListeners();
    _write(_col('appointments').doc(a.id).set(a.toJson()));
  }

  /// Marks an appointment as scheduled, in_progress or completed
  /// (use the Appointment.scheduled / inProgress / completed constants).
  void setAppointmentStatus(Appointment a, String status) {
    a.status = status;
    _onDataChanged();
    notifyListeners();
    _write(_col('appointments').doc(a.id).set(a.toJson()));
  }

  void removeAppointment(String id) {
    appointments.removeWhere((a) => a.id == id);
    _onDataChanged();
    notifyListeners();
    _write(_col('appointments').doc(id).delete());
  }

  /// Only redraws the screens. It does NOT save anything: edit screens must
  /// call updatePet / updateAppointment / updateRecord instead.
  void refresh() => notifyListeners();
}
