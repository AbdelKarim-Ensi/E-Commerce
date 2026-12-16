import { INestApplication, ValidationPipe } from '@nestjs/common';
import { Test, TestingModule } from '@nestjs/testing';
import cookieParser from 'cookie-parser';
import { AppModule } from '../../src/app.module';
import { PrismaExceptionFilter } from '../../src/prisma/prisma-exception.filter';
// AJOUT : aucun job réel envoyé au service notification pendant les tests
import { NotificationsQueue } from '../../src/modules/notifications/queues/notifications.queue';

export const notificationsQueueMock = {
  enqueueOrderCancelled: jest.fn(),
  enqueueOrderConfirmation: jest.fn(),
};

/**
 * Reproduit le bootstrap de main.ts (validation, cookies, filtre d'exceptions)
 * pour que les tests E2E se comportent EXACTEMENT comme l'app réelle.
 */
export async function createTestApp(): Promise<INestApplication> {
  const moduleRef: TestingModule = await Test.createTestingModule({
    imports: [AppModule],
  })
    .overrideProvider(NotificationsQueue) // AJOUT
    .useValue(notificationsQueueMock)
    .compile();

  const app = moduleRef.createNestApplication({ rawBody: true });

  app.use(cookieParser());

  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
    }),
  );

  app.useGlobalFilters(new PrismaExceptionFilter());

  await app.init();
  return app;
}
