/// Phase A (fixed decisions 13/14) — identity, price and currency are PROVIDER
/// FACTS.
///
/// A payload that omits one of them cannot be shown or booked honestly, so
/// every parse path must DROP the offer instead of completing it with a guess
/// (`'nuitee'`, `'Nuitee'`, `'USD'`, `0`). Dates are different: they are
/// nullable on the models, so an absent date stays `null` and is never replaced
/// with "now".
///
/// This predicate exists in ONE place because the live hotel-search repository
/// and the shared `mapOffer` (offline cache, flight/car repositories) parse the
/// same payloads by different code paths. When the rule lived in only one of
/// them, a cached entry could still surface a hotel offer with an empty
/// currency and a zero price.
bool hasCompleteProviderFacts({
  required String id,
  required String providerId,
  required String providerName,
  required String currency,
  required double price,
}) =>
    id.trim().isNotEmpty &&
    providerId.trim().isNotEmpty &&
    providerName.trim().isNotEmpty &&
    currency.trim().isNotEmpty &&
    price.isFinite &&
    price > 0;
