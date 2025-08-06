import { faker } from '@faker-js/faker/.';
import { HttpService } from '@nestjs/axios';
import { Test, TestingModule } from '@nestjs/testing';
import { User } from '@prisma/client';
import { type AxiosError, AxiosHeaders, type AxiosResponse } from 'axios';

import { of, throwError } from 'rxjs';

import { AppService } from './app.service';
import { PrismaService } from './prisma.service';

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

const prismaServiceMock = {
  user: {
    findFirst: jest.fn().mockResolvedValueOnce(user),
  },
};

const httpServiceMock = {
  get: jest.fn().mockImplementation(() => ({
    pipe: jest.fn(),
  })),
};

describe('APP Service', () => {
  let appService: AppService;
  let httpService: HttpService;

  beforeEach(() => {
    jest.clearAllMocks();
  });
  beforeEach(async () => {
    const app: TestingModule = await Test.createTestingModule({
      providers: [
        AppService,
        { provide: PrismaService, useValue: prismaServiceMock },
        { provide: HttpService, useValue: httpServiceMock },
      ],
    }).compile();

    appService = app.get<AppService>(AppService);
    httpService = app.get<HttpService>(HttpService);
  });

  describe('getHello', () =>
    it('should return "Hello World"', () => {
      expect(appService.getHello()).toBe('Hello World!');
      expect(
        jest.spyOn(prismaServiceMock.user, 'findFirst'),
      ).not.toHaveBeenCalled();
      expect(jest.spyOn(httpServiceMock, 'get')).not.toHaveBeenCalled();
    }));

  describe('sendMessage', () => {
    it('should return Here your message: ${message}', async () => {
      const axiosResponse: AxiosResponse = {
        config: {
          headers: new AxiosHeaders(),
        },
        data: {},
        headers: {},
        status: 200,
        statusText: 'OK',
      };

      jest
        .spyOn(httpService, 'get')
        .mockImplementationOnce(() => of(axiosResponse));

      const message = faker.string.alphanumeric(10);
      await expect(appService.sendMessage(message)).resolves.toBe(
        `Here your message: ${message}`,
      );
      expect(
        jest.spyOn(prismaServiceMock.user, 'findFirst'),
      ).not.toHaveBeenCalled();
      expect(jest.spyOn(httpServiceMock, 'get')).toHaveBeenCalled();
    });

    it('should throw error "An error happened!"', async () => {
      const error = 'Internal Server Error';

      const axiosError: AxiosError = {
        config: { headers: new AxiosHeaders() },
        message: error,
        isAxiosError: true,
        name: faker.string.alphanumeric(5),
        toJSON: () => ({}),
        response: {
          data: error,
          status: 500,
          config: { headers: new AxiosHeaders() },
          headers: {},
          statusText: error,
        },
      };

      jest
        .spyOn(httpService, 'get')
        .mockImplementationOnce(() => throwError(() => axiosError));

      await expect(
        appService.sendMessage(faker.string.alphanumeric(10)),
      ).rejects.toThrow('An error happened!');
      expect(
        jest.spyOn(prismaServiceMock.user, 'findFirst'),
      ).not.toHaveBeenCalled();
      expect(jest.spyOn(httpServiceMock, 'get')).toHaveBeenCalled();
    });
  });

  describe('testDB', () => {
    it('should return the first user in database', async () => {
      expect(await appService.testDB()).toEqual(user);
    });
  });

  describe('healthCheck', () => {
    it('should return WEB AI Processor is Online!', () => {
      expect(appService.healthCheck()).toEqual('WEB AI Processor is Online!');
    });
  });
});
