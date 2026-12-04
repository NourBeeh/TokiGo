import {
  Inject,
  Injectable,
  Logger,
  ServiceUnavailableException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { InjectRepository } from '@nestjs/typeorm';
import { createCipheriv, createDecipheriv, createHash, randomBytes } from 'crypto';
import { Repository } from 'typeorm';
import { DeviceToken } from '../../database/entities/device-token.entity';
import { Booking } from '../bookings/booking.entity';
import {
  FIREBASE_MESSAGING,
  FirebaseMessagingClient,
} from './push-notifications.types';

export interface RegisterDeviceInput {
  token: string;
  platform?: string;
  locale?: string;
}

@Injectable()
export class PushNotificationsService {
  private readonly logger = new Logger(PushNotificationsService.name);

  constructor(
    @InjectRepository(DeviceToken)
    private readonly deviceTokens: Repository<DeviceToken>,
    private readonly config: ConfigService,
    @Inject(FIREBASE_MESSAGING)
    private readonly messaging: FirebaseMessagingClient | null,
  ) {
    if (!messaging) {
      this.logger.warn(
        'Firebase Admin is not configured; push delivery is disabled.',
      );
    }
  }

  async registerDevice(
    userId: string,
    input: RegisterDeviceInput,
  ): Promise<{ registered: true }> {
    const tokenHash = this.hashToken(input.token);
    const existing = await this.deviceTokens.findOne({ where: { tokenHash } });
    const device = existing ?? this.deviceTokens.create({ tokenHash });

    device.userId = userId;
    device.tokenHash = tokenHash;
    device.tokenEncrypted = this.encryptToken(input.token);
    device.platform = input.platform ?? null;
    device.locale = input.locale ?? null;
    device.isValid = true;
    device.lastError = null;

    await this.deviceTokens.save(device);
    return { registered: true };
  }

  async unregisterDevice(
    userId: string,
    token: string,
  ): Promise<{ unregistered: true }> {
    const tokenHash = this.hashToken(token);
    await this.deviceTokens.update(
      { userId, tokenHash },
      { isValid: false, lastError: 'unregistered' },
    );
    return { unregistered: true };
  }

  async sendBookingStatus(booking: Booking): Promise<void> {
    if (!this.messaging) return;

    try {
      const devices = await this.deviceTokens.find({
        where: { userId: booking.userId, isValid: true },
      });
      if (devices.length === 0) return;

      const encryptionKey = this.encryptionKey();
      const tokenEntries = devices.map((device) => ({
        device,
        token: this.decryptToken(device.tokenEncrypted, encryptionKey),
      }));

      for (const locale of ['ar', 'en'] as const) {
        const entries = tokenEntries.filter(({ device }) =>
          locale === 'ar'
            ? device.locale?.toLowerCase().startsWith('ar')
            : !device.locale?.toLowerCase().startsWith('ar'),
        );
        if (entries.length === 0) continue;

        for (let offset = 0; offset < entries.length; offset += 500) {
          const batch = entries.slice(offset, offset + 500);
          const copy = this.notificationCopy(booking.status, locale);
          const response = await this.messaging.sendEachForMulticast({
            tokens: batch.map(({ token }) => token),
            notification: copy,
            data: {
              bookingId: booking.id,
              status: booking.status,
              type: this.notificationType(booking.status),
            },
          });

          const lastUsedAt = new Date();
          await Promise.all(
            response.responses.map((result, index) => {
              const device = batch[index].device;
              const code = result.error?.code;
              const invalid =
                code === 'messaging/registration-token-not-registered' ||
                code === 'messaging/invalid-registration-token';

              return this.deviceTokens.update(
                { id: device.id },
                {
                  lastUsedAt,
                  ...(invalid
                    ? {
                        isValid: false,
                        lastError: (code ?? 'invalid-token').slice(0, 255),
                      }
                    : {}),
                },
              );
            }),
          );

          if (response.failureCount > 0) {
            this.logger.warn(
              `Firebase rejected ${response.failureCount} device message(s) for booking ${booking.id}.`,
            );
          }
        }
      }
    } catch (error) {
      this.logger.error(
        `Push delivery failed for booking ${booking.id}.`,
        error instanceof Error ? error.name : 'Unknown error',
      );
    }
  }

  private encryptToken(token: string): string {
    const iv = randomBytes(12);
    const cipher = createCipheriv('aes-256-gcm', this.encryptionKey(), iv);
    const encrypted = Buffer.concat([
      cipher.update(token, 'utf8'),
      cipher.final(),
    ]);
    return [
      iv.toString('base64'),
      cipher.getAuthTag().toString('base64'),
      encrypted.toString('base64'),
    ].join('.');
  }

  private decryptToken(value: string, key: Buffer): string {
    const [ivValue, tagValue, encryptedValue] = value.split('.');
    if (!ivValue || !tagValue || !encryptedValue) {
      throw new Error('Stored FCM token has an invalid encrypted format.');
    }

    const decipher = createDecipheriv(
      'aes-256-gcm',
      key,
      Buffer.from(ivValue, 'base64'),
    );
    decipher.setAuthTag(Buffer.from(tagValue, 'base64'));
    return Buffer.concat([
      decipher.update(Buffer.from(encryptedValue, 'base64')),
      decipher.final(),
    ]).toString('utf8');
  }

  private encryptionKey(): Buffer {
    const configured = this.config.get<string>('FCM_TOKEN_ENCRYPTION_KEY');
    if (!configured) {
      throw new ServiceUnavailableException(
        'Push token encryption is not configured on the server.',
      );
    }

    const key = Buffer.from(configured, 'base64');
    if (key.length !== 32) {
      throw new ServiceUnavailableException(
        'Push token encryption configuration is invalid.',
      );
    }
    return key;
  }

  private hashToken(token: string): string {
    return createHash('sha256').update(token, 'utf8').digest('hex');
  }

  private notificationType(status: string): string {
    switch (status) {
      case 'confirmed':
        return 'booking_confirmed';
      case 'failed':
        return 'booking_failed';
      case 'cancelled':
        return 'booking_cancelled';
      case 'expired':
        return 'booking_expired';
      case 'reconciliation_pending':
        return 'booking_pending';
      default:
        return 'booking_update';
    }
  }

  private notificationCopy(
    status: string,
    locale: 'ar' | 'en',
  ): { title: string; body: string } {
    const arabic = locale === 'ar';
    switch (status) {
      case 'confirmed':
        return {
          title: arabic ? 'تم تأكيد حجزك' : 'Booking confirmed',
          body: arabic
            ? 'تم تأكيد حجزك بنجاح.'
            : 'Your booking has been confirmed.',
        };
      case 'failed':
        return {
          title: arabic ? 'تعذر تأكيد الحجز' : 'Booking not confirmed',
          body: arabic
            ? 'تعذر تأكيد حجزك. افتح التطبيق لمعرفة التفاصيل.'
            : 'Your booking could not be confirmed. Open the app for details.',
        };
      case 'cancelled':
        return {
          title: arabic ? 'تم إلغاء الحجز' : 'Booking cancelled',
          body: arabic
            ? 'تم إلغاء حجزك.'
            : 'Your booking has been cancelled.',
        };
      case 'expired':
        return {
          title: arabic ? 'انتهت صلاحية الحجز' : 'Booking expired',
          body: arabic
            ? 'انتهت صلاحية حجزك.'
            : 'Your booking has expired.',
        };
      case 'reconciliation_pending':
        return {
          title: arabic ? 'نراجع حالة حجزك' : 'Booking update in progress',
          body: arabic
            ? 'نراجع حالة حجزك. افتح التطبيق للاطلاع على آخر المستجدات.'
            : 'We are checking your booking. Open the app for the latest update.',
        };
      default:
        return {
          title: arabic ? 'تحديث الحجز' : 'Booking update',
          body: arabic
            ? 'يوجد تحديث جديد لحجزك.'
            : 'There is a new update to your booking.',
        };
    }
  }
}
