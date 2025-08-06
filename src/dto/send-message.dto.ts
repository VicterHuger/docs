import z from 'zod';

export const SendMessageSchema = z.object({
  message: z.string().min(10),
});

export type SendMessageDto = z.output<typeof SendMessageSchema>;
