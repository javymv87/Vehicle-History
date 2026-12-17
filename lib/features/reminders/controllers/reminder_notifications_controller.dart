import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/data_providers.dart';
import '../../../data/models/notification_plan.dart';
import '../../../data/models/reminder.dart';
import '../../../data/models/reminder_status.dart';
import '../../../data/notifications/notification_scheduler.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../shared/utils/calendar_date_conversion.dart';
import '../../settings/controllers/settings_controller.dart';

/// The phone's clock in local time: the "today" and "now" of the
/// notification plan. Overridden in tests.
final notificationClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// The live, open reminders of every active vehicle, for the notification
/// plan: the single stream the resync listens to. It emits after every
/// reminder write and after a vehicle is archived, reactivated, moved to
/// the Trash, restored or purged, and it is rebuilt on the new connection
/// after an import or a Drive restore.
///
/// Read only once the database is open, like the settings providers.
final notificationRemindersProvider =
    StreamProvider<List<ActiveReminder>>((ref) {
  if (ref.watch(databaseReadyProvider) is! AsyncData) {
    return const Stream.empty();
  }
  return ref.watch(reminderRepositoryProvider).watchActiveAcrossVehicles();
});

/// The language the app is set to, for the notification texts: its code, or
/// `null` for the device language.
///
/// The resync waits for it: at start the app shows the device language for
/// an instant, until the stored one is read, and notifications scheduled
/// then would carry texts in the wrong language. Unlike
/// `languageSettingProvider` it also has a value after a read failure (the
/// device language, which is what the app then shows), so "not read yet"
/// never lasts.
final notificationLanguageProvider = StreamProvider<String?>((ref) {
  if (ref.watch(databaseReadyProvider) is! AsyncData) {
    return const Stream.empty();
  }
  return ref
      .watch(settingsRepositoryProvider)
      .watchLanguage()
      .map<String?>((language) => language.languageCode)
      .transform(
    StreamTransformer.fromHandlers(
      handleError: (error, stackTrace, sink) {
        debugPrint('Reading the language failed, using the device one: $error');
        sink.add(null);
      },
    ),
  );
});

/// What the app shows about the reminder notifications.
class ReminderNotificationsState {
  /// Creates the state; the default is "nothing known yet".
  const ReminderNotificationsState({
    this.permissionGranted,
    this.plan = const [],
    this.promptPermission = false,
    this.tappedReminderId,
  });

  /// Whether the phone lets the app show notifications; `null` until the
  /// first resync has asked.
  final bool? permissionGranted;

  /// The plan of the last resync, as derived from the data; what is really
  /// pending is this plan when [permissionGranted], nothing otherwise.
  final List<PlannedNotification> plan;

  /// Whether the explanatory permission dialog should be shown now: the
  /// switch is on, something would be scheduled, the permission is missing
  /// and it was never asked on this phone.
  final bool promptPermission;

  /// The reminder of a notification the user tapped and the app has not
  /// opened yet; `null` once opened.
  final String? tappedReminderId;

  /// Returns a copy with the given fields replaced; [tappedReminderId] is
  /// replaced only when [setTapped] is true, so it can be cleared.
  ReminderNotificationsState copyWith({
    bool? permissionGranted,
    List<PlannedNotification>? plan,
    bool? promptPermission,
    String? tappedReminderId,
    bool setTapped = false,
  }) =>
      ReminderNotificationsState(
        permissionGranted: permissionGranted ?? this.permissionGranted,
        plan: plan ?? this.plan,
        promptPermission: promptPermission ?? this.promptPermission,
        tappedReminderId: setTapped ? tappedReminderId : this.tappedReminderId,
      );
}

/// What the last successful resync left pending: when nothing of it has
/// changed, the next one has nothing to do.
typedef _SyncedKey = ({
  List<PlannedNotification> scheduled,
  String? zone,
  String channel,
});

