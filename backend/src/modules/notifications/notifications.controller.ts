import {
  Body,
  Controller,
  Get,
  Optional,
  Post,
  Req,
  ServiceUnavailableException,
  UseGuards,
} from '@nestjs/common';
import { Request } from 'express';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { DeviceTokenDto } from './device-token.dto';
import { NotificationsService } from './notifications.service';
import { PushNotificationsService } from './push-notifications.service';

@Controller('notifications')
@UseGuards(JwtAuthGuard)
export class NotificationsController {
  constructor(
    private readonly notifications: NotificationsService,
    @Optional() private readonly pushNotifications?: PushNotificationsService,
  ) {}

  @Get()
  async list(@Req() req: Request) {
    const userId = (req.user as { id: string }).id;
    return { data: await this.notifications.listForUser(userId) };
  }

  @Post('devices')
  async registerDevice(
    @Req() req: Request,
    @Body() dto: DeviceTokenDto,
  ): Promise<{ registered: true }> {
    const userId = (req.user as { id: string }).id;
    return this.requirePushService().registerDevice(userId, dto);
  }

  @Post('devices/unregister')
  async unregisterDevice(
    @Req() req: Request,
    @Body() dto: DeviceTokenDto,
  ): Promise<{ unregistered: true }> {
    const userId = (req.user as { id: string }).id;
    return this.requirePushService().unregisterDevice(userId, dto.token);
  }

  private requirePushService(): PushNotificationsService {
    if (!this.pushNotifications) {
      throw new ServiceUnavailableException(
        'Push notifications service is not configured.',
      );
    }
    return this.pushNotifications;
  }
}
