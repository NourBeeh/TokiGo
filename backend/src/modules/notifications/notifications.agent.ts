import { Injectable, OnModuleInit } from '@nestjs/common';
import { AgentRegistry } from '../agents/agent-registry.service';
import { TokiAgent } from '../agents/agent-contract';
import { Booking } from '../bookings/booking.entity';
import { PushNotificationsService } from './push-notifications.service';

/** Agent 2: routes booking lifecycle events to a user's registered devices. */
@Injectable()
export class NotificationsAgent implements TokiAgent, OnModuleInit {
  readonly agentId = 'notifications';
  readonly responsibility =
    'Deliver localized booking status notifications to registered devices.';

  constructor(
    private readonly pushNotifications: PushNotificationsService,
    private readonly registry: AgentRegistry,
  ) {}

  onModuleInit(): void {
    this.registry.register(this);
  }

  sendBookingStatus(booking: Booking): Promise<void> {
    return this.pushNotifications.sendBookingStatus(booking);
  }
}
