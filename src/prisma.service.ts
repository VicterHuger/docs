import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import { Prisma, PrismaClient } from '@prisma/client';

type PrismaeEventTypes = Prisma.LogLevel | 'beforeExit';

@Injectable()
export class PrismaService
  extends PrismaClient<Prisma.PrismaClientOptions, PrismaeEventTypes>
  implements OnModuleInit
{
  logger = new Logger(PrismaService.name);

  constructor() {
    super(
      process.env.NODE_ENV !== 'production'
        ? {
            log: [
              {
                emit: 'event',
                level: 'query',
              },
              {
                emit: 'event',
                level: 'info',
              },
              {
                emit: 'event',
                level: 'warn',
              },
              {
                emit: 'event',
                level: 'error',
              },
            ],
          }
        : undefined,
    );
  }

  async onModuleInit() {
    await this.$connect();

    this.$on('query', (e: Prisma.QueryEvent) => {
      this.logger.debug(`(${e.duration}ms) ${e.query}`);
    });
  }

  async truncate() {
    const records = await this.$queryRawUnsafe<Array<{ tablename: string }>>(
      `SElECT tablename FROM pg_tables WHERE schemaname = 'public'`,
    );
    for (const record of records) {
      await this.truncateTable(record.tablename);
    }
  }

  async truncateTable(tableName: string) {
    if (tableName === undefined || tableName === '_prisma_migrations') return;

    try {
      await this.$executeRawUnsafe(
        `TRUNCATE TABLE "public"."${tableName}" CASCADE;`,
      );
    } catch (error) {
      console.log({ error });
    }
  }
}
