import '@testing-library/jest-dom';

import { PrismaService } from '../src/prisma.service';

const prismaService = new PrismaService();

global.beforeEach(async () => {
  await prismaService.truncate();
});

global.afterEach(async () => {
  await prismaService.truncate();
});
