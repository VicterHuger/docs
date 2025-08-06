import { HttpService } from '@nestjs/axios';
import { Injectable, Logger } from '@nestjs/common';
import { User } from '@prisma/client';
import type { AxiosError } from 'axios';

import { catchError, firstValueFrom } from 'rxjs';

import { PrismaService } from './prisma.service';

@Injectable()
export class AppService {
  private readonly logger = new Logger(AppService.name);
  constructor(
    private readonly httpService: HttpService,
    private prisma: PrismaService,
  ) {}

  getHello(): string {
    return 'Hello World!';
  }

  async sendMessage(message: string): Promise<string> {
    const { data: _ } = await firstValueFrom(
      this.httpService.get<unknown>('https://http.cat/500').pipe(
        catchError((error: AxiosError) => {
          this.logger.error(error?.response?.data);
          throw new Error('An error happened!');
        }),
      ),
    );

    return `Here your message: ${message}`;
  }

  async testDB(): Promise<User | null> {
    return await this.prisma.user.findFirst({});
  }

  healthCheck(): string {
    return 'WEB AI Processor is Online!';
  }
}
