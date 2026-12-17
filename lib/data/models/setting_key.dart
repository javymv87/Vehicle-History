/// Where a setting belongs, which decides what an import does with it.
///
/// The whole `settings` table travels inside a backup package. Preferences
/// travel with the data; what describes this phone's link to Google Drive
/// must not, or an import would bring another device's account and last
/// common point.
enum SettingScope {
  /// Travels with the data: an import brings the package's value.
  shared,

  /// Belongs to this phone: an import keeps the phone's value.
  device,

  /// The last common point with the Drive copy: an import clears it, since
  /// the local data are no longer those of that point. A Drive download
  /// records the new point once the import has succeeded.
  syncPoint,
}

/// A key of the `settings` table.
///
/// Stored through its explicit [code], never through `Enum.name` or the
/// index, so renaming a Dart value cannot change what is on disk.
enum SettingKey {
  /// When the last backup package was exported successfully: an instant as
  /// ISO-8601 UTC text, absent until the first export.
  lastExportAt('last_export_at'),

  /// The interface language: an `AppLanguage` code (`system`, `it`, `es`,
  /// `en`); absent means `system`.
  language('language'),

  /// The light / dark mode: an `AppThemeMode` code (`system`, `light`,
  /// `dark`); absent means `system`.
  theme('theme'),

  /// The unit of distance: a `DistanceUnit` code (`km`, `mi`); absent means
  /// `km`. Like [language] and [theme], a preference that travels with the
  /// data (`Docs/06_settings_and_i18n.md`, "Unidades").
  unitDistance('unit_distance'),

  /// The unit of volume: a `VolumeUnit` code (`l`, `gal_us`, `gal_uk`);
  /// absent means `l`.
  unitVolume('unit_volume'),

  /// The unit of temperature: a `TemperatureUnit` code (`c`, `f`); absent
  /// means `c`.
  unitTemperature('unit_temperature'),

  /// The unit of pressure: a `PressureUnit` code (`bar`, `psi`); absent
  /// means `bar`.
  unitPressure('unit_pressure'),

  /// The unit of fuel consumption: a `ConsumptionUnit` code (`l_100km`,
  /// `km_l`, `mpg_us`, `mpg_uk`); absent means `l_100km`.
  unitConsumption('unit_consumption'),

  /// How many days before a due date a reminder starts warning: a
  /// non-negative whole number; absent means 30 (`ReminderLead`). Shared
  /// like the units: it travels with the data (`Docs/08_recordatorios.md`).
  reminderLeadDays('reminder_lead_days'),

  /// How many km before a due km a reminder starts warning, in km (SI) as
  /// plain text; absent means 1000.
  reminderLeadKm('reminder_lead_km'),

  /// The email of the Google account the Drive copy is linked to; absent
  /// when no account is linked. Not a secret: tokens never go into this
  /// table.
  driveAccount('drive_account', SettingScope.device),

  /// How [driveAccount] was linked: a `DriveAuthMode` code (`system`,
  /// `manual`); absent means `system`. Mode 2's refresh token is in the
  /// secure storage, never here.
  driveAuthMode('drive_auth_mode', SettingScope.device),

  /// A random UUID naming this phone in the Drive copies it uploads, made
  /// on first use.
  driveDeviceId('drive_device_id', SettingScope.device),

  /// Whether the automatic Drive copy may use a metered network (mobile
  /// data): `true` or `false`; absent means `false`.
  driveMobileData('drive_mobile_data', SettingScope.device),

  /// Whether the app schedules the reminder notifications: `true` or
  /// `false`; absent or unknown means `true`. Belongs to this phone, like
  /// [driveMobileData]: an import keeps the phone's value
  /// (`Docs/08_recordatorios.md`, "Notificaciones").
  notificationsEnabled('notifications_enabled', SettingScope.device),

  /// The time of day of the reminder notifications: `HH:mm` on a 24-hour
  /// clock (`NotificationTime`); absent or unknown means `09:00`.
  notificationTime('notification_time', SettingScope.device),

  /// Whether the notification permission was already asked on this phone
  /// (`true`; absent means not yet): it is asked once.
  notificationPermissionAsked(
    'notification_permission_asked',
    SettingScope.device,
  ),

  /// The local version stamp (`BackupDao.lastModifiedAt`, ISO-8601 UTC, or
  /// `none` for an empty database) at the last common point; absent when
  /// there is none.
  driveSyncLocalStamp('drive_sync_local_stamp', SettingScope.syncPoint),

  /// The `upload_id` of the Drive copy at the last common point.
  driveSyncUploadId('drive_sync_upload_id', SettingScope.syncPoint),

  /// The account of the last common point, so a point recorded with
  /// another account never counts.
  driveSyncAccount('drive_sync_account', SettingScope.syncPoint),

  /// When the last common point was reached (ISO-8601 UTC).
  driveSyncAt('drive_sync_at', SettingScope.syncPoint),

  /// How it was reached: `upload` or `download`.
  driveSyncDirection('drive_sync_direction', SettingScope.syncPoint);

  const SettingKey(this.code, [this.scope = SettingScope.shared]);

  /// Text stored in `settings.key`.
  final String code;

  /// What an import does with this key.
  final SettingScope scope;

  /// The five unit keys, in the order of `UnitPreferences`.
  static const List<SettingKey> unitKeys = [
    unitDistance,
    unitVolume,
    unitTemperature,
    unitPressure,
    unitConsumption,
  ];

  /// The three notification keys, read together as `NotificationSettings`.
  static const List<SettingKey> notificationKeys = [
    notificationsEnabled,
    notificationTime,
    notificationPermissionAsked,
  ];
}
