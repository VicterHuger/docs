import { BadRequestException, type PipeTransform } from '@nestjs/common';
import { type ZodType, treeifyError } from 'zod';

export class SchemaValidationPipe implements PipeTransform {
  constructor(private schema: ZodType) {}

  transform(value: unknown) {
    const parsedValue = this.schema.safeParse(value);
    if (parsedValue.success) return parsedValue.data;

    throw new BadRequestException(treeifyError(parsedValue.error));
  }
}
