import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../core/auth/auth_provider.dart';
import '../core/geo/notification_permission_service.dart';
import '../core/geo/permission_providers.dart';
import '../l10n/app_localizations.dart';
import '../features/notifications/application/push_notification_providers.dart';
import 'config/app_config.dart';
import 'router/go_router_config.dart';
import '../shared/providers/locale_provider.dart';
import '../shared/providers/theme_provider.dart';

class TokiGoApp extends ConsumerWidget {
  const TokiGoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final permissionState = ref.watch(permissionStateProvider);
    final pushNotifications = ref.watch(pushNotificationCoordinatorProvider);

    ref.listen(authControllerProvider, (_, next) {
      unawaited(
        pushNotifications.updateSession(
          userId: next.user?.id,
          notificationsGranted:
              ref.read(permissionStateProvider).notificationAccess ==
              NotificationAccess.granted,
        ),
      );
    });
    ref.listen(permissionStateProvider, (_, next) {
      unawaited(
        pushNotifications.updateSession(
          userId: ref.read(authControllerProvider).user?.id,
          notificationsGranted:
              next.notificationAccess == NotificationAccess.granted,
        ),
      );
    });
    unawaited(
      pushNotifications.updateSession(
        userId: authState.user?.id,
        notificationsGranted:
            permissionState.notificationAccess == NotificationAccess.granted,
      ),
    );

    final router = ref.watch(goRouterProvider);
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      onGenerateTitle: (BuildContext context) {
        final AppLocalizations? l10n = AppLocalizations.of(context);
        return l10n?.appTitle ?? AppConfig.appName;
      },
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (BuildContext context, Widget? child) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: Theme.of(context).brightness == Brightness.dark
              ? AppTheme.systemOverlayDark
              : AppTheme.systemOverlay,
          child: ScrollConfiguration(
            behavior: const _SmoothScrollBehavior(),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      routerConfig: router,
    );
  }
}

class _SmoothScrollBehavior extends ScrollBehavior {
  const _SmoothScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(
        decelerationRate: ScrollDecelerationRate.fast,
        parent: RangeMaintainingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
      );

  @override
  Set<PointerDeviceKind> get dragDevices => <PointerDeviceKind>{
    ...super.dragDevices,
    PointerDeviceKind.mouse,
  };

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
