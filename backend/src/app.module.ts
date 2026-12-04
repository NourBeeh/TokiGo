import { Module } from '@nestjs/common';
import { APP_GUARD } from '@nestjs/core';
import { join } from 'path';
import { ThrottlerGuard, ThrottlerModule } from '@nestjs/throttler';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { TypeOrmModule } from '@nestjs/typeorm';
import databaseConfig from './config/database.config';
import jwtConfig from './config/jwt.config';
import googleConfig from './config/google.config';
import meilisearchConfig from './config/meilisearch.config';
import { UsersModule } from './modules/users/users.module';
import { AuthModule } from './modules/auth/auth.module';
import { ProvidersModule } from './modules/providers/providers.module';
import { OffersModule } from './modules/offers/offers.module';
import { HomeModule } from './modules/home/home.module';
import { CacheModule } from './modules/cache/cache.module';
import { ImagesModule } from './modules/images/images.module';
import { AdminModule } from './modules/admin/admin.module';
import { AiModule } from './modules/ai/ai.module';
import { AiConversationModule } from './modules/ai/ai.conversation.module';
import { AuditModule } from './modules/audit/audit.module';
import { DuffelModule } from './modules/duffel/duffel.module';
import { GeoModule } from './modules/geo/geo.module';
import { ProfileModule } from './modules/profile/profile.module';
import { EventsModule } from './modules/events/events.module';
import { PaymentsModule } from './modules/payments/payments.module';
import { MemoryModule } from './modules/memory/memory.module';
import { BookingsModule } from './modules/bookings/bookings.module';
import { DiscoveryModule } from './modules/discovery/discovery.module';
import { NearbyModule } from './modules/nearby/nearby.module';
import { NotificationsModule } from './modules/notifications/notifications.module';
import { QueueModule } from './common/queue/queue.module';
import { AgentsModule } from './modules/agents/agents.module';

@Module({
  imports: [
    ThrottlerModule.forRoot([{ ttl: 60000, limit: 30 }]),
    AgentsModule,
    ConfigModule.forRoot({
      isGlobal: true,
      load: [databaseConfig, jwtConfig, googleConfig, meilisearchConfig],
      envFilePath: ['.env', '../.env'],
    }),
    TypeOrmModule.forRootAsync({
      imports: [ConfigModule],
      useFactory: (config: ConfigService) => {
        // Auto-schema-sync is a development-only convenience. Production must
        // never rewrite the schema: `synchronize` is forced off there and the
        // P4-1 migration chain is the only sanctioned way to change it.
        const nodeEnv = config.get<string>('NODE_ENV');
        const synchronize =
          nodeEnv !== 'production' &&
          (nodeEnv === 'development' ||
            config.get<string>('DB_SYNCHRONIZE') === 'true');
        return {
          type: 'postgres',
          host: config.get('database.host'),
          port: config.get('database.port'),
          username: config.get('database.username'),
          password: config.get('database.password'),
          database: config.get('database.database'),
          autoLoadEntities: true,
          synchronize,
          // Migrations are the production schema path: run them whenever the
          // schema is not being auto-synchronised. Already-applied migrations
          // are tracked in the `migrations` table and skipped.
          migrationsRun: !synchronize,
          migrations: [
            join(__dirname, 'database', 'migrations', '*.{ts,js}'),
          ],
          migrationsTableName: 'migrations',
        };
      },
      inject: [ConfigService],
    }),
    UsersModule,
    AuthModule,
    ProvidersModule,
    OffersModule,
    HomeModule,
    CacheModule,
    ImagesModule,
    AdminModule,
    AiModule,
    AiConversationModule,
    AuditModule,
    DuffelModule,
    GeoModule,
    ProfileModule,
    EventsModule,
    PaymentsModule,
    MemoryModule,
    BookingsModule,
    DiscoveryModule,
    NearbyModule,
    NotificationsModule,
    QueueModule,
  ],
  providers: [{ provide: APP_GUARD, useClass: ThrottlerGuard }],
})
export class AppModule {}
