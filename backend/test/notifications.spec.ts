import { FindManyOptions, Repository } from 'typeorm';
import { Request } from 'express';
import { NotificationsController } from '../src/modules/notifications/notifications.controller';
import { NotificationsService } from '../src/modules/notifications/notifications.service';
import { PushNotificationsService } from '../src/modules/notifications/push-notifications.service';
import { Booking } from '../src/modules/bookings/booking.entity';

describe('NotificationsService', () => {
  it('returns only real user-owned booking updates in newest-first order', async () => {
    const latest = {
      id: 'booking-new',
      status: 'confirmed',
      updatedAt: new Date('2026-12-03T10:00:00.000Z'),
    };
    const earlier = {
      id: 'booking-old',
      status: 'reconciliation_pending',
      updatedAt: new Date('2026-12-02T10:00:00.000Z'),
    };
    const find = jest
      .fn<Promise<Booking[]>, [FindManyOptions<Booking>]>()
      .mockResolvedValue([latest, earlier] as Booking[]);
    const service = new NotificationsService({
      find,
    } as unknown as Repository<Booking>);

    await expect(service.listForUser('user-1')).resolves.toEqual([
      {
        id: 'booking:booking-new:confirmed',
        bookingId: 'booking-new',
        type: 'booking_confirmed',
        createdAt: '2026-12-03T10:00:00.000Z',
      },
      {
        id: 'booking:booking-old:reconciliation_pending',
        bookingId: 'booking-old',
        type: 'booking_pending',
        createdAt: '2026-12-02T10:00:00.000Z',
      },
    ]);

    expect(find.mock.calls[0][0]).toMatchObject({
      where: {
        userId: 'user-1',
        status: expect.anything(),
      },
      take: 50,
      order: { updatedAt: 'DESC' },
    });
  });

  it('does not fabricate entries when no eligible booking exists', async () => {
    const find = jest
      .fn<Promise<Booking[]>, [FindManyOptions<Booking>]>()
      .mockResolvedValue([]);
    const service = new NotificationsService({
      find,
    } as unknown as Repository<Booking>);

    await expect(service.listForUser('user-1')).resolves.toEqual([]);
  });

  it('scopes the controller feed to the authenticated user', async () => {
    const listForUser = jest.fn().mockResolvedValue([]);
    const controller = new NotificationsController({
      listForUser,
    } as unknown as NotificationsService);

    await controller.list({
      user: { id: 'user-from-token' },
    } as unknown as Request);

    expect(listForUser).toHaveBeenCalledWith('user-from-token');
  });

  it('registers a device for the authenticated user, not a body-supplied user', async () => {
    const registerDevice = jest.fn().mockResolvedValue({ registered: true });
    const controller = new NotificationsController(
      { listForUser: jest.fn() } as unknown as NotificationsService,
      { registerDevice } as unknown as PushNotificationsService,
    );

    await controller.registerDevice(
      {
        user: { id: 'user-from-token' },
      } as unknown as Request,
      { token: 'device-registration-token-0123456789', platform: 'android' },
    );

    expect(registerDevice).toHaveBeenCalledWith('user-from-token', {
      token: 'device-registration-token-0123456789',
      platform: 'android',
    });
  });
});
