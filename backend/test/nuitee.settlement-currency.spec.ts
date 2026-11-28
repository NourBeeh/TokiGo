import {
  NUITEE_REQUEST_CURRENCY_FALLBACK,
  resolveNuiteeSettlementCurrency,
} from '../src/modules/nuitee/settlement-currency';

/**
 * Phase A / F7 contract test (offline): the Nuitee RATES request currency is
 * explicit configuration, never a guessed provider fact or a display-currency
 * value borrowed from MarketContext.
 */
describe('Nuitee settlement currency (F7)', () => {
  it('uses a configured ISO-4217 code verbatim (normalised)', () => {
    expect(resolveNuiteeSettlementCurrency('eur')).toEqual({
      currency: 'EUR',
      explicitlyConfigured: true,
    });
    expect(resolveNuiteeSettlementCurrency('  GBP  ')).toEqual({
      currency: 'GBP',
      explicitlyConfigured: true,
    });
  });

  it('reports missing or malformed configuration instead of pretending it was configured', () => {
    for (const value of [undefined, null, '', '  ', 'US', 'USDD', '123']) {
      expect(resolveNuiteeSettlementCurrency(value)).toEqual({
        currency: NUITEE_REQUEST_CURRENCY_FALLBACK,
        explicitlyConfigured: false,
      });
    }
  });

  it('never borrows the launch market display currency (EGP)', () => {
    expect(resolveNuiteeSettlementCurrency(undefined).currency).toBe('USD');
    expect(resolveNuiteeSettlementCurrency('EGP').currency).toBe('EGP');
  });
});
