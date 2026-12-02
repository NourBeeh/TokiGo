import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tokigo/core/storage/offline_cache.dart';
import 'package:tokigo/core/storage/offline_cache_providers.dart';

class ProfileEditController {
  const ProfileEditController(this._cache);

  final OfflineCache _cache;

  Future<Map<String, dynamic>?> restoreExtended(String userId) =>
      _cache.read(_cacheKey(userId));

  Future<void> saveExtended(
    String userId,
    Map<String, dynamic> data,
  ) => _cache.write(_cacheKey(userId), data);

  static String _cacheKey(String userId) => 'profile:extended:$userId';
}

final profileEditControllerProvider = Provider<ProfileEditController>((ref) {
  return ProfileEditController(ref.watch(offlineCacheProvider));
});
