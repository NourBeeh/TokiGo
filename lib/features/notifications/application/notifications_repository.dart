import 'package:tokigo/core/network/api_client.dart';
import 'package:tokigo/core/network/api_error.dart';
import 'package:tokigo/core/storage/secure_token_storage.dart';
import 'package:tokigo/features/notifications/domain/app_notification.dart';

class NotificationsRepository {
  const NotificationsRepository(this._client, this._tokenStorage);

  final ApiClient _client;
  final SecureTokenStorage _tokenStorage;

  Future<List<AppNotification>> list() async {
    final token = await _tokenStorage.getAccessToken();
    if (token == null || token.isEmpty) {
      throw StateError('Sign in is required to load notifications.');
    }

    final result = await _client.get<Map<String, dynamic>>(
      '/notifications',
      headers: <String, String>{'Authorization': 'Bearer $token'},
    );

    return result.when(
      success: _decodeFeed,
      failure: (ApiError error) =>
          throw StateError('Could not load notifications: ${error.message}'),
    );
  }

  List<AppNotification> _decodeFeed(Map<String, dynamic> response) {
    final rawFeed = response['data'];
    if (rawFeed is! List<dynamic>) {
      throw const FormatException(
        'Notifications response data must be a list.',
      );
    }

    return rawFeed
        .map((raw) {
          if (raw is! Map<String, dynamic>) {
            throw const FormatException(
              'Notification entries must be objects.',
            );
          }

          final id = raw['id'];
          final bookingId = raw['bookingId'];
          final type = raw['type'];
          final timestamp = raw['createdAt'];
          if (id is! String ||
              bookingId is! String ||
              type is! String ||
              timestamp is! String) {
            throw const FormatException(
              'Notification entry is missing required fields.',
            );
          }

          final kind = switch (type) {
            'booking_confirmed' => AppNotificationKind.bookingConfirmed,
            'booking_failed' => AppNotificationKind.bookingFailed,
            'booking_cancelled' => AppNotificationKind.bookingCancelled,
            'booking_expired' => AppNotificationKind.bookingExpired,
            'booking_pending' => AppNotificationKind.bookingPending,
            _ => throw FormatException('Unknown notification type: $type'),
          };
          final parsedTimestamp = DateTime.tryParse(timestamp);
          if (parsedTimestamp == null) {
            throw const FormatException('Notification timestamp is invalid.');
          }

          return AppNotification(
            id: id,
            bookingId: bookingId,
            kind: kind,
            timestamp: parsedTimestamp.toLocal(),
          );
        })
        .toList(growable: false);
  }
}
