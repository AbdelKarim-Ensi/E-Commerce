// AJOUT : déplacé depuis backend/src/modules/addresses
import { Module } from '@nestjs/common';
import { PrismaModule } from '../../prisma/prisma.module';
import { AddressesController } from './addresses.controller';
import { AddressesService } from './addresses.service';

@Module({
  imports: [PrismaModule],
  controllers: [AddressesController],
  providers: [AddressesService],
})
export class AddressesModule {}
