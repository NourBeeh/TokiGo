import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tokigo/core/network/http_api_client.dart';
import 'package:tokigo/core/storage/secure_token_storage_provider.dart';
import 'package:tokigo/features/notifications/application/push_notification_coordinator.dart';

final pushNotificationCoordinatorProvider =
    Provider<PushNotificationCoordinator>((ref) {
      final coordinator = PushNotificationCoordinator(
        apiClient: HttpApiClient(),
        tokenStorage: ref.watch(secureTokenStorageProvider),
      );
      ref.onDispose(coordinator.dispose);
      return coordinator;
    });
