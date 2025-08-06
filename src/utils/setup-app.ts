import { type INestApplication, VersioningType } from '@nestjs/common';
import helmet from 'helmet';

import { LoggingInterceptor } from '../interceptors/logger/logger.interceptor';
import { TransformInterceptor } from '../interceptors/transform/transform.interceptor';

export const setupApp = (app: INestApplication): void => {
  app.use(helmet());
  app.enableCors();
  app.enableVersioning({ type: VersioningType.URI });
  app.useGlobalInterceptors(new TransformInterceptor());
  app.useGlobalInterceptors(new LoggingInterceptor());
};
