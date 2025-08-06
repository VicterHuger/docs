import { faker } from '@faker-js/faker';
import { BadRequestException } from '@nestjs/common';
import z, { treeifyError } from 'zod';

import { SchemaValidationPipe } from './schema-validation.pipe';

const anySchemaMock = z.object({ id: z.number() });
describe('SchemaValidationPipe', () => {
  it('should be defined', () => {
    expect(new SchemaValidationPipe(anySchemaMock)).toBeDefined();
  });
  it('should return parsed value data', () => {
    const schemaValidatorPipe = new SchemaValidationPipe(anySchemaMock);
    const schemaValue = { id: faker.number.int(100) };
    const result = schemaValidatorPipe.transform(schemaValue);
    expect(result).toEqual(schemaValue);
  });
  it('should throw bad request error', () => {
    const schemaValidatorPipe = new SchemaValidationPipe(anySchemaMock);
    const schemaValue = { id: faker.string.alpha(10) };

    expect(() => schemaValidatorPipe.transform(schemaValue)).toThrow(
      new BadRequestException(
        treeifyError(anySchemaMock.safeParse(schemaValue).error!),
      ),
    );
  });
});
