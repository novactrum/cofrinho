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

const envSchema = z.object({
  NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
  PORT: z.coerce.number().default(3000),
  HOST: z.string().default('0.0.0.0'),
  CORS_ALLOWED_ORIGINS: z.string().default('*'),
  ENABLE_SWAGGER: booleanFlag(true),
  DATABASE_URL: z.string().default('postgresql://cofrinho:cofrinho_secret@localhost:5432/cofrinho_db'),
  REDIS_URL: z.string().default('redis://localhost:6379'),
  JWT_SECRET: z.string().min(32, 'JWT_SECRET deve ter no mínimo 32 caracteres').default('cofrinho_default_super_secret_jwt_at_least_32_characters_12345'),
  JWT_EXPIRES_IN: z.string().default('15m'),
  REFRESH_TOKEN_EXPIRES_IN: z.string().default('7d'),
});

const normalizedEnv: NodeJS.ProcessEnv = {
  ...process.env,
  ENABLE_SWAGGER:
    process.env.ENABLE_SWAGGER ??
    (process.env.NODE_ENV === 'production' ? 'false' : 'true'),
};

const _env = envSchema.safeParse(normalizedEnv);

if (!_env.success) {
  console.error('❌ Variáveis de ambiente inválidas:', _env.error.format());
  throw new Error('Configuração de ambiente inválida.');
}

export const env = _env.data;

export function resolveCorsOrigin(raw: string): boolean | string[] {
  const trimmed = raw.trim();
  if (!trimmed || trimmed === '*') return true;
  return trimmed
    .split(',')
    .map((origin) => origin.trim())
    .filter(Boolean);
}

