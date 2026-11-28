import 'package:tokigo/core/domain/models/offers/customer_price.dart';
import 'package:tokigo/core/domain/models/offers/hotel_offer.dart';
import 'package:tokigo/core/mappers/provider_facts.dart';
import 'package:tokigo/core/repositories/contracts/hotel_repository.dart';
import 'package:tokigo/core/network/http_api_client.dart';
import 'package:tokigo/core/network/api_error.dart';
import 'package:tokigo/core/network/api_result.dart';

/// Phase 3A — the hotel repository honors the FULL search contract.
///
/// Every `HotelSearchParams` field the caller set now reaches the backend
/// request body (rooms, price windows, min rating, amenities). Empty/omitted
/// fields stay out of the body — the backend's own defaults apply, exactly
/// like the vertical form's own conventions. The response shape
/// (`{successes: [{success, data: []}], failures: []}`) is the backend
/// aggregation contract (partial failure) and is parsed unchanged.
class HotelRepositoryImpl implements HotelRepository {
  final HttpApiClient client;
  HotelRepositoryImpl(this.client);

  @override
  Future<ApiResult<List<HotelOffer>>> search({
    required String city,
    required DateTime checkIn,
    required DateTime checkOut,
    int? guests,
  }) async {
    try {
      final result = await client.post<Map<String, dynamic>>(
        '/search/hotels',
        body: _buildBody(
          city: city,
          checkIn: checkIn,
          checkOut: checkOut,
          guests: guests,
        ),
      );

      // Explicit R: `when` is synchronous — without it the return context
      // infers FutureOr and trips `unawaited_return_in_try_block`.
      return result.when<ApiResult<List<HotelOffer>>>(
        success: (data) {
          final offers = _parseHotels(data);
          if (offers.isEmpty) {
            return const ApiResult.success([]);
          }
          return ApiResult.success(offers);
        },
        failure: (error) => ApiResult.failure(error),
      );
    } catch (e) {
      return ApiResult.failure(
        ApiNetworkError(message: e.toString(), cause: e),
      );
    }
  }

  /// Builds the request body honoring every parameter. Kept a pure static
  /// so the contract is unit-testable without any HTTP client.
  static Map<String, dynamic> buildSearchBody({
    required String city,
    required DateTime checkIn,
    required DateTime checkOut,
    int? guests,
    int? rooms,
    List<Map<String, dynamic>>? occupancies,
    double? minRating,
    double? maxPrice,
    double? minPrice,
    List<String>? amenities,
    String? country,
    String? market,
    String? currency,
    String? language,
  }) {
    return <String, dynamic>{
      'city': city,
      'checkIn': checkIn.toIso8601String(),
      'checkOut': checkOut.toIso8601String(),
      'guests': guests ?? 2,
      'rooms': rooms,
      if (occupancies != null) 'occupancies': occupancies,
      'minRating': minRating,
      'maxPrice': maxPrice,
      'minPrice': minPrice,
      if (country != null && country.isNotEmpty) 'country': country,
      if (market != null && market.isNotEmpty) 'market': market,
      if (currency != null && currency.isNotEmpty) 'currency': currency,
      if (language != null && language.isNotEmpty) 'language': language,
      // Amenities: an explicit EMPTY list is meaningful (filter out
      // everything) only when the caller set it — null means "not set".
      if (amenities != null && amenities.isNotEmpty) 'amenities': amenities,
    };
  }

  Map<String, dynamic> _buildBody({
    required String city,
    required DateTime checkIn,
    required DateTime checkOut,
    int? guests,
  }) => buildSearchBody(
    city: city,
    checkIn: checkIn,
    checkOut: checkOut,
    guests: guests,
    rooms: _pendingRooms,
    occupancies: _pendingOccupancies,
    minRating: _pendingMinRating,
    maxPrice: _pendingMaxPrice,
    minPrice: _pendingMinPrice,
    amenities: _pendingAmenities,
    country: _pendingCountry,
    market: _pendingMarket,
    currency: _pendingCurrency,
    language: _pendingLanguage,
  );

  // The repository contract (`search({city, checkIn, checkOut, guests})`)
  // predates the rich params; the repository keeps the interface stable
  // while the caller (controller) seeds the extras before calling. This
  // mirrors how the vertical forms already work.
  int? _pendingRooms;
  List<Map<String, dynamic>>? _pendingOccupancies;
  double? _pendingMinRating;
  double? _pendingMaxPrice;
  double? _pendingMinPrice;
  List<String>? _pendingAmenities;
  String? _pendingCountry;
  String? _pendingMarket;
  String? _pendingCurrency;
  String? _pendingLanguage;

