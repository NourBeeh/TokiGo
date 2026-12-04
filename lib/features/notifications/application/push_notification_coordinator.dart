import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:tokigo/core/network/api_client.dart';
import 'package:tokigo/core/network/api_error.dart';
import 'package:tokigo/core/network/api_result.dart';
import 'package:tokigo/core/auth/token_session.dart';
import 'package:tokigo/core/storage/secure_token_storage.dart';

class PushNotificationCoordinator {
  PushNotificationCoordinator({
    required ApiClient apiClient,
    required SecureTokenStorage tokenStorage,
    FirebaseMessaging? messaging,
  }) : _apiClient = apiClient,
       _tokenSession = TokenSession(
         apiClient: apiClient,
         storage: tokenStorage,
       ),
       _messaging =
           messaging ??
           (Firebase.apps.isEmpty ? null : FirebaseMessaging.instance) {
    final service = _messaging;
    if (service != null) {
      _localNotificationsReady = _initializeLocalNotifications();
      _tokenRefreshSubscription = service.onTokenRefresh.listen(
        (token) => unawaited(_registerToken(token)),
        onError: (Object error, StackTrace stackTrace) {
          debugPrint('TokiGo: FCM token refresh failed: $error');
        },
      );
      _foregroundMessageSubscription = FirebaseMessaging.onMessage.listen(
        (message) => unawaited(_showForegroundNotification(message)),
        onError: (Object error, StackTrace stackTrace) {
          debugPrint('TokiGo: Foreground push handling failed: $error');
        },
      );
    } else {
      _localNotificationsReady = Future<void>.value();
    }
  }

  final ApiClient _apiClient;
  final TokenSession _tokenSession;
  final FirebaseMessaging? _messaging;
  StreamSubscription<String>? _tokenRefreshSubscription;
  StreamSubscription<RemoteMessage>? _foregroundMessageSubscription;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  late final Future<void> _localNotificationsReady;
  String? _activeUserId;
  String? _registeredUserId;
  String? _registeredToken;
  bool _notificationsGranted = false;
  bool _disposed = false;
  Future<void>? _syncInFlight;

  Future<void> updateSession({
    required String? userId,
    required bool notificationsGranted,
  }) async {
    if (_activeUserId == userId &&
        _notificationsGranted == notificationsGranted) {
      return;
    }

    final previousUserId = _activeUserId;
    _activeUserId = userId;
    _notificationsGranted = notificationsGranted;

    if (userId == null || !notificationsGranted) {
      if (previousUserId != null || _registeredToken != null) {
        await _unregisterCurrentDevice();
      }
      return;
    }

    await _syncCurrentToken();
  }

  Future<void> unregisterBeforeLogout() async {
    await _unregisterCurrentDevice();
    _activeUserId = null;
  }

  Future<void> _syncCurrentToken() {
    final pending = _syncInFlight;
    if (pending != null) return pending;
    final future = _syncCurrentTokenImpl();
    _syncInFlight = future;
    return future.whenComplete(() {
      if (identical(_syncInFlight, future)) _syncInFlight = null;
    });
  }

  Future<void> _syncCurrentTokenImpl() async {
    final messaging = _messaging;
    final userId = _activeUserId;
    final platform = _platformName();
    if (messaging == null || userId == null || platform == null || _disposed) {
      return;
    }

    try {
      final token = await messaging.getToken();
      if (token == null || token.isEmpty) {
        debugPrint('TokiGo: Firebase did not return a device token.');
        return;
      }
      await _registerToken(token);
    } on FirebaseException catch (error) {
      debugPrint(
        'TokiGo: Could not obtain the Firebase device token: ${error.code}',
      );
    } on PlatformException catch (error) {
      debugPrint(
        'TokiGo: Could not obtain the Firebase device token: ${error.code}',
      );
    }
  }

