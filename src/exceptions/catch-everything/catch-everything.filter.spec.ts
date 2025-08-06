import { faker } from '@faker-js/faker/.';
import {
  ArgumentsHost,
  BadRequestException,
  HttpException,
  HttpStatus,
} from '@nestjs/common';
import { AbstractHttpAdapter, HttpAdapterHost } from '@nestjs/core';
import { Test, TestingModule } from '@nestjs/testing';
import * as Sentry from '@sentry/nestjs';
import { SentryModule } from '@sentry/nestjs/setup';

import { CatchEverythingFilter } from './catch-everything.filter';

jest.mock('@sentry/nestjs', () => {
  const actual = jest.requireActual<typeof Sentry>('@sentry/nestjs');
  return { ...actual, captureException: jest.fn() };
});

describe('CatchEverythingFilter', () => {
  let module: TestingModule;
  beforeEach(async () => {
    module = await Test.createTestingModule({
      providers: [
        CatchEverythingFilter,
        { provide: HttpAdapterHost, useClass: MockHttpAdapterHost },
      ],
      imports: [SentryModule.forRoot()],
    }).compile();
  });
  const path = faker.internet.url();

  class MockedAbstractHttpAdapter extends AbstractHttpAdapter {
    getRequestUrl() {
      return path;
    }
    all = jest.fn();
    appendHeader = jest.fn();
    applyVersionFilter() {
      return () => jest.fn();
    }
    close = jest.fn();
    copy = jest.fn();
    createMiddlewareFactory() {
      return () => jest.fn();
    }
    delete = jest.fn();
    enableCors = jest.fn();
    end = jest.fn();
    get = jest.fn();
    getHeader = jest.fn();
    getHttpServer = jest.fn();
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    getInstance(): any {
      return;
    }
    getOnRouteTriggered() {
      return () => jest.fn();
    }
    getRequestHostname = jest.fn();
    getRequestMethod = jest.fn();
    getType() {
      return faker.string.alphanumeric(10);
    }
    head = jest.fn();

    async init() {
      await new Promise(jest.fn());
      return;
    }
    initHttpServer = jest.fn();
    isHeadersSent = jest.fn();
    listen = jest.fn();
    lock = jest.fn();
    mkcol = jest.fn();
    move = jest.fn();
    normalizePath(path: string) {
      return path;
    }
    options = jest.fn();
    patch = jest.fn();
    post = jest.fn();
    propfind = jest.fn();
    proppatch = jest.fn();
    put = jest.fn();
    redirect = jest.fn();
    registerParserMiddleware = jest.fn();
    render = jest.fn();
    reply = jest.fn();
    search = jest.fn();
    setErrorHandler = jest.fn();
    setHeader = jest.fn();
    setHttpServer = jest.fn();
    setInstance = jest.fn();
    setNotFoundHandler = jest.fn();
    setOnRequestHook = jest.fn();
    setOnResponseHook = jest.fn();
    setOnRouteTriggered = jest.fn();
    setViewEngine = jest.fn();
    status = jest.fn();
    unlock = jest.fn();
    use = jest.fn();
    useStaticAssets = jest.fn();
  }

  class MockHttpAdapterHost extends HttpAdapterHost {
    constructor() {
      super();
      this.httpAdapter = new MockedAbstractHttpAdapter();
    }
    reply = jest.fn();

    getRequestUrl() {
      return path;
    }
  }

  const mockRequest = {};
  const mockResponse = {};

  const makeMockArgumentsHost = (): ArgumentsHost => ({
    switchToHttp: jest.fn().mockImplementation(() => ({
      getRequest: () => mockRequest,
      getResponse: () => mockResponse,
    })),
    getArgByIndex: jest.fn(),
    getArgs: jest.fn(),
    getType: jest.fn(),
    switchToRpc: jest.fn(),
    switchToWs: jest.fn(),
  });

  beforeEach(() => {
    jest.clearAllMocks();
  });

  it('should send error response for non-HttpException and capture with Sentry', () => {
    const filter = module.get<CatchEverythingFilter>(CatchEverythingFilter);
    const httpAdapterHost = module.get<HttpAdapterHost>(HttpAdapterHost);
    const mockArgumentsHost = makeMockArgumentsHost();

    const error = new Error(faker.string.alphanumeric(10));

    filter.catch(error, mockArgumentsHost);

    const mockInstance = jest.spyOn(httpAdapterHost.httpAdapter, 'reply');

    expect(Sentry.captureException).toHaveBeenCalledWith(error);
    expect(mockInstance).toHaveBeenCalledWith(
      mockResponse,
      {
        statusCode: HttpStatus.INTERNAL_SERVER_ERROR,
        path,
        // eslint-disable-next-line @typescript-eslint/no-unsafe-assignment
        timestamp: expect.any(String),
      },
      HttpStatus.INTERNAL_SERVER_ERROR,
    );
  });

  it('should send HttpException 400 and NOT capture with Sentry', () => {
    const filter = module.get<CatchEverythingFilter>(CatchEverythingFilter);
    const httpAdapterHost = module.get<HttpAdapterHost>(HttpAdapterHost);
    const mockArgumentsHost = makeMockArgumentsHost();

    const error = new BadRequestException(faker.string.alphanumeric(10));

    filter.catch(error, mockArgumentsHost);

    expect(Sentry.captureException).not.toHaveBeenCalled();
    expect(
      jest.spyOn(httpAdapterHost.httpAdapter, 'reply'),
    ).toHaveBeenCalledWith(mockResponse, error, 400);
  });

  it('should capture HttpException if not 400', () => {
    const filter = module.get<CatchEverythingFilter>(CatchEverythingFilter);
    const httpAdapterHost = module.get<HttpAdapterHost>(HttpAdapterHost);
    const mockArgumentsHost = makeMockArgumentsHost();

    const status = faker.internet.httpStatusCode();
    const message = faker.string.alphanumeric(10);

    const error = new HttpException(message, status);

    filter.catch(error, mockArgumentsHost);

    expect(Sentry.captureException).toHaveBeenCalledWith(error);
    expect(
      jest.spyOn(httpAdapterHost.httpAdapter, 'reply'),
    ).toHaveBeenCalledWith(mockResponse, error, status);
  });
});
