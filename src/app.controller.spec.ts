import { faker } from '@faker-js/faker';
import { APP_GUARD } from '@nestjs/core';
import { Test, TestingModule } from '@nestjs/testing';
import type { User } from '@prisma/client';

import { AppController } from './app.controller';
import { AppService } from './app.service';

const user: User = {
  controlNumber: faker.string.alphanumeric(5),
  deviceId: faker.string.alphanumeric(5),
  email: faker.internet.email(),
  emailVerified: null,
  id: faker.string.alphanumeric(5),
  image: null,
  language: 'PT_BR',
  name: faker.person.fullName(),
  occupation: faker.person.jobTitle(),
  phone: faker.phone.number(),
  profile: 'ELECTRICIAN',
  registration: faker.string.alphanumeric(5),
  role: 'ADMIN',
  shouldCompleteProfile: false,
  teamId: faker.string.alphanumeric(5),
};

const appServiceMock = {
  getHello: jest.fn().mockReturnValueOnce('Hello World!'),
  healthCheck: jest.fn().mockReturnValueOnce('WEB AI Processor is Online!'),
  testDB: jest.fn().mockResolvedValueOnce(user),
  sendMessage: jest
    .fn()
    .mockImplementation(
      async (message) =>
        await new Promise((resolve) =>
          resolve(`Here your message: ${message}`),
        ),
    ),
};

const authGuardMock = {
  canActivate: jest.fn().mockImplementationOnce(() => true),
};

describe('AppController', () => {
  let appController: AppController;

  beforeEach(async () => {
    const app: TestingModule = await Test.createTestingModule({
      controllers: [AppController],
      providers: [
        { provide: AppService, useValue: appServiceMock },
        { provide: APP_GUARD, useValue: authGuardMock },
      ],
    }).compile();

    appController = app.get<AppController>(AppController);
  });

  describe('root', () => {
    it('should return "Hello World!"', () => {
      expect(appController.getHello()).toBe('Hello World!');
    });
  });

  describe('root version 1', () => {
    it('should return WEB AI Processor is Online!', () => {
      expect(appController.healthCheck()).toBe('WEB AI Processor is Online!');
    });
  });

  describe('test', () => {
    it('should return an user found in db', async () => {
      await expect(appController.testDB()).resolves.toEqual(user);
    });
  });

  describe('sendMessage', () => {
    it('should return "Here your message: ${message}"', async () => {
      const message = faker.string.alphanumeric(10);
      await expect(appController.sendMessage({ message })).resolves.toBe(
        `Here your message: ${message}`,
      );
    });
  });
});
