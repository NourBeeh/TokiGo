import 'package:flutter_test/flutter_test.dart';

import 'package:tokigo/core/domain/models/offers/customer_price.dart';
import 'package:tokigo/core/domain/models/offers/hotel_offer.dart';
import 'package:tokigo/core/domain/models/offers/base_offer.dart';
import 'package:tokigo/core/domain/models/search/hotel_search_params.dart';
import 'package:tokigo/core/network/api_client.dart';
import 'package:tokigo/core/network/api_result.dart';
import 'package:tokigo/core/network/http_api_client.dart';
import 'package:tokigo/core/repositories/impl/hotel_repository_impl.dart';
import 'package:tokigo/core/storage/offline_cache.dart';
import 'package:tokigo/core/storage/offline_cache_serializers.dart';
import 'package:tokigo/core/widgets/cards/card_price.dart';
import 'package:tokigo/features/search/application/controllers/hotel_search_controller.dart';

/// Contract-level fake: the live search path runs end to end (controller ->
/// repository -> parsed response) without any HTTP, provider key or network.
class _PayloadApiClient extends HttpApiClient {
  _PayloadApiClient(this.payload)
    : super(baseUrlOverride: 'https://example.invalid');

  final Map<String, dynamic> payload;

  @override
  Future<ApiResult<T>> post<T>(
    String path, {
    Object? body,
    Map<String, String>? headers,
    Duration? timeout,
    RequestToken? token,
  }) async => ApiResult.success(payload as T);
}

Map<String, dynamic> _envelope(Map<String, dynamic> offer) => <String, dynamic>{
  'successes': <dynamic>[
    <String, dynamic>{
      'success': true,
      'data': <dynamic>[offer],
    },
  ],
  'failures': <dynamic>[],
};

final HotelSearchParams _params = HotelSearchParams(
  destination: 'Cairo',
  checkIn: DateTime.utc(2027, 1, 10),
  checkOut: DateTime.utc(2027, 1, 12),
);

