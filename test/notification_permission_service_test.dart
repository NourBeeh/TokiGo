import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:tokigo/core/geo/notification_permission_service.dart';

void main() {
  group('NotificationAccess', () {
    test('distinguishes a retryable denial from a permanent denial', () {
      expect(
        NotificationAccess.fromStatus(PermissionStatus.denied),
        NotificationAccess.denied,
      );
      expect(
        NotificationAccess.fromStatus(PermissionStatus.permanentlyDenied),
        NotificationAccess.deniedForever,
      );
    });

    test('accepts provisional notification access', () {
      expect(
        NotificationAccess.fromStatus(PermissionStatus.provisional),
        NotificationAccess.granted,
      );
    });
  });

  group('NotificationPermissionService', () {
    test('check returns granted when status is granted', () async {
      final service = NotificationPermissionService(
        status: () => Future.value(PermissionStatus.granted),
        request: () => Future.value(PermissionStatus.granted),
        isSupported: () => true,
      );

      final access = await service.check();
      expect(access, NotificationAccess.granted);
    });

    test(
      'check returns deniedForever when status is permanentlyDenied',
      () async {
        final service = NotificationPermissionService(
          status: () => Future.value(PermissionStatus.permanentlyDenied),
          request: () => Future.value(PermissionStatus.granted),
          isSupported: () => true,
        );

        final access = await service.check();
        expect(access, NotificationAccess.deniedForever);
      },
    );

    test('request returns granted when status is granted', () async {
      final service = NotificationPermissionService(
        status: () => Future.value(PermissionStatus.granted),
        request: () => Future.value(PermissionStatus.granted),
        isSupported: () => true,
      );

      final access = await service.request();
      expect(access, NotificationAccess.granted);
    });

    test('request returns unavailable when not supported', () async {
      final service = NotificationPermissionService(
        status: () => Future.value(PermissionStatus.denied),
        request: () => Future.value(PermissionStatus.granted),
        isSupported: () => false,
      );

      final access = await service.request();
      expect(access, NotificationAccess.unavailable);
    });
  });
}
