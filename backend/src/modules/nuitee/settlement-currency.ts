/**
 * Phase A / F7 — the currency sent in the Nuitee RATES request.
 *
 * This is a PROVIDER-REQUEST convention, never the traveller's display
 * currency (market context stays in `common/market/market-context.ts`) and
 * never a claimed price fact: the offer's own currency is read verbatim from
 * the provider response in `nuitee.mapper.ts`.
 *
 * `NUITEE_CURRENCY` is the explicit source of truth. If it is absent or not
 * an ISO-4217 code the service keeps the legacy USD request convention but
 * reports it through `explicitlyConfigured: false` so the caller can log a
 * warning instead of failing silently.
 */

export const NUITEE_REQUEST_CURRENCY_FALLBACK = 'USD';

export interface SettlementCurrencyResolution {
  currency: string;
  explicitlyConfigured: boolean;
}

export function resolveNuiteeSettlementCurrency(
  configured?: string | null,
): SettlementCurrencyResolution {
  const value =
    typeof configured === 'string'
      ? configured.trim().toUpperCase()
      : '';
  if (/^[A-Z]{3}$/.test(value)) {
    return { currency: value, explicitlyConfigured: true };
  }
  return {
    currency: NUITEE_REQUEST_CURRENCY_FALLBACK,
    explicitlyConfigured: false,
  };
}
