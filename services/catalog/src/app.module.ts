import { Module } from '@nestjs/common';
import { APP_FILTER } from '@nestjs/core';
import { ConfigModule } from '@nestjs/config';
import { PassportModule } from '@nestjs/passport';
import { SentryGlobalFilter, SentryModule } from '@sentry/nestjs/setup';
import * as Joi from 'joi';
import { RateLimitModule } from './config/rate-limit.module';
import { HealthController } from './health/health.controller';
import { JwtStrategy } from './modules/auth/strategies/jwt.strategy';
import { CategoriesModule } from './modules/categories/categories.module';
import { ProductsModule } from './modules/products/products.module';
import { ReviewsModule } from './modules/reviews/reviews.module';
import { PrismaModule } from './prisma/prisma.module';
import { WishlistModule } from './modules/wishlist/wishlist.module'; // AJOUT

@Module({
  imports: [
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
    CategoriesModule,
    ProductsModule,
    ReviewsModule,
    WishlistModule, // AJOUT
  ],
  controllers: [HealthController],
  providers: [JwtStrategy, { provide: APP_FILTER, useClass: SentryGlobalFilter }],
})
export class AppModule {}
