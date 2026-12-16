import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import { Logger } from '@nestjs/common';
import { AppModule } from './app.module';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);
  app.enableShutdownHooks(); // SIGTERM Kubernetes : le worker termine le job en cours
  const port = Number(process.env.PORT ?? 3002);
  await app.listen(port, '0.0.0.0');
  new Logger('Bootstrap').log(`notification worker prêt, /health sur le port ${port}`);
}
bootstrap();
