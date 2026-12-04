import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { TypeOrmModule } from '@nestjs/typeorm';
import { cert, getApps, initializeApp } from 'firebase-admin/app';
import { getMessaging } from 'firebase-admin/messaging';
import { Booking } from '../bookings/booking.entity';
import { DeviceToken } from '../../database/entities/device-token.entity';
import { NotificationsController } from './notifications.controller';
import { NotificationsService } from './notifications.service';
import {
  FIREBASE_MESSAGING,
  FirebaseMessagingClient,
} from './push-notifications.types';
import { PushNotificationsService } from './push-notifications.service';
import { NotificationsAgent } from './notifications.agent';

@Module({
  imports: [TypeOrmModule.forFeature([Booking, DeviceToken])],
  controllers: [NotificationsController],
  providers: [
    NotificationsService,
    PushNotificationsService,
    NotificationsAgent,
    {
      provide: FIREBASE_MESSAGING,
      inject: [ConfigService],
      useFactory: (config: ConfigService): FirebaseMessagingClient | null => {
        const projectId = config.get<string>('FIREBASE_PROJECT_ID');
        const clientEmail = config.get<string>('FIREBASE_CLIENT_EMAIL');
        const privateKey = config
          .get<string>('FIREBASE_PRIVATE_KEY')
          ?.replace(/\\n/g, '\n');
        const credentials = [projectId, clientEmail, privateKey];

        if (credentials.every((value) => !value)) return null;
        if (credentials.some((value) => !value)) {
          throw new Error(
            'Firebase Admin requires FIREBASE_PROJECT_ID, FIREBASE_CLIENT_EMAIL, and FIREBASE_PRIVATE_KEY.',
          );
        }

        const appName = 'tokigo-push';
        const app =
          getApps().find((candidate) => candidate.name === appName) ??
          initializeApp(
            {
              credential: cert({
                projectId: projectId!,
                clientEmail: clientEmail!,
                privateKey: privateKey!,
              }),
              projectId: projectId!,
            },
            appName,
          );
        const firebaseMessaging = getMessaging(app);
        return {
          sendEachForMulticast: (message) =>
            firebaseMessaging.sendEachForMulticast(message),
        };
      },
    },
  ],
  exports: [PushNotificationsService, NotificationsAgent],
})
export class NotificationsModule {}
