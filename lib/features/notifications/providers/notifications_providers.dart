import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tokigo/core/auth/auth_provider.dart';
import 'package:tokigo/core/network/http_api_client.dart';
import 'package:tokigo/core/storage/offline_cache.dart';
import 'package:tokigo/core/storage/offline_cache_providers.dart';
import 'package:tokigo/core/storage/secure_token_storage_provider.dart';
import 'package:tokigo/features/notifications/application/notifications_repository.dart';
import 'package:tokigo/features/notifications/domain/app_notification.dart';

@immutable
class NotificationsState {
  const NotificationsState({
    this.notifications = const <AppNotification>[],
    this.isLoading = false,
    this.hasLoaded = false,
    this.error,
  });

  final List<AppNotification> notifications;
  final bool isLoading;
  final bool hasLoaded;
  final Object? error;

  NotificationsState copyWith({
    List<AppNotification>? notifications,
    bool? isLoading,
    bool? hasLoaded,
    Object? error,
    bool clearError = false,
  }) {
    return NotificationsState(
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class NotificationsController extends StateNotifier<NotificationsState> {
  NotificationsController({
    required NotificationsRepository repository,
    required OfflineCache cache,
    required String? userId,
    List<AppNotification>? initialFeed,
  }) : _repository = repository,
       _cache = cache,
       _userId = userId,
       super(
         NotificationsState(
           notifications: initialFeed ?? const <AppNotification>[],
           hasLoaded: initialFeed != null,
         ),
       );

  static const String _readThroughPrefix = 'notifications:last-read:';

  final NotificationsRepository _repository;
  final OfflineCache _cache;
  final String? _userId;
  Future<void>? _refreshInFlight;

  String get _readThroughKey => '$_readThroughPrefix$_userId';

  NotificationsState get currentState => state;

  Future<void> refresh() {
    return _refreshInFlight ??= _performRefresh().whenComplete(() {
      _refreshInFlight = null;
    });
  }

  Future<void> _performRefresh() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      if (_userId == null || _userId.isEmpty) {
        state = state.copyWith(
          notifications: const <AppNotification>[],
          isLoading: false,
          hasLoaded: true,
        );
        return;
      }

      final feed = await _repository.list();
      final saved = await _cache.read(_readThroughKey);
      final lastReadAt = DateTime.tryParse(
        saved?['timestamp'] as String? ?? '',
      );
      final notifications = feed
          .map(
            (notification) => notification.copyWith(
              unread:
                  lastReadAt == null ||
                  notification.timestamp.isAfter(lastReadAt),
            ),
          )
          .toList(growable: false);

      state = NotificationsState(notifications: notifications, hasLoaded: true);
    } catch (error) {
      state = state.copyWith(isLoading: false, hasLoaded: true, error: error);
    }
  }

  Future<void> markAllRead() async {
    if (_userId == null || state.notifications.isEmpty) return;
    final latest = state.notifications
        .map((notification) => notification.timestamp)
        .reduce((a, b) => a.isAfter(b) ? a : b);

    try {
      await _cache.write(_readThroughKey, <String, dynamic>{
        'timestamp': latest.toUtc().toIso8601String(),
      });
      state = state.copyWith(
        notifications: state.notifications
            .map((notification) => notification.copyWith(unread: false))
            .toList(growable: false),
        clearError: true,
      );
    } catch (error) {
      state = state.copyWith(error: error);
    }
  }
}

final notificationsRepositoryProvider = Provider<NotificationsRepository>((
  ref,
) {
  return NotificationsRepository(
    HttpApiClient(),
    ref.watch(secureTokenStorageProvider),
  );
});

final notificationsProvider =
    StateNotifierProvider<NotificationsController, NotificationsState>((ref) {
      final user = ref.watch(authUserProvider);
      return NotificationsController(
        repository: ref.watch(notificationsRepositoryProvider),
        cache: ref.watch(offlineCacheProvider),
        userId: user?.id,
      );
    });

final unreadNotificationCountProvider = Provider<int>((ref) {
  return ref
      .watch(notificationsProvider)
      .notifications
      .where((notification) => notification.unread)
      .length;
});
