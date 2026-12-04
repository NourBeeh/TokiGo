import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tokigo/core/storage/offline_cache.dart';
import 'package:tokigo/core/storage/offline_cache_providers.dart';
import 'package:tokigo/features/home/domain/promotional_stay.dart';

/// Device-persisted favourites for discovery cards that are not bookable offers.
///
/// These stay separate from HotelOffer so a promotional price is never turned
/// into a fake rate or booking offer. Both lists are shown in the Profile
/// wishlist.
class PromotionalWishlistController
    extends StateNotifier<List<PromotionalStay>> {
  PromotionalWishlistController(this._cache)
    : super(const <PromotionalStay>[]) {
    _restore();
  }

  static const String cacheKey = 'wishlist:promotional_stays';

  final OfflineCache _cache;

  Future<void> _restore() async {
    final stored = await _cache.read(cacheKey);
    final raw = stored?['stays'];
    if (raw is! List) return;
    final restored = <PromotionalStay>[];
    for (final value in raw) {
      if (value is! Map) continue;
      final stay = PromotionalStay.tryParse(
        Map<String, dynamic>.from(
          value.map((key, item) => MapEntry(key.toString(), item)),
        ),
      );
      if (stay != null) restored.add(stay);
    }
    if (mounted) state = restored;
  }

  bool isSaved(String hotelId) => state.any((stay) => stay.hotelId == hotelId);

  void setSaved(PromotionalStay stay, bool saved) {
    final next = List<PromotionalStay>.from(state);
    final index = next.indexWhere((item) => item.hotelId == stay.hotelId);
    if (saved && index < 0) {
      next.insert(0, stay);
    } else if (!saved && index >= 0) {
      next.removeAt(index);
    } else {
      return;
    }
    state = next;
    _persist(next);
  }

  void remove(PromotionalStay stay) => setSaved(stay, false);

  Future<void> _persist(List<PromotionalStay> stays) async {
    await _cache.write(cacheKey, <String, dynamic>{
      'stays': stays.map((stay) => stay.toMap()).toList(growable: false),
    });
  }
}

final promotionalWishlistProvider =
    StateNotifierProvider<PromotionalWishlistController, List<PromotionalStay>>(
      (ref) => PromotionalWishlistController(ref.watch(offlineCacheProvider)),
    );
