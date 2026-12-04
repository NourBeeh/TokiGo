import 'package:tokigo/core/domain/models/home/home_item.dart';
import 'package:tokigo/core/domain/models/home/home_types.dart';
import 'package:tokigo/features/home/domain/promotional_stay.dart';

HomeItem promotionalStayToHomeItem(PromotionalStay stay) {
  return HomeItem(
    id: stay.hotelId,
    type: HomeCardType.hotel,
    title: stay.hotelName,
    subtitle: <String>[
      stay.city,
      stay.country,
    ].where((String part) => part.isNotEmpty).join(', '),
    imageUrl: stay.image,
    price: stay.promotionalMinimumPrice,
    currency: stay.currency,
    rating: stay.rating,
    reviewCount: stay.reviewCount,
    metadata: <String, dynamic>{
      'city': stay.city,
      'country': stay.country,
      'stars': stay.starClass,
      'latitude': stay.latitude,
      'longitude': stay.longitude,
      'promotional': true,
      'providerId': stay.provider,
      'locationConfidence': stay.locationConfidence,
      'searchedFromDate': stay.searchedFromDate,
      'searchedToDate': stay.searchedToDate,
      // Favourites retain the exact discovery record without fabricating a
      // bookable rate id or a HotelOffer.
      'promotionalStay': stay.toMap(),
    },
  );
}
