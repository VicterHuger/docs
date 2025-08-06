/* eslint-disable @typescript-eslint/no-unsafe-enum-comparison */
import {
  ArgumentsHost,
  Catch,
  ExceptionFilter,
  HttpException,
  HttpStatus,
  Logger,
} from '@nestjs/common';
import { HttpAdapterHost } from '@nestjs/core';
import { SentryExceptionCaptured } from '@sentry/nestjs';
import * as Sentry from '@sentry/nestjs';
import { Request } from 'express';

@Catch()
export class CatchEverythingFilter implements ExceptionFilter {
  private readonly logger = new Logger(CatchEverythingFilter.name);
  constructor(private readonly httpAdapterHost: HttpAdapterHost) {}
  @SentryExceptionCaptured()
  catch(exception: unknown, host: ArgumentsHost): void {
    const isHttpException = exception instanceof HttpException;
    if (
      !isHttpException ||
      (isHttpException && exception.getStatus() !== HttpStatus.BAD_REQUEST)
    ) {
      Sentry.captureException(exception);
    }
    // In certain situations `httpAdapter` might not be available in the
    // constructor method, thus we should resolve it here.

    const { httpAdapter } = this.httpAdapterHost;
    const ctx = host.switchToHttp();

    const httpStatus = isHttpException
      ? exception.getStatus()
      : HttpStatus.INTERNAL_SERVER_ERROR;

    const message =
      httpStatus === HttpStatus.INTERNAL_SERVER_ERROR &&
      exception instanceof Error
        ? exception.message
        : exception;

    const responseBody = {
      statusCode: httpStatus,
      timestamp: new Date().toISOString(),
      // eslint-disable-next-line @typescript-eslint/no-unsafe-assignment
      path: httpAdapter.getRequestUrl(ctx.getRequest<Request>()),
    };

    this.logger.error({ responseBody: { ...responseBody, message } });

    httpAdapter.reply(
      ctx.getResponse(),
      isHttpException ? exception : responseBody,
      httpStatus,
    );
  }
}
