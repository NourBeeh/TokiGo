import { In } from 'typeorm';
import { RolesGuard } from '../src/common/guards/roles.guard';
import { HomeService } from '../src/modules/home/home.service';

/* Minimal TypeORM repository double for public HomeService tests. */
function fakeRepo(initial: any[] = []) {
  const rows: any[] = [...initial];
  const matches = (row: any, where: any) =>
    Object.keys(where).every((key) => {
      const expected = where[key];
      // TypeORM In(...) operator support (used by the home feed query).
      if (expected && typeof expected === 'object' && Array.isArray(expected.value)) {
        return expected.value.includes(row[key]);
      }
      return row[key] === expected;
    });
  return {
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
  } as any;
}

describe('RolesGuard — privileged route gate', () => {
  function contextWith(user: any, roles?: string[]) {
    const reflector = {
      getAllAndOverride: (_key: string, _mods: any[]) => roles,
    } as any;
    const guard = new RolesGuard(reflector);
    return guard.canActivate({
      switchToHttp: () => ({ getRequest: () => ({ user }) }),
      getHandler: () => null,
      getClass: () => null,
    } as any);
  }

  it('passes users carrying an allowed role', () => {
    expect(contextWith({ role: 'admin' }, ['admin'])).toBe(true);
  });

  it('blocks users without the required role', () => {
    expect(() => contextWith({ role: 'user' }, ['admin'])).toThrow();
    expect(() => contextWith(undefined, ['admin'])).toThrow();
  });

  it('passes through routes without role metadata', () => {
    expect(contextWith(undefined, undefined)).toBe(true);
  });
});

describe('HomeService — publication window', () => {
  function homeService(sectionRepo: any, cardRepo: any) {
    return new HomeService(sectionRepo, cardRepo);
  }

  const liveSection = {
    id: 's-live',
    title: 'Live',
    layout: 'horizontal',
    order: 1,
    isVisible: true,
    status: 'published',
  };

  it('hides draft sections from the public feed', async () => {
    const sections = fakeRepo([
      liveSection,
      { ...liveSection, id: 's-draft', title: 'Draft', status: 'draft' },
    ] as any);
    const cards = fakeRepo() as any;
    const result = await homeService(sections, cards).getSections();
    expect(result.map((s) => s.id)).toEqual(['s-live']);
  });

  it('hides sections whose publishAt is in the future', async () => {
    const sections = fakeRepo([
      liveSection,
      {
        ...liveSection,
        id: 's-future',
        title: 'Scheduled',
        publishAt: new Date(Date.now() + 86_400_000),
      },
    ] as any);
    const result = await homeService(sections, fakeRepo() as any).getSections();
    expect(result.map((s) => s.id)).toEqual(['s-live']);
  });

  it('hides expired sections and expired cards', async () => {
    const sections = fakeRepo([
      liveSection,
      {
        ...liveSection,
        id: 's-expired',
        title: 'Expired',
        expiresAt: new Date(Date.now() - 1000),
      },
    ] as any);
    const cards = fakeRepo([
      {
        id: 'c-live',
        sectionId: 's-live',
        cardType: 'hotel',
        order: 1,
        isVisible: true,
        content: { title: 'Hotel' },
      },
      {
        id: 'c-expired',
        sectionId: 's-live',
        cardType: 'hotel',
        order: 2,
        isVisible: true,
        expiresAt: new Date(Date.now() - 1000),
        content: { title: 'Old hotel' },
      },
    ] as any);
    const result = await homeService(sections, cards).getSections();
    expect(result).toHaveLength(1);
    expect(result[0].cards.map((c) => c.id)).toEqual(['c-live']);
  });

  it('treats legacy rows without status/publishAt as live', async () => {
    const sections = fakeRepo([
      {
        id: 's-legacy',
        title: 'Legacy',
        layout: 'grid',
        order: 1,
        isVisible: true,
      },
    ] as any);
    const result = await homeService(sections, fakeRepo() as any).getSections();
    expect(result).toHaveLength(1);
  });
});
