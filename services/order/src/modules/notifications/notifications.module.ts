import { Global, Module } from '@nestjs/common';
import { BullModule } from '@nestjs/bullmq';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { NotificationsQueue } from './queues/notifications.queue';

// Producteur seulement : aucun processor ici, sinon double traitement.
@Global()
@Module({
  imports: [
    BullModule.forRootAsync({
      imports: [ConfigModule],
      inject: [ConfigService],
      useFactory: (config: ConfigService) => ({
        connection: {
          host: config.get<string>('REDIS_HOST'),
          port: config.get<number>('REDIS_PORT'),
          password: config.get<string>('REDIS_PASSWORD') || undefined,
        },
      }),
    }),
    BullModule.registerQueue(
      { name: 'invoices' },
      { name: 'emails' },
      { name: 'password-reset' },
      { name: 'email-verification' },
      { name: 'order-cancelled' },
      { name: 'newsletter' },
    ),
  ],
  providers: [NotificationsQueue],
  exports: [NotificationsQueue],
})
export class NotificationsModule {}
