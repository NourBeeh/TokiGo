import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { In, Repository } from 'typeorm';
import { Booking, BookingStatus } from '../bookings/booking.entity';

const VISIBLE_BOOKING_STATUSES: BookingStatus[] = [
  'confirmed',
  'failed',
  'cancelled',
  'expired',
  'reconciliation_pending',
];

const NOTIFICATION_TYPE_BY_STATUS: Record<BookingStatus, string | null> = {
  prepared: null,
  revalidated: null,
  confirming: null,
  confirmed: 'booking_confirmed',
  failed: 'booking_failed',
  cancelled: 'booking_cancelled',
  expired: 'booking_expired',
  reconciliation_pending: 'booking_pending',
};

export interface BookingNotification {
  id: string;
  bookingId: string;
  type: string;
  createdAt: string;
}

@Injectable()
export class NotificationsService {
  constructor(
    @InjectRepository(Booking)
    private readonly bookings: Repository<Booking>,
  ) {}

  async listForUser(userId: string): Promise<BookingNotification[]> {
    const bookings = await this.bookings.find({
      select: {
        id: true,
        status: true,
        updatedAt: true,
      },
      where: {
        userId,
        status: In(VISIBLE_BOOKING_STATUSES),
      },
      order: { updatedAt: 'DESC' },
      take: 50,
    });

    return bookings.flatMap((booking) => {
      const type = NOTIFICATION_TYPE_BY_STATUS[booking.status];
      if (!type) return [];
      return [
        {
          id: `booking:${booking.id}:${booking.status}`,
          bookingId: booking.id,
          type,
          createdAt: booking.updatedAt.toISOString(),
        },
      ];
    });
  }
}
