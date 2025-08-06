import { faker } from '@faker-js/faker/.';
import { CallHandler, ExecutionContext } from '@nestjs/common';

import { of } from 'rxjs';
import { lastValueFrom } from 'rxjs';

import { TransformInterceptor } from './transform.interceptor';

const mockExecutionContext = (): ExecutionContext => ({
  switchToHttp: jest.fn().mockReturnThis(),
  getClass: jest.fn(),
  getHandler: jest.fn(),
  getType: jest.fn().mockReturnValue('http'),
  getArgByIndex: jest.fn().mockReturnValueOnce(''),
  getArgs: jest.fn().mockReturnValueOnce([]),
  switchToRpc: jest.fn(),
  switchToWs: jest.fn(),
});

describe('TransformInterceptor', () => {
  it('should wrap response with success: true and data', async () => {
    const interceptor = new TransformInterceptor();
    const data = faker.getMetadata();

    const context: ExecutionContext = mockExecutionContext();

    const callHandler: CallHandler = {
      handle: () => of(data),
    };

    const result = await lastValueFrom(
      interceptor.intercept(context, callHandler),
    );

    expect(result).toEqual({
      success: true,
      data,
    });
  });
});
