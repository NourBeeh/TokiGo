import { ProviderRegistryImpl } from '../src/common/providers/provider.registry.impl';
import { ProviderInstances } from '../src/modules/providers/provider.instances';
import { RegistrySyncService } from '../src/modules/providers/registry.sync.service';

/* Minimal TypeORM repository double for provider registry tests. */
function fakeRepo(initial: any[] = []) {
  const rows: any[] = [...initial];
  const matches = (row: any, where: any) =>
    Object.keys(where).every((key) => row[key] === where[key]);
  return {
    rows,
    async find(opts?: any) {
      let out = rows.filter((r) => matches(r, opts?.where ?? {}));
      const order = opts?.order ?? {};
      for (const key of Object.keys(order).reverse()) {
        const dir = order[key];
        out = [...out].sort((a, b) =>
          dir === 'DESC' ? (b[key] > a[key] ? 1 : -1) : a[key] > b[key] ? 1 : -1,
        );
      }
      const take = opts?.take;
      return take === undefined ? out : out.slice(0, take);
    },
    async findOne(opts?: any) {
      return rows.find((r) => matches(r, opts?.where ?? {})) ?? null;
    },
    create(value: any) {
      return { ...value };
    },
    async save(value: any) {
      const index = rows.findIndex((r) => r.id === value.id);
      if (index >= 0) {
        rows[index] = { ...rows[index], ...value };
        return rows[index];
      }
      const created = { id: value.id ?? `gen-${rows.length + 1}`, ...value };
      rows.push(created);
      return created;
    },
    async update(where: any, patch: any) {
      rows.filter((r) => matches(r, where)).forEach((r) => Object.assign(r, patch));
    },
    async delete(where: any) {
      for (let i = rows.length - 1; i >= 0; i--) {
        if (matches(rows[i], where)) rows.splice(i, 1);
      }
    },
  } as any;
}

function makeProviderRow(key: string, vertical: string, priority: number, isActive = true) {
  return {
    id: `row-${key}`,
    providerKey: key,
    name: key,
    vertical,
    priority,
    isActive,
    config: {},
    healthStatus: 'unknown',
  };
}

function makeStub(id: string, ok = true) {
  return {
    providerId: id,
    async searchFlights() {
      if (!ok) throw new Error('boom');
      return { success: true, data: [] };
    },
    async searchHotels() {
      if (!ok) throw new Error('boom');
      return { success: true, data: [] };
    },
    async searchCars() {
      if (!ok) throw new Error('boom');
      return { success: true, data: [] };
    },
  };
}

function makeSync(providersRepo: any) {
  const registry = new ProviderRegistryImpl();
  const instances = new ProviderInstances();
  const sync = new RegistrySyncService(providersRepo, registry, instances);
  return { registry, instances, sync };
}

describe('RegistrySyncService — DB-driven registry', () => {
  it('seeds only missing default providers (idempotent)', async () => {
    const repo = fakeRepo([makeProviderRow('nuitee', 'hotel', 1)]);
    const { sync } = makeSync(repo);
    await sync.seedDefaults();
    const keys = repo.rows.map((r) => r.providerKey).sort();
    expect(keys).toContain('nuitee');
    expect(keys).toContain('duffel-flight');
    expect(keys).toContain('mock-car');
    // The pre-existing row was untouched (no duplicate).
    expect(repo.rows.filter((r) => r.providerKey === 'nuitee')).toHaveLength(1);
  });

  it('registers only active providers, ordered by priority', async () => {
    const repo = fakeRepo([
      makeProviderRow('nuitee', 'hotel', 2),
      makeProviderRow('duffel-hotel', 'hotel', 1),
      makeProviderRow('mock-hotel', 'hotel', 3, false), // disabled
    ]);
    const { registry, instances, sync } = makeSync(repo);
    instances.register('nuitee', makeStub('nuitee'));
    instances.register('duffel-hotel', makeStub('duffel-hotel'));
    instances.register('mock-hotel', makeStub('mock-hotel'));
    await sync.syncFromDatabase();

    const registered = registry.getHotelProviders().map((p) => p.providerId);
    expect(registered).toEqual(['duffel-hotel', 'nuitee']);
    expect(registry.getFlightProviders()).toEqual([]);
    expect(registry.getCarProviders()).toEqual([]);
  });

  it('re-syncing reflects persisted provider status changes', async () => {
    const repo = fakeRepo([
      makeProviderRow('nuitee', 'hotel', 1),
      makeProviderRow('duffel-hotel', 'hotel', 2),
    ]);
    const { registry, instances, sync } = makeSync(repo);
    const nuitee = makeStub('nuitee');
    const duffel = makeStub('duffel-hotel');
    instances.register('nuitee', nuitee);
    instances.register('duffel-hotel', duffel);

    await sync.syncFromDatabase();
    expect(registry.getHotelProviders().map((p) => p.providerId)).toEqual([
      'nuitee',
      'duffel-hotel',
    ]);

    // A disabled provider is omitted from the rebuilt registry.
    repo.rows.find((r) => r.providerKey === 'nuitee').isActive = false;
    await sync.syncFromDatabase();
    expect(registry.getHotelProviders().map((p) => p.providerId)).toEqual([
      'duffel-hotel',
    ]);
  });

  it('falls back to legacy ordering when the database is unavailable', () => {
    const { registry, sync } = makeSync(fakeRepo());
    const legacyFlight = [makeStub('mock-flight')];
    sync.applyLegacyOrdering({ flight: legacyFlight, hotel: [], car: [] });
    expect(registry.getFlightProviders().map((p) => p.providerId)).toEqual([
      'mock-flight',
    ]);
  });
});
