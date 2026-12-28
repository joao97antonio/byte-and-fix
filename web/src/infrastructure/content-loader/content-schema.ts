import { z } from 'zod';

export const contentIdSchema = z.string().trim().min(1);
export const contentEntrySchema = z.object({
  id: contentIdSchema,
  name: z.string().trim().min(1),
  description: z.string().default(''),
});

export type ContentEntry = z.infer<typeof contentEntrySchema>;

export function parseContentEntry(input: unknown): ContentEntry {
  return contentEntrySchema.parse(input);
}
