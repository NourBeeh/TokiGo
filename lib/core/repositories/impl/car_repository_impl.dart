import 'package:tokigo/core/domain/models/offers/car_offer.dart';
import 'package:tokigo/core/repositories/contracts/car_repository.dart';
import 'package:tokigo/core/network/api_error.dart';
import 'package:tokigo/core/network/http_api_client.dart';
import 'package:tokigo/core/network/api_result.dart';

class CarRepositoryImpl implements CarRepository {
  final HttpApiClient client;
  CarRepositoryImpl(this.client);
  @override
  Future<ApiResult<List<CarOffer>>> search({
    required String pickupLocation,
    required DateTime pickupTime,
    required DateTime dropoffTime,
  }) async {
    return const ApiResult.success([]);
  }

  /// Phase A: this stub used to answer a fabricated car offer
  /// (`providerId: 'p'`, `price: 0`, `currency: 'USD'`, `DateTime.now()`),
  /// which is exactly the invented provider data the rule forbids. A lookup
  /// that is not implemented now says so.
  @override
  Future<ApiResult<CarOffer>> getById(String id) async => ApiResult.failure(
    const ApiUnknownError(message: 'getById not implemented'),
  );
}
