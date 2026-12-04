import 'package:flutter_test/flutter_test.dart';

import 'package:tokigo/core/network/api_client.dart';
import 'package:tokigo/core/network/api_error.dart';
import 'package:tokigo/core/network/api_result.dart';
import 'package:tokigo/core/storage/offline_cache.dart';
import 'package:tokigo/core/storage/secure_token_storage.dart';
import 'package:tokigo/features/notifications/application/notifications_repository.dart';
import 'package:tokigo/features/notifications/domain/app_notification.dart';
import 'package:tokigo/features/notifications/providers/notifications_providers.dart';

class _FakeApiClient implements ApiClient {
  _FakeApiClient(this.response);

  final ApiResult<Map<String, dynamic>> response;
  Map<String, String>? capturedHeaders;

  @override
  String get baseUrl => 'http://test.local';

  @override
  Duration get defaultTimeout => const Duration(seconds: 5);

  @override
  Map<String, String> get defaultHeaders => const <String, String>{};

  @override
  Future<ApiResult<T>> get<T>(
    String path, {
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
    Duration? timeout,
    RequestToken? token,
  }) async {
    expect(path, '/notifications');
    capturedHeaders = headers;
    return response as ApiResult<T>;
  }

  @override
  Future<ApiResult<T>> post<T>(
    String path, {
    Object? body,
    Map<String, String>? headers,
    Duration? timeout,
    RequestToken? token,
  }) async => throw UnimplementedError();

  @override
  Future<ApiResult<T>> put<T>(
    String path, {
    Object? body,
    Map<String, String>? headers,
    Duration? timeout,
    RequestToken? token,
  }) async => throw UnimplementedError();

  @override
  Future<ApiResult<T>> patch<T>(
    String path, {
    Object? body,
    Map<String, String>? headers,
    Duration? timeout,
    RequestToken? token,
  }) async => throw UnimplementedError();

  @override
  Future<ApiResult<T>> delete<T>(
    String path, {
    Map<String, String>? headers,
    Duration? timeout,
    RequestToken? token,
  }) async => throw UnimplementedError();

  @override
  ApiResult<T> mapError<T>(Object error, {StackTrace? stackTrace}) =>
      ApiResult<T>.failure(ApiUnknownError(message: '$error'));
}

class _FakeNotificationsRepository implements NotificationsRepository {
  _FakeNotificationsRepository(this.feed);

  List<AppNotification> feed;

  @override
  Future<List<AppNotification>> list() async => feed;
}

void main() {
  test(
    'loads real booking notifications with the stored bearer token',
    () async {
      final storage = InMemorySecureTokenStorage();
      await storage.saveAccessToken('jwt-notifications');
      final client = _FakeApiClient(
        ApiResult<Map<String, dynamic>>.success(<String, dynamic>{
          'data': <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 'booking:bk-1:confirmed',
              'bookingId': 'bk-1',
              'type': 'booking_confirmed',
              'createdAt': '2026-12-03T10:00:00.000Z',
            },
          ],
        }),
      );
      final repository = NotificationsRepository(client, storage);

      final feed = await repository.list();

      expect(client.capturedHeaders, <String, String>{
        'Authorization': 'Bearer jwt-notifications',
      });
      expect(feed, hasLength(1));
      expect(feed.single.kind, AppNotificationKind.bookingConfirmed);
      expect(feed.single.bookingId, 'bk-1');
      expect(feed.single.timestamp.toUtc(), DateTime.utc(2026, 12, 3, 10));
    },
  );

  test(
    'persists read-through locally and leaves later booking updates unread',
    () async {
      final cache = MemoryOfflineCache();
      final repository = _FakeNotificationsRepository(<AppNotification>[
        AppNotification(
          id: 'booking:bk-1:confirmed',
          bookingId: 'bk-1',
          kind: AppNotificationKind.bookingConfirmed,
          timestamp: DateTime.utc(2026, 12, 3, 10),
        ),
      ]);
      final controller = NotificationsController(
        repository: repository,
        cache: cache,
        userId: 'user-1',
      );

      await controller.refresh();
      expect(controller.state.notifications.single.unread, isTrue);
      await controller.markAllRead();
      expect(controller.state.notifications.single.unread, isFalse);

      repository.feed = <AppNotification>[
        ...repository.feed,
        AppNotification(
          id: 'booking:bk-2:failed',
          bookingId: 'bk-2',
          kind: AppNotificationKind.bookingFailed,
          timestamp: DateTime.utc(2026, 12, 3, 11),
        ),
      ];
      await controller.refresh();

      expect(
        controller.state.notifications.map(
          (notification) => notification.unread,
        ),
        <bool>[false, true],
      );
    },
  );
}
