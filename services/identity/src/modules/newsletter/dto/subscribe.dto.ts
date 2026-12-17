// AJOUT : déplacé depuis backend/src/modules/newsletter
import { IsEmail } from 'class-validator';

export class SubscribeDto {
  @IsEmail()
  email!: string;
}

