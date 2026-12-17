import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/app_router.dart';
import '../../../app/router/app_routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/feedback.dart';
import '../controllers/reminder_notifications_controller.dart';
import 'reminder_notification_texts.dart';

/// Connects the reminder notifications to the running app, once the
/// database is ready (`Docs/08_recordatorios.md`, "Notificaciones"). Shows
/// [child] at once and never blocks it.
///
/// - Starts the [ReminderNotificationsController] and keeps it listening
///   to the data while the app is on screen.
/// - Gives it the texts in the app's language, again whenever the language
///   changes, and asks for a resync when the app returns to the foreground
///   (a new day, another time zone, the permission changed in the phone's
///   settings).
/// - Shows the explanatory permission dialog when the controller asks for
///   it: once per phone, and only when something would be scheduled.
/// - Opens the reminder of a tapped notification, also the one that
///   started the app; the Reminders agenda when that reminder is gone.
class ReminderNotificationsHost extends ConsumerStatefulWidget {
  /// Wraps [child], the router.
  const ReminderNotificationsHost({super.key, required this.child});

  /// The app's pages.
  final Widget child;

  @override
  ConsumerState<ReminderNotificationsHost> createState() =>
      _ReminderNotificationsHostState();
}

class _ReminderNotificationsHostState
    extends ConsumerState<ReminderNotificationsHost>
    with WidgetsBindingObserver {
  /// Whether the permission dialog is on screen, so it is never stacked.
  bool _promptOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Listening keeps the controller, and the streams it listens to,
    // active while the app is shown.
    ref
      ..listenManual(
        reminderNotificationsControllerProvider
            .select((state) => state.promptPermission),
        (_, prompt) {
          if (prompt) _afterFrame(_showPermissionDialog);
        },
        fireImmediately: true,
      )
      ..listenManual(
        reminderNotificationsControllerProvider
            .select((state) => state.tappedReminderId),
        (_, reminderId) {
          if (reminderId != null) _afterFrame(() => _open(reminderId));
        },
        fireImmediately: true,
      );
    _afterFrame(
      () => ref.read(reminderNotificationsControllerProvider.notifier).start(),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Below MaterialApp's localisations: the language chosen in Settings,
    // or the device's. A change of language lands here and resyncs.
    final l10n = AppLocalizations.of(context);
    ref.read(reminderNotificationsControllerProvider.notifier).useTexts(
          L10nNotificationTexts(l10n),
          language: l10n.localeName,
        );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(reminderNotificationsControllerProvider.notifier).refresh();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Runs [action] once the current frame is done, if still mounted: the
  /// listeners may fire while the tree is building.
  void _afterFrame(FutureOr<void> Function() action) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(Future.sync(action));
    });
  }

  /// Explains what the notifications are for, then lets the controller
  /// show the system prompt. Cancelling also counts as asked: the app never
  /// insists, and Settings shows how to allow them later.
  Future<void> _showPermissionDialog() async {
    if (_promptOpen) return;
    final navigatorContext =
        ref.read(routerProvider).routerDelegate.navigatorKey.currentContext;
    if (navigatorContext == null) return;
    final l10n = AppLocalizations.of(navigatorContext);
    final controller =
        ref.read(reminderNotificationsControllerProvider.notifier);
    _promptOpen = true;
    final accepted = await confirmAction(
      navigatorContext,
      title: l10n.notificationPermissionTitle,
      confirmLabel: l10n.notificationPermissionAllow,
      message: l10n.notificationPermissionMessage,
    );
    _promptOpen = false;
    await controller.answerPermissionPrompt(accepted: accepted);
  }

  /// Opens the detail of the reminder [reminderId] on top of what is
  /// shown, or the Reminders agenda when it no longer exists or its
  /// vehicle is in the Trash.
  Future<void> _open(String reminderId) async {
    final controller =
        ref.read(reminderNotificationsControllerProvider.notifier);
    final router = ref.read(routerProvider);
    controller.clearTap();
    final reminder = await controller.reminderOf(reminderId);
    if (reminder == null) {
      router.go(AppRoutes.reminders);
      return;
    }
    final location = AppRoutes.reminder(reminder.vehicleId, reminder.id);
    // Already looking at it: nothing to open.
    if (router.state.matchedLocation == location) return;
    unawaited(router.push(location));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
