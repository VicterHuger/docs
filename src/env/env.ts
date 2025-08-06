import { z } from 'zod';

export const envSchema = z.object({
  PORT: z.coerce.number().optional().default(3000),
  DATABASE_URL: z.url().nonempty(),
  JWT_SECRET: z.string().nonempty(),
});
export type Env = z.infer<typeof envSchema>;
