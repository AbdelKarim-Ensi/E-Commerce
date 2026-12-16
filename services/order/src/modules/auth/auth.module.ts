import { Module } from '@nestjs/common';
import { PassportModule } from '@nestjs/passport';
import { PrismaModule } from '../../prisma/prisma.module';
import { JwtStrategy } from './strategies/jwt.strategy';

// Validation des tokens uniquement : l'emission (login, register, refresh) reste dans le service identity.
@Module({
  imports: [PassportModule, PrismaModule],
  providers: [JwtStrategy],
  exports: [PassportModule],
})
export class AuthModule {}
