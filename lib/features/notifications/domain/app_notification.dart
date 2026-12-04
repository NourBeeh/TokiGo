/// One entry of the notifications feed.
///
/// The feed is DATA, not copy: each entry represents a real booking status.
/// Nothing is fabricated, and unsupported event types are rejected.
///
/// The timestamp is real as well: it decides which group header the entry
/// sits under ("Today" / "Earlier") and what the end-of-row time reads.
enum AppNotificationKind {
  generic,
  bookingConfirmed,
  bookingFailed,
  bookingCancelled,
  bookingExpired,
  bookingPending,
}

final class AppNotification {
  const AppNotification({
    required this.id,
    required this.timestamp,
    this.kind = AppNotificationKind.generic,
    this.bookingId,
    this.title = '',
    this.body = '',
    this.unread = true,
  });

  /// Stable identity of the event (the backend's own id).
  final String id;

  /// The event category, localized by the presentation layer.
  final AppNotificationKind kind;

  /// Booking this update belongs to, when applicable.
  final String? bookingId;

  /// Optional copy for locally supplied notifications.
  final String title;

  /// Optional detail for locally supplied notifications.
  final String body;

  /// When the event happened.
  final DateTime timestamp;

  /// Whether the entry still carries the unread marker.
  final bool unread;

  AppNotification copyWith({bool? unread}) => AppNotification(
    id: id,
    timestamp: timestamp,
    kind: kind,
    bookingId: bookingId,
    title: title,
    body: body,
    unread: unread ?? this.unread,
  );
}
