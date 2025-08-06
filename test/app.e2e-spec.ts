import { faker } from '@faker-js/faker/.';
import { INestApplication } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { Test, TestingModule } from '@nestjs/testing';
import { Prisma } from '@prisma/client';
import request from 'supertest';
import type { App } from 'supertest/types';

import { AppModule } from '../src/app.module';
import { EnvService } from '../src/env/env.service';
import type { JWTPayload } from '../src/guards/auth/auth.guard';
import { PrismaService } from '../src/prisma.service';
import { setupApp } from '../src/utils/setup-app';

describe('AppController (e2e)', () => {
  let app: INestApplication<App>;
  let prisma: PrismaService;
  let configService: EnvService;

  beforeAll(async () => {
    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = moduleFixture.createNestApplication();
    setupApp(app);
    await app.init();
    prisma = app.get<PrismaService>(PrismaService);
    configService = app.get<EnvService>(EnvService);
  });

  afterAll(async () => {
    await app.close();
  });

  it('/ (GET)', () => {
    return request(app.getHttpServer())
      .get('/')
      .expect(200)
      .expect({ success: true, data: 'Hello World!' });
  });

  it('/v1/ (GET)', () => {
    return request(app.getHttpServer())
      .get('/v1/')
      .expect(200)
      .expect({ success: true, data: 'WEB AI Processor is Online!' });
  });

  it('/test/ (GET)', async () => {
    const user: Prisma.UserCreateInput = {
      email: faker.internet.email(),
      name: faker.internet.username(),
    };

    await prisma.user.create({
      data: user,
    });

    const userCreated = await prisma.user.findFirst();

    await request(app.getHttpServer())
      .get('/test/')
      .expect(200)
      .expect({
        success: true,
        data: {
          ...userCreated,
          ...user,
        },
      });
  });

  it('/ (POST)', async () => {
    const jwtService = new JwtService();
    const jwtPayload: JWTPayload = {
      sub: faker.string.numeric(),
      role: faker.string.alpha(5),
      iat: Date.now() / 1000,
      exp: Date.now() / 1000 + 60 * 60,
    };

    const jwtToken = await jwtService.signAsync(jwtPayload, {
      secret: configService.get('JWT_SECRET'),
    });

    const message = faker.string.alphanumeric(10);
    await request(app.getHttpServer())
      .post('/')
      .set('Authorization', `Bearer ${jwtToken}`)
      .send({ message })
      .expect(200)
      .expect({ success: true, data: `Here your message: ${message}` });
  });
});
