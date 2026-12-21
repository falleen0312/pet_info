import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, debugPrint, defaultTargetPlatform, kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/models.dart';
import '../utils/format.dart';

class _Reminder {
  _Reminder(this.id, this.title, this.body, this.when);
  final int id;
  final String title, body;
  final DateTime when;
}

/// A plain copy of the appointment facts needed to plan notifications.
class _Plan {
  _Plan(this.id, this.start, this.type, this.pet, this.when);
  final String id, type, pet;
  final String when; // e.g. "15 December 2026 at 8:30 AM"
  final DateTime start;
}

/// Phone notifications for appointments (Android).
///
///  * "Reminder saved"    - right away, when an appointment is added
///  * "Upcoming appointment" - before the appointment (see reminderOffsets)
///  * "Appointment now"   - at the appointment time
///  * "Appointment overdue" - a few minutes later, if it is still not
///                            marked as done
///
/// Reminders are scheduled ON THE PHONE (no server needed), so they also work
/// when the app is closed or offline. If a reminder is already due when the
/// appointment is saved (for example the appointment is tomorrow morning and
/// the "1 day before" time has passed), it is shown straight away instead.
///
/// On the web version this class does nothing. If something doesn't show up,
/// look for lines starting with "Notifications:" in the Debug Console.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  /// When to remind BEFORE the appointment (use 2 entries at most).
  /// Example of another one: (Duration(days: 3), 'in 3 days')
  static const reminderOffsets = <(Duration, String)>[
    (Duration(days: 1), 'in 1 day'),
    (Duration(hours: 2), 'in 2 hours'),
  ];

  // Notification "slots" per appointment (each gets its own id).
  static const _atStartSlot = 2;
  static const _overdueSlot = 3;
  static const _savedSlot = 4;

  /// Android remembers a channel's sound forever. If you change the sound
  /// settings below, also change this id (for example to ..._v3).
  static const _channelId = 'appointment_reminders_v2';

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      'Appointment reminders',
      channelDescription: 'Reminders before your pets\' appointments',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      // Custom chime: android/app/src/main/res/raw/pet_reminder.wav
      // Delete the next line to use the phone's default notification sound.
      sound: RawResourceAndroidNotificationSound('pet_reminder'),
      enableVibration: true,
    ),
  );

  // "late final" so the plugin is never created on unsupported platforms (web).
  late final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void>? _initFuture;
  Future<void> _queue = Future.value();
  bool _ready = false;

  /// Reminders that were already scheduled or shown, so nothing is shown twice.
  static const _handledKey = 'petinfo_notified_v1';
  final Set<String> _handled = {};

  bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> _init() => _initFuture ??= _doInit();

  Future<void> _doInit() async {
    if (!_supported) return;
    try {
      tzdata.initializeTimeZones();

      // Use our paw icon; fall back to the app icon if it isn't installed.
      var started = false;
      for (final icon in const ['ic_notification', '@mipmap/ic_launcher']) {
        try {
          await _plugin.initialize(
            settings: InitializationSettings(
              android: AndroidInitializationSettings(icon),
            ),
          );
          started = true;
          break;
        } catch (e) {
          debugPrint('Notifications: icon "$icon" not usable ($e)');
        }
      }
      if (!started) return;

      // Android 13+ asks the user "Allow notifications?" here.
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final asked = await android?.requestNotificationsPermission();
      final enabled = await android?.areNotificationsEnabled();
      debugPrint('Notifications: permission asked=$asked, enabled=$enabled');

      await _loadHandled();
      _ready = true;
    } catch (e) {
      debugPrint('Notifications: setup failed: $e');
    }
  }

  Future<void> _loadHandled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _handled.addAll(prefs.getStringList(_handledKey) ?? const <String>[]);
    } catch (e) {
      debugPrint('Notifications: could not load history: $e');
    }
  }

  Future<void> _saveHandled() async {
    try {
      while (_handled.length > 400) {
        _handled.remove(_handled.first);
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_handledKey, _handled.toList());
    } catch (e) {
      debugPrint('Notifications: could not save history: $e');
    }
  }

  /// Runs jobs one after another so two quick changes can't overlap.
  Future<void> _enqueue(Future<void> Function() job) {
    return _queue = _queue.then((_) async {
      await _init();
      if (!_ready) return;
      try {
        await job();
      } catch (e) {
        debugPrint('Notifications: job failed: $e');
      }
    });
  }

  int _idFor(String appointmentId, int slot) =>
      ((appointmentId.hashCode & 0x0fffffff) << 3) | slot;

  /// Shows "Reminder saved" on the phone right now (call when adding).
  Future<void> showSaved(Appointment a, String petName) {
    if (!_supported) return Future.value();
    final body = "$petName's ${a.type} is set for "
        '${fmtDate(a.date)} at ${fmtTime(a.time)}.';
    return _enqueue(() async {
      await _plugin.show(
        id: _idFor(a.id, _savedSlot),
        title: 'Reminder saved',
        body: body,
        notificationDetails: _details,
      );
      debugPrint('Notifications: "Reminder saved" shown');
    });
  }

  /// Makes the phone's notifications match [appointments]. Only appointments
  /// that are not yet done get reminders. Notifications that are
  /// already showing in the notification bar are left alone.
  /// [petNames] maps a pet id to its name (used in the message).
  Future<void> rescheduleAll(
    List<Appointment> appointments,
    Map<String, String> petNames,
  ) {
    if (!_supported) return Future.value();
    final plans = <_Plan>[
      for (final a in appointments)
        if (a.status == Appointment.scheduled)
          _Plan(
            a.id,
            a.dateTime,
            a.type,
            petNames[a.petId] ?? 'Your pet',
            '${fmtDate(a.date)} at ${fmtTime(a.time)}',
          ),
    ];
    return _enqueue(() => _apply(plans));
  }

  Future<void> _apply(List<_Plan> plans) async {
    final now = DateTime.now();
    final toSchedule = <_Reminder>[]; // for later (the phone's alarm shows them)
    final toShow = <_Reminder>[]; // already due and never shown: show now
    var historyChanged = false;

    void markHandled(String key) {
      if (_handled.add(key)) historyChanged = true;
    }

    for (final p in plans) {
      String key(int slot) => '${p.id}|$slot|${p.start.millisecondsSinceEpoch}';

      // 1) Reminders BEFORE the appointment.
      int? lateSlot; // the latest one that is already due but was never shown
      final lateKeys = <String>[];
      for (var i = 0; i < reminderOffsets.length; i++) {
        final (offset, label) = reminderOffsets[i];
        final due = p.start.subtract(offset);
        if (due.isAfter(now)) {
          toSchedule.add(_Reminder(
            _idFor(p.id, i),
            'Upcoming appointment',
            "${p.pet}'s ${p.type} is $label (${p.when}).",
            due,
          ));
          markHandled(key(i));
        } else if (now.isBefore(p.start) && !_handled.contains(key(i))) {
          lateSlot = i;
          lateKeys.add(key(i));
        }
      }
      if (lateSlot != null) {
        toShow.add(_Reminder(
          _idFor(p.id, lateSlot),
          'Upcoming appointment',
          "${p.pet}'s ${p.type} is coming up (${p.when}).",
          now,
        ));
        lateKeys.forEach(markHandled);
      }

      // 2) AT the appointment time.
      final overdueAt = p.start.add(Appointment.ongoingWindow);
      final atStartBody =
          "${p.pet}'s ${p.type} is scheduled for now (${p.when}). "
          'Open the app and mark it as done when it is finished.';
      if (p.start.isAfter(now)) {
        toSchedule.add(_Reminder(_idFor(p.id, _atStartSlot),
            'Appointment now', atStartBody, p.start));
        markHandled(key(_atStartSlot));
      } else if (!_handled.contains(key(_atStartSlot))) {
        if (now.isBefore(overdueAt)) {
          toShow.add(_Reminder(_idFor(p.id, _atStartSlot),
              'Appointment now', atStartBody, now));
        }
        markHandled(key(_atStartSlot));
      }

      // 3) OVERDUE: a few minutes after, if it is still not confirmed.
      final overdueBody =
          "${p.pet}'s ${p.type} was scheduled for ${p.when}. "
          'Please open the app and mark it as done.';
      if (overdueAt.isAfter(now)) {
        toSchedule.add(_Reminder(_idFor(p.id, _overdueSlot),
            'Appointment overdue', overdueBody, overdueAt));
        markHandled(key(_overdueSlot));
      } else if (!_handled.contains(key(_overdueSlot))) {
        if (now.difference(overdueAt) < const Duration(hours: 3)) {
          toShow.add(_Reminder(_idFor(p.id, _overdueSlot),
              'Appointment overdue', overdueBody, now));
        }
        markHandled(key(_overdueSlot));
      }
    }

    // Remove scheduled notifications that no longer apply (deleted, edited,
    // or the appointment is now ongoing/done).
    final wanted = {for (final r in toSchedule) r.id};
    for (final p in await _plugin.pendingNotificationRequests()) {
      if (!wanted.contains(p.id)) await _plugin.cancel(id: p.id);
    }

    for (final r in toSchedule) {
      await _schedule(r);
    }
    for (final r in toShow) {
      await _plugin.show(
        id: r.id,
        title: r.title,
        body: r.body,
        notificationDetails: _details,
      );
    }
    if (historyChanged) await _saveHandled();
    debugPrint('Notifications: ${toSchedule.length} scheduled for later, '
        '${toShow.length} shown now');
  }

  bool _exactWarned = false;

  /// Schedules one notification. It tries an exact-time alarm first (needs the
  /// exact-alarm lines in AndroidManifest.xml). If the phone doesn't allow
  /// that, it falls back to an "about on time" alarm that can be a few minutes
  /// late.
  Future<void> _schedule(_Reminder r) async {
    // Same moment in time, expressed in UTC (the phone converts it back).
    final when = tz.TZDateTime.from(r.when, tz.UTC);
    try {
      await _plugin.zonedSchedule(
        id: r.id,
        title: r.title,
        body: r.body,
        scheduledDate: when,
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } catch (e) {
      if (!_exactWarned) {
        _exactWarned = true;
        debugPrint('Notifications: exact alarms not allowed, using inexact '
            'ones ($e)');
      }
      await _plugin.zonedSchedule(
        id: r.id,
        title: r.title,
        body: r.body,
        scheduledDate: when,
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  /// Removes every notification (used on log out).
  Future<void> cancelAll() {
    if (!_supported) return Future.value();
    return _enqueue(() => _plugin.cancelAll());
  }
}
