import 'package:flutter/foundation.dart';

/// Customer-facing display price attached to every offer by the backend
/// pricing engine (spec point 5/O.6): the provider amount stays untouched
/// next to the converted customer total plus the FX snapshot used.
@immutable
class CustomerPrice {
  const CustomerPrice({
    required this.providerAmount,
    required this.providerCurrency,
    required this.customerAmount,
    required this.customerCurrency,
    required this.pricingVersion,
    required this.expiresAt,
    this.fxSource,
    this.fxRate,
    this.lines = const <PriceLine>[],
  });

  /// Returns `null` when the payload is not a complete quote: both amounts
  /// must be finite numbers and both currencies must be stated.
  ///
  /// Phase A (fixed decisions 13/14): every field here is a BACKEND FACT, so a
  /// missing currency or amount is `unknown`, never `'USD'` / `'EGP'` / `0`.
  static CustomerPrice? tryParse(Map<String, dynamic> j) {
    final dynamic rawProviderAmount = j['providerAmount'];
    final dynamic rawCustomerAmount = j['customerAmount'];
    final String providerCurrency =
        j['providerCurrency']?.toString().trim() ?? '';
    final String customerCurrency =
        j['customerCurrency']?.toString().trim() ?? '';
    if (rawProviderAmount is! num ||
        rawCustomerAmount is! num ||
        !rawProviderAmount.isFinite ||
        !rawCustomerAmount.isFinite ||
        providerCurrency.isEmpty ||
        customerCurrency.isEmpty) {
      return null;
    }
    final rawLines = j['lines'];
    final lines = rawLines is List
        ? rawLines
              .whereType<Map>()
              .map((l) => PriceLine.tryParse(Map<String, dynamic>.from(l)))
              .whereType<PriceLine>()
              .toList(growable: false)
        : const <PriceLine>[];
    return CustomerPrice(
      providerAmount: rawProviderAmount.toDouble(),
      providerCurrency: providerCurrency,
      customerAmount: rawCustomerAmount.toDouble(),
      customerCurrency: customerCurrency,
      pricingVersion: j['pricingVersion']?.toString() ?? '',
      expiresAt: j['expiresAt']?.toString() ?? '',
      fxSource: j['fx']?['source']?.toString(),
      fxRate: (j['fx']?['rate'] as num?)?.toDouble(),
      lines: lines,
    );
  }

  final double providerAmount;
  final String providerCurrency;
  final double customerAmount;
  final String customerCurrency;
  final String pricingVersion;
  final String expiresAt;
  final String? fxSource;
  final double? fxRate;
  final List<PriceLine> lines;

  /// Round-trips through [CustomerPrice.tryParse] (offline cache).
  Map<String, dynamic> toJson() => <String, dynamic>{
    'providerAmount': providerAmount,
    'providerCurrency': providerCurrency,
    'customerAmount': customerAmount,
    'customerCurrency': customerCurrency,
    'pricingVersion': pricingVersion,
    'expiresAt': expiresAt,
    if (fxSource != null || fxRate != null)
      'fx': <String, dynamic>{
        if (fxSource != null) 'source': fxSource,
        if (fxRate != null) 'rate': fxRate,
      },
    'lines': lines
        .map(
          (l) => <String, dynamic>{
            'type': l.type,
            'label': l.label,
            'amount': l.amount,
            'currency': l.currency,
          },
        )
        .toList(growable: false),
  };
}

/// One breakdown line of the customer quote (BASE/MARKUP/PAYMENT_FEE/...).
///
/// A line without its own currency or amount is dropped by
/// [PriceLine.tryParse]: relabelling it `EGP` would misstate the breakdown
/// the traveller is about to pay.
@immutable
class PriceLine {
  const PriceLine({
    required this.type,
    required this.label,
    required this.amount,
    required this.currency,
  });

  static PriceLine? tryParse(Map<String, dynamic> j) {
    final dynamic rawAmount = j['amount'];
    final String currency = j['currency']?.toString().trim() ?? '';
    if (rawAmount is! num || !rawAmount.isFinite || currency.isEmpty) {
      return null;
    }
    return PriceLine(
      type: j['type']?.toString() ?? '',
      label: j['label']?.toString() ?? '',
      amount: rawAmount.toDouble(),
      currency: currency,
    );
  }

  final String type;
  final String label;
  final double amount;
  final String currency;
}
