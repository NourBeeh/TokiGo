import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tokigo/core/geo/location_permission_providers.dart';
import 'package:tokigo/core/geo/location_permission_service.dart';
import 'package:tokigo/core/geo/notification_permission_service.dart';
import 'package:tokigo/core/geo/permission_prompt_sheets.dart';
import 'package:tokigo/core/geo/permission_providers.dart';
import 'package:tokigo/core/geo/city_providers.dart';
import 'package:tokigo/features/home/providers/home_providers.dart';

class UnifiedPermissionPrompt extends ConsumerStatefulWidget {
  const UnifiedPermissionPrompt({super.key});

  @override
  ConsumerState<UnifiedPermissionPrompt> createState() =>
      _UnifiedPermissionPromptState();
}

class _UnifiedPermissionPromptState
    extends ConsumerState<UnifiedPermissionPrompt> {
  bool _promptOpened = false;

  @override
  Widget build(BuildContext context) {
    final location = ref.watch(locationAccessProvider).asData?.value;
    final permission = ref.watch(permissionStateProvider);

    final bool shouldOpen =
        location != null &&
        permission.initialized &&
        !permission.locationExplainerDismissed &&
        permission.notificationAccess != NotificationAccess.granted &&
        !permission.notificationRequestShown &&
        (location != LocationAccess.granted ||
            permission.notificationAccess != NotificationAccess.granted) &&
        location != LocationAccess.unavailable &&
        !_promptOpened;

    if (shouldOpen) {
      _promptOpened = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _open(context);
      });
    }

    return const SizedBox.shrink();
  }

  Future<void> _open(BuildContext context) async {
    final allow = await showUnifiedPermissionPrompt(context);
    if (!context.mounted) return;

    if (!allow) {
      ref.read(permissionStateProvider.notifier).dismissExplainer();
      return;
    }

    await ref.read(permissionStateProvider.notifier).requestLocation();
    if (!mounted) return;

    final state = ref.read(permissionStateProvider);
    if (state.locationAccess == LocationAccess.granted) {
      ref.invalidate(locationAccessProvider);
      ref.read(geoRefreshProvider.notifier).state++;
      await ref.read(cityDetectionServiceProvider).detectIfNeeded(force: true);
      if (!mounted) return;
      await ref.read(nearbyStaysControllerProvider.notifier).refresh();
      await ref.read(permissionStateProvider.notifier).requestNotification();
    }
  }
}