/// Keeps the phone's pending notifications equal to the plan
/// (`Docs/08_recordatorios.md`, "Notificaciones"): the one place that
/// resyncs. Nothing about notifications is stored: every resync derives the
/// plan again (`planNotifications`) and replaces what is pending.
///
/// It listens to the data instead of being called by every screen: the
/// reminders of the active vehicles, the general lead and this phone's
/// notification settings. The host widget adds the rest: the language
/// ([useTexts]), the app start and the return to the foreground
/// ([refresh]), where the day and the phone's time zone may have changed.
///
/// A resync never fails anything: it runs after the write that caused it,
/// and an error is logged and left for the next start. Resyncs never
/// overlap: one asked for while another runs is done right after it.
///
/// Kept alive: the plugin is initialised once per process and the tap of a
/// notification can arrive at any time.
class ReminderNotificationsController
    extends Notifier<ReminderNotificationsState> {
  /// The texts in the app's current language; `null` until the host gives
  /// them, and no resync runs before.
  NotificationTexts? _texts;

  /// The language of [_texts], to ignore a call that changes nothing.
  String? _language;

  /// The plugin initialisation of this process, started once.
  Future<void>? _initialising;

  /// Whether a resync is running, and whether another was asked meanwhile.
  bool _syncing = false;
  bool _dirty = false;

  /// What the last successful resync scheduled.
  _SyncedKey? _synced;

  @override
  ReminderNotificationsState build() {
    ref
      ..listen(notificationRemindersProvider, (_, __) => _requestSync())
      ..listen(reminderLeadProvider, (_, __) => _requestSync())
      ..listen(notificationSettingsProvider, (_, __) => _requestSync())
      ..listen(notificationLanguageProvider, (_, __) => _requestSync());
    return const ReminderNotificationsState();
  }

  /// Initialises the notifications (once per process), picks up the
  /// notification that started the app, if any, and resyncs. Called by the
  /// host when the database is ready. Never throws.
  Future<void> start() async {
    try {
      await _initialise();
    } on Object catch (error, stackTrace) {
      _log('Initialising the notifications failed', error, stackTrace);
    }
    _requestSync();
  }

  /// Uses [texts], in [language], for the notifications from now on. A new
  /// language resyncs: the texts are fixed when a notification is
  /// scheduled.
  void useTexts(NotificationTexts texts, {required String language}) {
    if (_language == language) return;
    _language = language;
    _texts = texts;
    _requestSync();
  }

  /// Resyncs now: the app came back to the foreground, where the day, the
  /// phone's time zone or the permission may have changed.
  void refresh() => _requestSync();

  /// The live reminder with [reminderId], or `null` when it no longer
  /// exists or its vehicle is in the Trash: where a tapped notification
  /// goes. A read error counts as missing.
  Future<Reminder?> reminderOf(String reminderId) async {
    try {
      return await ref.read(reminderRepositoryProvider).getById(reminderId);
    } on Object catch (error, stackTrace) {
      _log('Reading the tapped reminder failed', error, stackTrace);
      return null;
    }
  }

  /// Marks the tapped notification as opened.
  void clearTap() => state = state.copyWith(setTapped: true);

  /// Records the answer to the explanatory dialog: the permission is never
  /// asked again on this phone, and when [accepted] the system prompt is
  /// shown. Then resyncs. Never throws.
  Future<void> answerPermissionPrompt({required bool accepted}) async {
    state = state.copyWith(promptPermission: false);
    try {
      await ref
          .read(settingsRepositoryProvider)
          .writeNotificationPermissionAsked();
      if (accepted) {
        await ref.read(notificationSchedulerProvider).requestPermission();
      }
    } on Object catch (error, stackTrace) {
      _log('Asking for the notification permission failed', error, stackTrace);
    }
    _requestSync();
  }

  /// Opens the app's notification page of the phone's settings; the state
  /// follows when the app comes back ([refresh]). Never throws.
  Future<void> openSystemSettings() async {
    try {
      await ref.read(notificationSchedulerProvider).openSystemSettings();
    } on Object catch (error, stackTrace) {
      _log('Opening the notification settings failed', error, stackTrace);
    }
  }

  /// Debug only: schedules the first notification of the plan once more,
  /// one minute from now, through the same scheduler and channel. Answers
  /// `false` when there is nothing to schedule, the permission is missing
  /// or the scheduling failed.
  Future<bool> scheduleTest() async {
    final texts = _texts;
    final plan = state.plan;
    if (texts == null || plan.isEmpty || state.permissionGranted != true) {
      return false;
    }
    try {
      await ref.read(notificationSchedulerProvider).scheduleTest(
            plan.first,
            texts,
            delay: const Duration(minutes: 1),
          );
      return true;
    } on Object catch (error, stackTrace) {
      _log('Scheduling the test notification failed', error, stackTrace);
      return false;
    }
  }

  /// Initialises the plugin once; a failure is forgotten so the next
  /// resync tries again.
  Future<void> _initialise() => _initialising ??= () async {
        try {
          final scheduler = ref.read(notificationSchedulerProvider);
          await scheduler.initialize(onTap: _onTap);
          final launched = await scheduler.launchReminderId();
          if (launched != null) _onTap(launched);
        } on Object {
          _initialising = null;
          rethrow;
        }
      }();

  /// A notification of [reminderId] was tapped: the host opens it.
  void _onTap(String reminderId) {
    if (!ref.mounted) return;
    state = state.copyWith(tappedReminderId: reminderId, setTapped: true);
  }

  /// Asks for a resync, now or right after the one that is running. Starts
  /// in a microtask, so it is safe to call while widgets are building.
  void _requestSync() {
    _dirty = true;
    if (_syncing) return;
    _syncing = true;
    scheduleMicrotask(() async {
      try {
        while (_dirty && ref.mounted) {
          _dirty = false;
          try {
            await _sync();
          } on Object catch (error, stackTrace) {
            // Never propagated: the write that caused it has already
            // succeeded. The next start resyncs from scratch.
            _log('Resyncing the notifications failed', error, stackTrace);
          }
        }
      } finally {
        _syncing = false;
      }
    });
  }

  /// One resync: derives the plan and makes the pending notifications
  /// equal to it. Waits until the texts, the reminders, the settings and
  /// the stored language are known, and the texts are in that language.
  Future<void> _sync() async {
    final texts = _texts;
    final reminders = ref.read(notificationRemindersProvider).value;
    final settings = ref.read(notificationSettingsProvider).value;
    final language = ref.read(notificationLanguageProvider);
    if (texts == null ||
        reminders == null ||
        settings == null ||
        !language.hasValue) {
      return;
    }
    // The texts in hand are still in the device language while the app is
    // switching to the stored one: the host gives the right ones in the
    // next frame, and that call resyncs.
    final wanted = language.value;
    if (wanted != null && wanted != _language) return;
    final lead = ref.read(reminderLeadProvider).value ?? const ReminderLead();
    final now = ref.read(notificationClockProvider)();
    final plan = settings.enabled
        ? planNotifications(
            reminders: reminders,
            today: calendarDateOf(now),
            now: NotificationTime(now.hour, now.minute),
            lead: lead,
            time: settings.time,
            texts: texts,
          )
        : const <PlannedNotification>[];

    await _initialise();
    final scheduler = ref.read(notificationSchedulerProvider);
    final granted = await scheduler.permissionGranted();
    // Without the permission nothing is scheduled, and nothing fails.
    final scheduled = granted ? plan : const <PlannedNotification>[];
    final key = (
      scheduled: scheduled,
      zone: await ref.read(deviceTimeZoneProvider).currentId(),
      channel: texts.channelName,
    );
    final synced = _synced;
    final unchanged = synced != null &&
        synced.zone == key.zone &&
        synced.channel == key.channel &&
        listEquals(synced.scheduled, key.scheduled);
    if (!unchanged) {
      // Forgotten first: a failure half way leaves an unknown state.
      _synced = null;
      await scheduler.replacePending(scheduled, texts);
      _synced = key;
      if (kDebugMode) await _logPending(scheduler, scheduled.length);
    }
    if (!ref.mounted) return;
    state = state.copyWith(
      permissionGranted: granted,
      plan: plan,
      promptPermission:
          plan.isNotEmpty && !granted && !settings.permissionAsked,
    );
  }

  /// Debug builds only: writes what the system holds next to the size of
  /// the plan, to compare them on a phone.
  Future<void> _logPending(NotificationScheduler scheduler, int planned) async {
    final pending = await scheduler.pending();
    debugPrint(
      'Notifications: $planned planned, ${pending.length} pending'
      '${pending.isEmpty ? '' : ':\n  ${pending.join('\n  ')}'}',
    );
  }

  /// Logs a failure that must not reach the user.
  void _log(String what, Object error, StackTrace stackTrace) =>
      debugPrint('$what: $error\n$stackTrace');
}

/// The [ReminderNotificationsController] of the app.
final reminderNotificationsControllerProvider = NotifierProvider<
    ReminderNotificationsController,
    ReminderNotificationsState>(ReminderNotificationsController.new);
