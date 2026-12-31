import { z } from 'zod';
import dotenv from 'dotenv';

dotenv.config();

const booleanFlag = (defaultValue: boolean) =>
  z.preprocess((val) => {
    if (val === undefined || val === null || val === '') return defaultValue;
    if (typeof val === 'boolean') return val;
    const normalized = String(val).trim().toLowerCase();
    return normalized === 'true' || normalized === '1' || normalized === 'yes';
  }, z.boolean());

const DEV_DEFAULT_SECRETS = [
  'pigger_secret',
  'pigger_dev',
  'pigger_redis_dev',
  'pigger_default_super_secret',
];

const envSchema = z
  .object({
    NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
    PORT: z.coerce.number().default(3000),
    HOST: z.string().default('0.0.0.0'),
    CORS_ALLOWED_ORIGINS: z.string().default('*'),
    ENABLE_SWAGGER: booleanFlag(true),
    DATABASE_URL: z.string().default('postgresql://pigger:pigger_secret@localhost:5432/pigger_db'),
    REDIS_URL: z.string().default('redis://localhost:6379'),
    JWT_SECRET: z
      .string()
      .min(32, 'JWT_SECRET deve ter no mínimo 32 caracteres')
      .default('pigger_default_super_secret_jwt_at_least_32_characters_12345'),
    JWT_EXPIRES_IN: z.string().default('15m'),
    REFRESH_TOKEN_EXPIRES_IN: z.string().default('7d'),
  })
  .superRefine((data, ctx) => {
    if (data.NODE_ENV !== 'production') return;
    const checks: Array<{ field: 'DATABASE_URL' | 'REDIS_URL' | 'JWT_SECRET'; value: string }> = [
      { field: 'DATABASE_URL', value: data.DATABASE_URL },
      { field: 'REDIS_URL', value: data.REDIS_URL },
      { field: 'JWT_SECRET', value: data.JWT_SECRET },
    ];
    for (const { field, value } of checks) {
      if (DEV_DEFAULT_SECRETS.some((secret) => value.includes(secret))) {
        ctx.addIssue({
          code: z.ZodIssueCode.custom,
          path: [field],
          message: `${field} não pode utilizar valor padrão de desenvolvimento em NODE_ENV=production.`,
        });
      }
    }
  });

export type Env = z.infer<typeof envSchema>;

export function parseEnv(source: NodeJS.ProcessEnv = process.env): Env {
  const normalizedEnv: NodeJS.ProcessEnv = {
    ...source,
    ENABLE_SWAGGER:
      source.ENABLE_SWAGGER ??
      (source.NODE_ENV === 'production' ? 'false' : 'true'),
  };

  const parsed = envSchema.safeParse(normalizedEnv);
  if (!parsed.success) {
    console.error('❌ Variáveis de ambiente inválidas:', parsed.error.format());
    throw new Error('Configuração de ambiente inválida.');
  }
  return parsed.data;
}

export const env = parseEnv(process.env);

export function resolveCorsOrigin(raw: string): boolean | string[] {
  const trimmed = raw.trim();
  if (!trimmed || trimmed === '*') return true;
  return trimmed
    .split(',')
    .map((origin) => origin.trim())
    .filter(Boolean);
}

