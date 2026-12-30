import { Redis } from 'ioredis';
import { env } from '../config/env.js';

export const redis = new Redis(env.REDIS_URL, {
  maxRetriesPerRequest: 1,
  enableOfflineQueue: false,
  enableReadyCheck: true,
  lazyConnect: true,
  connectTimeout: 2000,
  retryStrategy(times) {
    const delay = Math.min(times * 250, 5000);
    if (times === 1 || times % 12 === 0) {
      console.warn(`⚠️ Redis indisponível. Nova tentativa de reconexão em ${delay}ms...`);
    }
    return delay;
  },
});

redis.on('connect', () => {
  console.log('✅ Conexão com Redis estabelecida com sucesso.');
});

redis.on('error', (err) => {
  console.warn('⚠️ Alerta do Redis:', err.message);
});

export async function checkRedisConnection(): Promise<boolean> {
  try {
    if (redis.status === 'ready') {
      return (await redis.ping()) === 'PONG';
    }
    if (redis.status === 'wait') {
      await redis.connect();
      return (await redis.ping()) === 'PONG';
    }
    return false;
  } catch {
    return false;
  }
}

