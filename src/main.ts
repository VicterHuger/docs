import './sentry/instrument';

import { ConsoleLogger, VersioningType } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import type { NestExpressApplication } from '@nestjs/platform-express';
import helmet from 'helmet';

import { AppModule } from './app.module';
import { EnvService } from './env/env.service';
import { LoggingInterceptor } from './interceptors/logger/logger.interceptor';
import { TransformInterceptor } from './interceptors/transform/transform.interceptor';
import { setupApp } from './utils/setup-app';

async function bootstrap() {
  const app = await NestFactory.create<NestExpressApplication>(AppModule, {
    abortOnError: false,
    logger: new ConsoleLogger({
      prefix:
        process.env.NODE_ENV !== 'production' ? 'WEB-API-PROCESSOR' : undefined,
      compact: false,
      json: process.env.NODE_ENV === 'production',
      timestamp: process.env.NODE_ENV !== 'production',
    }),
  });

  setupApp(app);

  const configService = app.get(EnvService);
  const port = configService.get('PORT');

  await app.listen(port);
}
void bootstrap();
