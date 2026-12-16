import { Module } from '@nestjs/common';
import { readFileSync } from 'fs';
import { JwtModule } from '@nestjs/jwt';
import { PassportModule } from '@nestjs/passport';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { AuthService } from './auth.service';
import { AuthController } from './auth.controller';
import { JwtStrategy } from './strategies/jwt.strategy';
import { NotificationsModule } from '../notifications/notifications.module';

@Module({
  imports: [
    PassportModule,
    JwtModule.registerAsync({
      imports: [ConfigModule],
      inject: [ConfigService],
      useFactory: (config: ConfigService) => ({
        privateKey: readFileSync(config.get<string>('JWT_PRIVATE_KEY_PATH')!, 'utf8'),
        publicKey: readFileSync(config.get<string>('JWT_PUBLIC_KEY_PATH')!, 'utf8'),
        signOptions: { algorithm: 'RS256', expiresIn: '15m' },
      }),
    }),
    NotificationsModule,
  ],
  controllers: [AuthController],
  providers: [AuthService, JwtStrategy],
  exports: [AuthService],
})
export class AuthModule {}
