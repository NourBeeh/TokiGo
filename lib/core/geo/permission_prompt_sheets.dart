import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tokigo/core/theme/app_radius.dart';
import 'package:tokigo/core/theme/app_spacing.dart';
import 'package:tokigo/core/theme/app_typography.dart';
import 'package:tokigo/core/theme/tokigo_colors.dart';
import 'package:tokigo/core/ui/app_button.dart';
import 'package:tokigo/l10n/app_localizations.dart';

Future<bool> showLocationPermissionPrompt(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final bool? allow = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.tokigoColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadiusDirectional.vertical(
        top: Radius.circular(AppRadius.xl),
      ),
    ),
    builder: (sheetContext) => _PermissionPromptSheet(
      icon: Icons.near_me_rounded,
      title: l10n.locationPromptTitle,
      body: l10n.locationPromptBody,
      allowLabel: l10n.locationPromptAllow,
      notNowLabel: l10n.locationPromptNotNow,
    ),
  );
  return allow ?? false;
}

Future<bool> showNotificationPermissionPrompt(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final bool? allow = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.tokigoColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadiusDirectional.vertical(
        top: Radius.circular(AppRadius.xl),
      ),
    ),
    builder: (sheetContext) => _PermissionPromptSheet(
      icon: Icons.notifications_rounded,
      title: l10n.notificationsPermissionTitle,
      body: l10n.notificationsPermissionBody,
      allowLabel: l10n.notificationsPermissionAllow,
      notNowLabel: l10n.notificationsPermissionNotNow,
    ),
  );
  return allow ?? false;
}

Future<bool> showUnifiedPermissionPrompt(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final bool? allow = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.tokigoColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadiusDirectional.vertical(
        top: Radius.circular(AppRadius.xl),
      ),
    ),
    builder: (sheetContext) => _PermissionPromptSheet(
      icon: Icons.tune_rounded,
      title: l10n.unifiedPermissionTitle,
      body: l10n.unifiedPermissionBody,
      allowLabel: l10n.unifiedPermissionAllow,
      notNowLabel: l10n.notificationsPermissionNotNow,
    ),
  );
  return allow ?? false;
}

class _PermissionPromptSheet extends ConsumerWidget {
  const _PermissionPromptSheet({
    required this.icon,
    required this.title,
    required this.body,
    required this.allowLabel,
    required this.notNowLabel,
  });

  final IconData icon;
  final String title;
  final String body;
  final String allowLabel;
  final String notNowLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tc = context.tokigoColors;
    final typography = Theme.of(context).brightness == Brightness.dark
        ? AppTypography.forDark()
        : AppTypography.forLight();

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: tc.hairlineStrong,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tc.surfaceTertiary,
                ),
                child: Icon(icon, size: 30, color: tc.textPrimary),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: typography.title.copyWith(color: tc.textPrimary),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              body,
              textAlign: TextAlign.center,
              style: typography.body.copyWith(color: tc.textSecondary),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: allowLabel,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: AppSpacing.minimumTapTarget,
              child: AppButton(
                label: notNowLabel,
                type: AppButtonType.ghost,
                size: AppButtonSize.sm,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