  Future<void> _registerToken(String token) async {
    final userId = _activeUserId;
    final platform = _platformName();
    if (userId == null ||
        !_notificationsGranted ||
        platform == null ||
        _disposed ||
        (_registeredUserId == userId && _registeredToken == token)) {
      return;
    }

    final result = await _authenticatedPost(
      '/notifications/devices',
      <String, dynamic>{
        'token': token,
        'platform': platform,
        'locale': _localeName(),
      },
    );
    if (result.isFailure) {
      debugPrint(
        'TokiGo: Device notification registration failed: '
        '${result.errorOrNull}',
      );
      return;
    }

    _registeredUserId = userId;
    _registeredToken = token;
  }

  Future<void> _initializeLocalNotifications() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

    try {
      await _localNotifications.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      await _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              'booking_updates',
              'Booking updates',
              description: 'Updates about your TokiGo bookings.',
              importance: Importance.high,
            ),
          );
    } catch (error) {
      debugPrint(
        'TokiGo: Could not initialize foreground notifications: $error',
      );
    }
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    final notification = message.notification;
    if (notification == null) return;

    await _localNotificationsReady;
    try {
      await _localNotifications.show(
        id: message.hashCode,
        title: notification.title,
        body: notification.body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'booking_updates',
            'Booking updates',
            channelDescription: 'Updates about your TokiGo bookings.',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        payload: message.data['bookingId'],
      );
    } catch (error) {
      debugPrint('TokiGo: Could not display a foreground notification: $error');
    }
  }

  Future<void> _unregisterCurrentDevice() async {
    final messaging = _messaging;
    if (messaging == null) return;

    try {
      final token = _registeredToken ?? await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        final result = await _authenticatedPost(
          '/notifications/devices/unregister',
          <String, dynamic>{'token': token},
        );
        if (result.isFailure) {
          debugPrint(
            'TokiGo: Device notification removal failed: '
            '${result.errorOrNull}',
          );
        }
      }
    } on FirebaseException catch (error) {
      debugPrint(
        'TokiGo: Could not read the Firebase device token: ${error.code}',
      );
    } on PlatformException catch (error) {
      debugPrint(
        'TokiGo: Could not read the Firebase device token: ${error.code}',
      );
    } finally {
      _registeredToken = null;
      _registeredUserId = null;
      try {
        await messaging.deleteToken();
      } on FirebaseException catch (error) {
        debugPrint(
          'TokiGo: Could not remove the Firebase device token: ${error.code}',
        );
      } on PlatformException catch (error) {
        debugPrint(
          'TokiGo: Could not remove the Firebase device token: ${error.code}',
        );
      }
    }
  }

  Future<ApiResult<Map<String, dynamic>>> _authenticatedPost(
    String path,
    Map<String, dynamic> body,
  ) async {
    var headers = await _tokenSession.authHeaders();
    if (headers == null) {
      return const ApiResult<Map<String, dynamic>>.failure(
        ApiUnauthorizedError(message: 'Sign in is required.'),
      );
    }

    var result = await _apiClient.post<Map<String, dynamic>>(
      path,
      headers: headers,
      body: body,
    );
    if (result.errorOrNull is! ApiUnauthorizedError) return result;

    final refresh = await _tokenSession.refresh();
    if (!refresh.isSuccess) return result;
    headers = await _tokenSession.authHeaders();
    if (headers == null) return result;

    result = await _apiClient.post<Map<String, dynamic>>(
      path,
      headers: headers,
      body: body,
    );
    return result;
  }

  String? _platformName() {
    if (kIsWeb) return null;
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      _ => null,
    };
  }

  String _localeName() =>
      PlatformDispatcher.instance.locale.languageCode.toLowerCase() == 'ar'
      ? 'ar'
      : 'en';

  Future<void> dispose() async {
    _disposed = true;
    await _tokenRefreshSubscription?.cancel();
    await _foregroundMessageSubscription?.cancel();
  }
}
