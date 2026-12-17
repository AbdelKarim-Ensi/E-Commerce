import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { RateLimitModule } from './config/rate-limit.module';
import { HealthController } from './health/health.controller';
import { PrismaModule } from './prisma/prisma.module';
import { AuthModule } from './modules/auth/auth.module';
import { NotificationsModule } from './modules/notifications/notifications.module';
import { PaymentModule } from './modules/payment/payment.module';
import { OrdersModule } from './modules/orders/orders.module';
import { CouponsModule } from './modules/coupons/coupons.module'; // AJOUT
import { AdminModule } from './modules/admin/admin.module'; // AJOUT


@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    RateLimitModule,
    PrismaModule,

    AuthModule,
    NotificationsModule,
    PaymentModule,
    OrdersModule,
    CouponsModule, // AJOUT
    AdminModule, // AJOUT
  ],
  controllers: [HealthController],
})
export class AppModule {}