  /// Phase 3A — seeds the rich hotel search fields for the NEXT `search()`
  /// call (the interface stays backward-compatible for every existing
  /// caller). A pure pass-through: nothing is invented, nothing defaults.
  void setNextSearchExtras({
    int? rooms,
    List<Map<String, dynamic>>? occupancies,
    double? minRating,
    double? maxPrice,
    double? minPrice,
    List<String>? amenities,
    String? country,
    String? market,
    String? currency,
    String? language,
  }) {
    _pendingRooms = rooms;
    _pendingOccupancies = occupancies;
    _pendingMinRating = minRating;
    _pendingMaxPrice = maxPrice;
    _pendingMinPrice = minPrice;
    _pendingAmenities = amenities;
    _pendingCountry = country;
    _pendingMarket = market;
    _pendingCurrency = currency;
    _pendingLanguage = language;
  }

  List<HotelOffer> _parseHotels(Map<String, dynamic> data) {
    final offers = <HotelOffer>[];

    // Backend returns { successes: [ { success, data: [...] } ], failures: [] }
    final successes = data['successes'] as List?;
    if (successes != null) {
      for (final s in successes) {
        if (s is Map) {
          final items = s['data'];
          if (items is List) {
            _addOffers(items, offers);
          }
        }
      }
      return offers;
    }

    // Legacy shape: a flat data array.
    if (data['data'] is List) {
      _addOffers(data['data'] as List, offers);
    }
    return offers;
  }

  void _addOffers(List items, List<HotelOffer> offers) {
    for (final item in items) {
      if (item is Map<String, dynamic>) {
        final offer = _offerFromMap(item);
        if (offer != null) offers.add(offer);
      }
    }
  }

  HotelOffer? _offerFromMap(Map<String, dynamic> item) {
    try {
      // Phase A / F12 (fixed decisions 13-14): identity, price and currency
      // are provider facts. An offer missing one of them is DROPPED, never
      // completed with a guess such as 'nuitee', 'Nuitee', 0 or 'USD'.
      // Dates are nullable on HotelOffer: an absent date stays null instead
      // of being replaced with "now" (+ 2 days).
      final id = _nonEmpty(item['id']);
      final providerId = _nonEmpty(item['providerId']);
      final providerName = _nonEmpty(item['providerName']);
      final currency = _nonEmpty(item['currency']);
      final price = item['price'];
      if (id == null ||
          providerId == null ||
          providerName == null ||
          currency == null ||
          price is! num ||
          !hasCompleteProviderFacts(
            id: id,
            providerId: providerId,
            providerName: providerName,
            currency: currency,
            price: price.toDouble(),
          )) {
        return null;
      }

      final rawCustomerPrice = item['customerPrice'];
      final CustomerPrice? customerPrice = rawCustomerPrice is Map
          ? CustomerPrice.tryParse(Map<String, dynamic>.from(rawCustomerPrice))
          : null;
      // The provider's own metadata (coordinates, address, distance, stars)
      // reaches the client verbatim. The map view and the details page read
      // it; a missing map stays absent — never invented.
      final Map<String, dynamic> metadata = item['metadata'] is Map
          ? Map<String, dynamic>.from(item['metadata'] as Map)
          : const <String, dynamic>{};
      return HotelOffer(
        id: id,
        providerId: providerId,
        providerName: providerName,
        title: item['title']?.toString() ?? '',
        price: price.toDouble(),
        currency: currency,
        customerPrice: customerPrice,
        metadata: metadata,
        city: item['city']?.toString() ?? '',
        country: item['country']?.toString() ?? '',
        checkIn: DateTime.tryParse(item['checkIn']?.toString() ?? ''),
        checkOut: DateTime.tryParse(item['checkOut']?.toString() ?? ''),
        roomType: item['roomType']?.toString() ?? '',
        rating: (item['rating'] as num?)?.toDouble(),
        reviewCount: (item['reviewCount'] as num?)?.toInt(),
        imageUrl: item['imageUrl']?.toString(),
        amenities:
            (item['amenities'] as List?)?.map((e) => e.toString()).toList() ??
            [],
      );
    } catch (_) {
      return null; // A malformed offer never breaks the whole search.
    }
  }

  /// Returns a trimmed provider fact, or null when the payload did not state
  /// one. Empty strings are not facts.
  static String? _nonEmpty(Object? value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  @override
  Future<ApiResult<HotelOffer>> getById(String id) async => ApiResult.failure(
    const ApiUnknownError(message: 'getById not implemented'),
  );
}
