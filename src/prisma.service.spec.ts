import { faker } from '@faker-js/faker/.';
import { Test, TestingModule } from '@nestjs/testing';
import { Prisma } from '@prisma/client';

import { PrismaService } from './prisma.service';

describe('Prisma Service', () => {
  let prismaService: PrismaService;

  beforeEach(() => {
    jest.clearAllMocks();
  });
  beforeEach(async () => {
    const app: TestingModule = await Test.createTestingModule({
      providers: [PrismaService],
    }).compile();

    prismaService = app.get<PrismaService>(PrismaService);
  });

  it('should be definied', () => {
    expect(prismaService).toBeDefined();
  });

  it('calls $connect and registers query event logger', async () => {
    const connectMock = jest
      .spyOn(prismaService, '$connect')
      .mockResolvedValueOnce(undefined);

    const loggerMock = jest.spyOn(prismaService['logger'], 'debug');

    const prismaQueryEvent: Prisma.QueryEvent = {
      duration: faker.number.int(),
      query: `SELECT * FROM ${faker.database.column()}`,
      params: faker.string.alphanumeric(10),
      target: faker.string.alphanumeric(10),
      timestamp: new Date(),
    };

    const onSpy = jest
      .spyOn(prismaService, '$on')
      .mockImplementationOnce((event, cb) => {
        if (event === 'query') {
          cb(prismaQueryEvent);
        }
        return prismaService;
      });

    await prismaService.onModuleInit();

    expect(connectMock).toHaveBeenCalled();
    expect(onSpy).toHaveBeenCalledWith('query', expect.any(Function));
    expect(loggerMock).toHaveBeenCalledWith(
      `(${prismaQueryEvent.duration}ms) ${prismaQueryEvent.query}`,
    );
  });

  describe('truncateTable', () => {
    it('should not truncate _prisma_migrations', async () => {
      const execMock = jest.spyOn(prismaService, '$executeRawUnsafe');
      await prismaService.truncateTable('_prisma_migrations');
      expect(execMock).not.toHaveBeenCalled();
    });

    it('should call $executeRawUnsafe for valid tables', async () => {
      const column = faker.database.column();
      const execMock = jest
        .spyOn(prismaService, '$executeRawUnsafe')
        .mockResolvedValueOnce(faker.number.int());
      await prismaService.truncateTable(column);
      expect(execMock).toHaveBeenCalledWith(
        `TRUNCATE TABLE "public"."${column}" CASCADE;`,
      );
    });

    it('should handle $executeRawUnsafe errors gracefully', async () => {
      jest
        .spyOn(prismaService, '$executeRawUnsafe')
        .mockRejectedValueOnce(new Error(faker.string.alphanumeric(10)));
      const consoleMock = jest
        .spyOn(console, 'log')
        .mockImplementationOnce(jest.fn());

      await prismaService.truncateTable('users');
      // eslint-disable-next-line @typescript-eslint/no-unsafe-assignment
      expect(consoleMock).toHaveBeenCalledWith({ error: expect.any(Error) });
    });
  });

  describe('truncate', () => {
    it('should call truncateTable for each table', async () => {
      const tables = [{ tablename: 'users' }, { tablename: 'posts' }];

      const mockedQueryRawUnsafe = jest
        .spyOn(prismaService, '$queryRawUnsafe')
        .mockResolvedValueOnce(tables);
      const truncateSpy = jest
        .spyOn(prismaService, 'truncateTable')
        .mockResolvedValue(undefined);

      await prismaService.truncate();

      expect(mockedQueryRawUnsafe).toHaveBeenCalledWith(
        `SElECT tablename FROM pg_tables WHERE schemaname = 'public'`,
      );
      expect(truncateSpy).toHaveBeenCalledTimes(tables.length);
    });
  });
});
