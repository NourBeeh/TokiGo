import { createHash } from 'crypto';
import { ConfigService } from '@nestjs/config';
import { Repository } from 'typeorm';
import { DeviceToken } from '../src/database/entities/device-token.entity';
import { Booking } from '../src/modules/bookings/booking.entity';
import { PushNotificationsService } from '../src/modules/notifications/push-notifications.service';
import { FirebaseMessagingClient } from '../src/modules/notifications/push-notifications.types';

describe('PushNotificationsService', () => {
  const encryptionKey = Buffer.alloc(32, 7).toString('base64');

  it('encrypts tokens at rest and sends localized booking updates', async () => {
    const rawToken = 'device-registration-token-0123456789';
    const device = { id: 'device-1' } as DeviceToken;
    const repository = {
      findOne: jest.fn().mockResolvedValue(null),
      create: jest.fn().mockReturnValue(device),
      save: jest.fn().mockImplementation(async (value) => value),
      find: jest.fn().mockImplementation(async () => [device]),
      update: jest.fn().mockResolvedValue({ affected: 1 }),
    };
    const sendEachForMulticast = jest.fn().mockResolvedValue({
      successCount: 1,
      failureCount: 0,
      responses: [{ success: true }],
    });
    const messaging: FirebaseMessagingClient = { sendEachForMulticast };
    const config = {
      get: jest.fn().mockReturnValue(encryptionKey),
    };
    const service = new PushNotificationsService(
      repository as unknown as Repository<DeviceToken>,
      config as unknown as ConfigService,
      messaging,
    );

    await service.registerDevice('user-1', {
      token: rawToken,
      platform: 'android',
      locale: 'ar',
    });

    const saved = repository.save.mock.calls[0][0] as DeviceToken;
    expect(saved.userId).toBe('user-1');
    expect(saved.tokenHash).toBe(
      createHash('sha256').update(rawToken).digest('hex'),
    );
    expect(saved.tokenEncrypted).not.toContain(rawToken);
    expect(saved.isValid).toBe(true);

    await service.sendBookingStatus({
      id: 'booking-1',
      userId: 'user-1',
      status: 'confirmed',
    } as Booking);

    expect(sendEachForMulticast).toHaveBeenCalledWith(
      expect.objectContaining({
        tokens: [rawToken],
        notification: {
          title: 'تم تأكيد حجزك',
          body: 'تم تأكيد حجزك بنجاح.',
        },
        data: {
          bookingId: 'booking-1',
          status: 'confirmed',
          type: 'booking_confirmed',
        },
      }),
    );
    expect(repository.update).toHaveBeenCalledWith(
      { id: device.id },
      expect.objectContaining({ lastUsedAt: expect.any(Date) }),
    );
  });

  it('invalidates unregistered Firebase tokens without logging or storing them', async () => {
    const device = { id: 'device-1' } as DeviceToken;
    const repository = {
      findOne: jest.fn().mockResolvedValue(null),
      create: jest.fn().mockReturnValue(device),
      save: jest.fn().mockImplementation(async (value) => value),
      find: jest.fn().mockImplementation(async () => [device]),
      update: jest.fn().mockResolvedValue({ affected: 1 }),
    };
    const messaging: FirebaseMessagingClient = {
      sendEachForMulticast: jest.fn().mockResolvedValue({
        successCount: 0,
        failureCount: 1,
        responses: [
          {
            success: false,
            error: {
              code: 'messaging/registration-token-not-registered',
            },
          },
        ],
      }),
    };
    const service = new PushNotificationsService(
      repository as unknown as Repository<DeviceToken>,
      { get: () => encryptionKey } as unknown as ConfigService,
      messaging,
    );
    await service.registerDevice('user-1', {
      token: 'another-device-registration-token',
      locale: 'en',
    });

    await service.sendBookingStatus({
      id: 'booking-2',
      userId: 'user-1',
      status: 'failed',
    } as Booking);

    expect(repository.update).toHaveBeenCalledWith(
      { id: device.id },
      expect.objectContaining({
        isValid: false,
        lastError: 'messaging/registration-token-not-registered',
      }),
    );
  });
});
