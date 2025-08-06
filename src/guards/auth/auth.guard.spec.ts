import { faker } from '@faker-js/faker/.';
import { UnauthorizedException } from '@nestjs/common';
import { ExecutionContext } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Reflector } from '@nestjs/core';
import { JwtService, JwtVerifyOptions } from '@nestjs/jwt';

import { AuthGuard, JWTPayload } from './auth.guard';

describe('AuthGuard', () => {
  const mockReq = {
    method: faker.internet.httpMethod(),
    url: faker.internet.url(),
    ip: faker.internet.ip(),
  };

  const mockRequest = (authHeader?: string) => ({
    ...mockReq,
    headers: {
      authorization: authHeader,
    },
  });

  class MockReflector extends Reflector {
    getAllAndOverride(_metadataKey: unknown, _targets: unknown): boolean {
      return faker.datatype.boolean(Math.random());
    }
  }

  const mockReflector = (): Reflector => new MockReflector();

  const mockedSecret = faker.string.alphanumeric(10);

  class MockedConfigService extends ConfigService<Record<string, unknown>> {
    get(_propertyPath: unknown, _defaultValue?: unknown, _options?: unknown) {
      return mockedSecret;
    }
  }

  const mockConfigService = (): ConfigService => new MockedConfigService();

  class MockedJwtService extends JwtService {
    verifyAsync<T extends object>(
      _token: string,
      _options?: JwtVerifyOptions,
    ): Promise<T> {
      return new Promise(jest.fn());
    }
  }

  const mockJwtService = (): JwtService => new MockedJwtService();

  const mockRes = {
    statusCode: 200,
  };

  const mockedExecutionContextMake = (
    mockedRequest?: ReturnType<typeof mockRequest>,
  ): ExecutionContext => ({
    getArgByIndex: jest.fn(),
    getArgs: jest.fn(),
    getClass: jest.fn(),
    getHandler: jest.fn(),
    getType: jest.fn(),
    switchToHttp: jest.fn().mockImplementation(() => ({
      getRequest: () => mockedRequest,
      getResponse: () => mockRes,
    })),
    switchToRpc: jest.fn(),
    switchToWs: jest.fn(),
  });

  beforeEach(() => {
    jest.clearAllMocks();
  });

  it('should allow access to public routes', async () => {
    const jwtService = mockJwtService();
    const configService = mockConfigService();
    const reflector = mockReflector();
    const authGuard = new AuthGuard(jwtService, configService, reflector);
    jest
      .spyOn(reflector, 'getAllAndOverride')
      .mockImplementationOnce(() => true);

    const context = mockedExecutionContextMake(
      mockRequest(`Beared ${faker.string.alphanumeric(10)}`),
    );
    const result = await authGuard.canActivate(context);

    expect(result).toBe(true);
    expect(jest.spyOn(reflector, 'getAllAndOverride')).toHaveBeenCalled();
  });

  it('should throw if no token is provided', async () => {
    const jwtService = mockJwtService();
    const configService = mockConfigService();
    const reflector = mockReflector();
    const authGuard = new AuthGuard(jwtService, configService, reflector);
    jest
      .spyOn(reflector, 'getAllAndOverride')
      .mockImplementationOnce(() => false);

    const context = mockedExecutionContextMake(mockRequest());
    await expect(authGuard.canActivate(context)).rejects.toThrow(
      UnauthorizedException,
    );
  });

  it('should throw if token is invalid', async () => {
    const jwtService = mockJwtService();
    const configService = mockConfigService();
    const reflector = mockReflector();
    const authGuard = new AuthGuard(jwtService, configService, reflector);
    jest
      .spyOn(reflector, 'getAllAndOverride')
      .mockImplementationOnce(() => false);
    jest
      .spyOn(jwtService, 'verifyAsync')
      .mockRejectedValue(new Error('Invalid'));

    const context = mockedExecutionContextMake(
      mockRequest(`Bearer ${faker.string.alphanumeric(10)}`),
    );

    await expect(authGuard.canActivate(context)).rejects.toThrow(
      UnauthorizedException,
    );
  });

  it('should allow access if token is valid', async () => {
    const jwtService = mockJwtService();
    const configService = mockConfigService();
    const reflector = mockReflector();
    const authGuard = new AuthGuard(jwtService, configService, reflector);

    jest
      .spyOn(reflector, 'getAllAndOverride')
      .mockImplementationOnce(() => false);

    const payload: JWTPayload = {
      sub: faker.string.numeric(),
      role: faker.string.alpha(5),
      iat: Date.now() / 1000,
      exp: Date.now() / 1000 + 60 * 60,
    };

    const token = faker.internet.jwt();

    const req = mockRequest(`Bearer ${token}`);
    const context = mockedExecutionContextMake(req);

    jest.spyOn(jwtService, 'verifyAsync').mockResolvedValueOnce(payload);

    const result = await authGuard.canActivate(context);

    expect(result).toBe(true);

    expect('user' in req && req.user).toEqual(payload);
    expect(jest.spyOn(jwtService, 'verifyAsync')).toHaveBeenCalledWith(token, {
      secret: mockedSecret,
    });
  });
});
