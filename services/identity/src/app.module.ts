import { Module } from '@nestjs/common';
import { APP_FILTER } from '@nestjs/core';
import { ConfigModule } from '@nestjs/config';
import { PassportModule } from '@nestjs/passport';
import { SentryGlobalFilter, SentryModule } from '@sentry/nestjs/setup';
import * as Joi from 'joi';
import { RateLimitModule } from './config/rate-limit.module';
import { HealthController } from './health/health.controller';
import { JwtStrategy } from './modules/auth/strategies/jwt.strategy';
import { PrismaModule } from './prisma/prisma.module';

import { AuthModule } from './modules/auth/auth.module';
import { UsersModule } from './modules/users/users.module';
import { FirebaseAdminModule } from './firebase/firebase-admin.module';
import { NotificationsModule } from './modules/notifications/notifications.module';

import { RedisModule } from './redis/redis.module';
import { NewsletterModule } from './modules/newsletter/newsletter.module'; // AJOUT
import { AddressesModule } from './modules/addresses/Addresses.module'; // AJOUT

@Module({
  imports: [
    RedisModule,
    AuthModule,
    UsersModule,
    NewsletterModule, // AJOUT
    AddressesModule, // AJOUT
    FirebaseAdminModule,
    NotificationsModule,
    SentryModule.forRoot(),
    ConfigModule.forRoot({
      isGlobal: true,
      validationSchema: Joi.object({
        NODE_ENV: Joi.string().default('development'),
        PORT: Joi.number().port().default(3001),
        DATABASE_URL: Joi.string().required(),
        // AJOUT : JWT_ACCESS_SECRET retiré (access tokens signés en RS256)
        SUPABASE_URL: Joi.string().uri().required(),
        SUPABASE_SECRET_KEY: Joi.string().required(),
        CORS_ORIGIN: Joi.string().default('http://localhost:4200'),
        SENTRY_DSN: Joi.string().uri().allow('').optional(),
      }).unknown(true),
    }),
    PassportModule,
    PrismaModule,
    RateLimitModule,
  ],
  controllers: [HealthController],
  providers: [JwtStrategy, { provide: APP_FILTER, useClass: SentryGlobalFilter }],
})
export class AppModule {}
