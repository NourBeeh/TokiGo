import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tokigo/core/geo/notification_permission_service.dart';
import 'package:tokigo/core/geo/location_permission_service.dart';
import 'package:tokigo/core/geo/permission_prompt_sheets.dart';
import 'package:tokigo/core/geo/permission_providers.dart';
import 'package:tokigo/core/theme/app_radius.dart';
import 'package:tokigo/core/theme/app_spacing.dart';
import 'package:tokigo/core/theme/app_typography.dart';
import 'package:tokigo/core/theme/tokigo_colors.dart';
import 'package:tokigo/l10n/app_localizations.dart';

class NotificationPermissionCard extends ConsumerWidget {
  const NotificationPermissionCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permission = ref.watch(permissionStateProvider);
    final l10n = AppLocalizations.of(context)!;
    if (permission.locationAccess != LocationAccess.granted ||
        permission.notificationAccess == NotificationAccess.granted ||
        permission.notificationAccess == NotificationAccess.unavailable ||
        permission.notificationRequestShown) {
      return const SizedBox.shrink();
    }

    final tc = context.tokigoColors;
    final typography = Theme.of(context).brightness == Brightness.dark
        ? AppTypography.forDark()
        : AppTypography.forLight();

    return Semantics(
      container: true,
      label: l10n.notificationsPermissionTitle,
      child: Container(
        margin: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: tc.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: tc.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.notifications_outlined,
                  size: 20,
                  color: tc.textSecondary,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    l10n.notificationsPermissionTitle,
                    style: typography.body.copyWith(color: tc.textPrimary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.notificationsPermissionBody,
              style: typography.caption.copyWith(color: tc.textSecondary),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                TextButton(
                  onPressed: () {
                    ref
                        .read(permissionStateProvider.notifier)
                        .dismissExplainer();
                  },
                  child: Text(l10n.notificationsPermissionNotNow),
                ),
                const SizedBox(width: AppSpacing.xs),
                FilledButton(
                  onPressed: () =>
                      _request(context, ref, permission.notificationAccess),
                  child: Text(l10n.notificationsPermissionAllow),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _request(
    BuildContext context,
    WidgetRef ref,
    NotificationAccess access,
  ) async {
    final bool allow = await showNotificationPermissionPrompt(context);
    if (!allow || !context.mounted) return;

    final service = NotificationPermissionService(
      status: () => Permission.notification.status,
      request: () => Permission.notification.request(),
      isSupported: () => true,
    );
    if (access == NotificationAccess.deniedForever) {
      await service.openSettings();
      return;
    }
    await ref.read(permissionStateProvider.notifier).requestNotification();
  }
}