void main() {
  test('a provider offer with no dates keeps them unknown (F12)', () async {
    final repo = HotelRepositoryImpl(
      _PayloadApiClient(
        _envelope(<String, dynamic>{
          'id': 'rate-1',
          'providerId': 'nuitee',
          'providerName': 'Nuitee Connect',
          'title': 'Cairo Hotel',
          'price': 120,
          'currency': 'EUR',
        }),
      ),
    );

    final result = await repo.search(
      city: _params.destination,
      checkIn: _params.checkIn,
      checkOut: _params.checkOut,
      guests: _params.adults,
    );

    final offers = result.valueOrNull;
    expect(offers, isNotNull);
    expect(offers, hasLength(1));
    final offer = offers!.single;
    expect(offer.checkIn, isNull);
    expect(offer.checkOut, isNull);
    expect(offer.providerId, 'nuitee');
    expect(offer.providerName, 'Nuitee Connect');
    expect(offer.currency, 'EUR'); // verbatim, never a USD fallback
  });

  test(
    'an offer missing identity, price or currency is dropped (F12)',
    () async {
      for (final partial in <Map<String, dynamic>>[
        <String, dynamic>{
          'title': 'No identity',
          'price': 120,
          'currency': 'EUR',
        },
        <String, dynamic>{
          'id': 'rate-2',
          'providerId': 'nuitee',
          'providerName': 'Nuitee Connect',
          'currency': 'EUR',
        },
        <String, dynamic>{
          'id': 'rate-3',
          'providerId': 'nuitee',
          'providerName': 'Nuitee Connect',
          'price': 120,
        },
      ]) {
        final repo = HotelRepositoryImpl(_PayloadApiClient(_envelope(partial)));
        final result = await repo.search(
          city: _params.destination,
          checkIn: _params.checkIn,
          checkOut: _params.checkOut,
          guests: _params.adults,
        );
        expect(result.valueOrNull, isEmpty, reason: 'payload: $partial');
      }
    },
  );

  test(
    'the live search controller never publishes a fabricated offer',
    () async {
      final controller = HotelSearchController(
        HotelRepositoryImpl(
          _PayloadApiClient(
            _envelope(<String, dynamic>{
              'id': 'rate-4',
              'providerId': '',
              'providerName': 'Nuitee Connect',
              'price': 120,
              'currency': 'EUR',
            }),
          ),
        ),
        MemoryOfflineCache(),
      );

      await controller.search(_params);

      expect(controller.state.status, HotelSearchStatus.empty);
      expect(controller.state.results, isEmpty);
      expect(controller.state.fromCache, isFalse);
    },
  );

  test(
    'a valid offer still reaches the live search controller verbatim',
    () async {
      final controller = HotelSearchController(
        HotelRepositoryImpl(
          _PayloadApiClient(
            _envelope(<String, dynamic>{
              'id': 'rate-5',
              'providerId': 'nuitee',
              'providerName': 'Nuitee Connect',
              'title': 'Cairo Hotel',
              'price': 120,
              'currency': 'EUR',
            }),
          ),
        ),
        MemoryOfflineCache(),
      );

      await controller.search(_params);

      expect(controller.state.status, HotelSearchStatus.success);
      final offer = controller.state.results.single;
      expect(offer, isA<HotelOffer>());
      expect(offer.id, 'rate-5');
      expect(offer.checkIn, isNull);
      expect(offer.currency, 'EUR');
      expect(controller.state.fromCache, isFalse);
    },
  );

  test(
    'a zero, negative or non-numeric price is not a showable offer (F12)',
    () async {
      for (final Object badPrice in <Object>[
        0,
        -1,
        double.nan,
        double.infinity,
        '120',
      ]) {
        final repo = HotelRepositoryImpl(
          _PayloadApiClient(
            _envelope(<String, dynamic>{
              'id': 'rate-6',
              'providerId': 'nuitee',
              'providerName': 'Nuitee Connect',
              'price': badPrice,
              'currency': 'EUR',
            }),
          ),
        );
        final result = await repo.search(
          city: _params.destination,
          checkIn: _params.checkIn,
          checkOut: _params.checkOut,
          guests: _params.adults,
        );
        expect(result.valueOrNull, isEmpty, reason: 'price: $badPrice');
      }
    },
  );

  test('the offline cache applies the SAME rule as the live path', () {
    // A cached hotel row without a currency is dropped, exactly like the live
    // parser — the two paths used to disagree (cache kept `''` + price 0).
    expect(
      offerFromMap(<String, dynamic>{
        'type': 'hotel',
        'id': 'cached-1',
        'providerId': 'nuitee',
        'providerName': 'Nuitee Connect',
        'price': 120,
        'city': 'Cairo',
      }),
      isNull,
    );
    expect(
      offerFromMap(<String, dynamic>{
        'type': 'hotel',
        'id': 'cached-2',
        'providerId': 'nuitee',
        'providerName': 'Nuitee Connect',
        'price': 0,
        'currency': 'EUR',
        'city': 'Cairo',
      }),
      isNull,
    );
    final BaseOffer? kept = offerFromMap(<String, dynamic>{
      'type': 'hotel',
      'id': 'cached-3',
      'providerId': 'nuitee',
      'providerName': 'Nuitee Connect',
      'price': 120,
      'currency': 'EUR',
      'city': 'Cairo',
    });
    expect(kept, isA<HotelOffer>());
    expect(kept!.currency, 'EUR');
  });

  test('a customer quote never invents its currencies (F12)', () {
    expect(
      CustomerPrice.tryParse(<String, dynamic>{
        'providerAmount': 10,
        'customerAmount': 500,
      }),
      isNull,
    );
    final CustomerPrice? quote = CustomerPrice.tryParse(<String, dynamic>{
      'providerAmount': 10,
      'providerCurrency': 'EUR',
      'customerAmount': 500,
      'customerCurrency': 'EGP',
      'lines': <dynamic>[
        <String, dynamic>{
          'type': 'BASE',
          'label': 'Base',
          'amount': 10,
          'currency': 'EUR',
        },
        <String, dynamic>{'type': 'FEE', 'label': 'Fee', 'amount': 2},
      ],
    });
    expect(quote, isNotNull);
    expect(quote!.providerCurrency, 'EUR');
    expect(quote.lines, hasLength(1));
    expect(quote.lines.single.currency, 'EUR');
  });

  test('card formatting shows no invented currency code', () {
    expect(formatCardPrice(price: 120), '120');
    expect(formatCardPrice(price: 120, currency: 'EUR'), 'EUR 120');
    expect(formatCardPrice(price: 120, currency: ''), '120');
  });
}
