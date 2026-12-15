import { Module } from '@nestjs/common';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { BullModule } from '@nestjs/bullmq';
import * as Joi from 'joi';
import { HealthController } from './health/health.controller';
import { EmailVerificationProcessor } from './processors/email-verification.processor';
import { PasswordResetProcessor } from './processors/password-reset.processor';
import { OrderCancelledProcessor } from './processors/order-cancelled.processor';
import { NewsletterProcessor } from './processors/newsletter.processor';
import { InvoiceProcessor } from './processors/invoice.processor';
import { EmailProcessor } from './processors/email.processor';
import { InvoiceStorageService } from './storage/invoice-storage.service';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      validationSchema: Joi.object({
        NODE_ENV: Joi.string().default('development'),
        PORT: Joi.number().port().default(3002),
        REDIS_HOST: Joi.string().required(),
        REDIS_PORT: Joi.number().port().default(6379),
        REDIS_PASSWORD: Joi.string().allow('').optional(),
        BREVO_API_KEY: Joi.string().allow('').optional(),
        BREVO_SENDER_NAME: Joi.string().optional(),
        SMTP_FROM: Joi.string().email().default('no-reply@ecommerce.local'),
        API_URL: Joi.string().optional(),
        SUPABASE_URL: Joi.string().uri().required(),
        SUPABASE_SECRET_KEY: Joi.string().required(),
      }),
    }),
    BullModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (config: ConfigService) => ({
        connection: {
          host: config.get<string>('REDIS_HOST'),
          port: config.get<number>('REDIS_PORT'),
          password: config.get<string>('REDIS_PASSWORD') || undefined,
        },
      }),
    }),
    // Mêmes noms de files que dans le monolithe : contrat producteur/consommateur
    BullModule.registerQueue(
      { name: 'password-reset' },
      { name: 'email-verification' },
      { name: 'order-cancelled' },
      { name: 'newsletter' },
      { name: 'invoices' },
      { name: 'emails' },
    ),
  ],
  controllers: [HealthController],
  providers: [
    InvoiceStorageService,
    PasswordResetProcessor,
    EmailVerificationProcessor,
    OrderCancelledProcessor,
    NewsletterProcessor,
    InvoiceProcessor,
    EmailProcessor,
  ],
})
export class AppModule {}
