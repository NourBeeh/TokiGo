import 'package:flutter_test/flutter_test.dart';

import 'package:tokigo/core/network/api_client.dart';
import 'package:tokigo/core/network/api_result.dart';
import 'package:tokigo/core/network/http_api_client.dart';
import 'package:tokigo/core/repositories/impl/car_repository_impl.dart';
import 'package:tokigo/features/search/presentation/widgets/offer_details/offer_details_summary.dart';

/// Phase A follow-up: the last places that minted provider data we never had
/// (`'USD'`, `'EGP'`, `0`, `DateTime.now()`) are gone. These tests pin the two
/// that are reachable without a widget tree:
///
/// * the car repository's unimplemented lookup, which used to answer a
///   fabricated offer (`providerId: 'p'`, `price: 0`, `currency: 'USD'`);
/// * the offer-details summary, which used to answer `USD` for an unknown
///   vertical.
class _NoopApiClient extends HttpApiClient {
  _NoopApiClient() : super(baseUrlOverride: 'https://example.invalid');

  @override
  Future<ApiResult<T>> post<T>(
    String path, {
    Object? body,
    Map<String, String>? headers,
    Duration? timeout,
    RequestToken? token,
  }) async => throw UnimplementedError('no HTTP in this test');
}

void main() {
  test('a car lookup that is not implemented fails instead of inventing an '
      'offer', () async {
    final CarRepositoryImpl repository = CarRepositoryImpl(_NoopApiClient());

    final ApiResult<dynamic> result = await repository.getById('car-1');

    expect(result.isFailure, isTrue);
    expect(result.valueOrNull, isNull);
  });

  test('an unknown vertical states no currency instead of USD', () {
    final OfferDetailsSummary summary = offerDetailsSummaryOf(Object());

    expect(summary.title, '');
    expect(summary.subtitle, '');
    expect(summary.imageUrl, isNull);
    expect(summary.price, 0);
    // The invented code was the whole problem: an empty currency keeps the
    // price unlabelled and the CTA on "Check availability".
    expect(summary.currency, '');
  });
}
