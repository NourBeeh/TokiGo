import 'package:flutter_test/flutter_test.dart';

import 'package:tokigo/core/storage/offline_cache.dart';
import 'package:tokigo/features/profile/application/profile_edit_controller.dart';

void main() {
  test('extended profile cache is scoped to the current account', () async {
    final controller = ProfileEditController(MemoryOfflineCache());
    const data = <String, dynamic>{'first': 'Mina', 'phone': '+201000000000'};

    await controller.saveExtended('user-1', data);

    expect(await controller.restoreExtended('user-1'), data);
    expect(await controller.restoreExtended('user-2'), isNull);
  });
}
