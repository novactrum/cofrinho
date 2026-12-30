---
name: pigger-redis
description: Guia canônico de padrões de engenharia e modelagem do Redis no Pigger (namespaces, cache de sessões <1ms, timestamps numéricos, TTLs, serialização, resiliência e circuit breaker).
---

# 🔴 Pigger Redis — Guia Canônico de Engenharia & Cache

Este guia estabelece os padrões arquiteturais, convenções de chaves, estratégias de resiliência e modelos de dados para o uso do **Redis 7+** no ecossistema do **Pigger** (Fastify, TypeScript, ioredis).

---

## 1. Princípios Fundamentais

1. **Namespace Estrito (`pigger:*`)**:
   - Toda chave no Redis DEVE ser prefixada com `pigger:` para evitar colisão com instâncias compartilhadas ou outros microserviços.
2. **Timestamps Numéricos (`epoch ms`)**:
   - NUNCA armazene datas como strings ISO-8601 (`"2026-11-06T..."`). Utilize exclusivamente inteiros numéricos em milissegundos (`Date.now()`).
3. **Resiliência Não-Bloqueante (Circuit Breaker)**:
   - A indisponibilidade do Redis NUNCA deve derrubar ou travar a API HTTP. Operações de leitura caem em fallback gracioso para o PostgreSQL.
4. **TTL Mandatório para Dados Voláteis**:
   - Toda sessão, token temporário ou rate limit DEVE possuir expiração explícita (`EX` em segundos ou `PX` em milissegundos).
5. **Porta Mapeada em Produção (`127.0.0.1:6382:6379`)**:
   - Na VPS Novactrum, o container `pigger-redis` mapeia a porta host **`127.0.0.1:6382`** para o container **`6379`**, isolado na rede `pigger_network` com senha obrigatória.

---

## 2. Topologia de Chaves & Padrões de Nomes

| Padrão de Chave | Tipo Redis | TTL Típico | Finalidade | Exemplo de Chave |
| :--- | :--- | :--- | :--- | :--- |
| `pigger:session:<sessionId>` | String (JSON) | 24h ou 7d | Validação instantânea de sessão (<1ms) | `pigger:session:7c3de013-fd6e-4aea-bdc0-ca38b74de90a` |
| `pigger:user:<userId>:preferences` | String (JSON) | 1h | Cache de preferências (`fast_login`, `verification`, `default_transaction_type`) | `pigger:user:1:preferences` |
| `pigger:user:<userId>:categories` | String (JSON) | 1h | Cache das categorias personalizadas do usuário | `pigger:user:1:categories` |
| `pigger:user:<userId>:accounts` | String (JSON) | 1h | Cache das contas/cartões do usuário | `pigger:user:1:accounts` |
| `pigger:user:<userId>:tx:<queryHash>` | String (JSON) | 60s | Cache de extratos paginados/filtrados | `pigger:user:1:tx:active:2026-11` |
| `pigger:public:enums` | String (JSON) | 1h | Contratos públicos de ENUMs e ícones/cores de personalização | `pigger:public:enums` |
| `pigger:ratelimit:<ip>:<route>` | Integer | 60s | Contador de rate limiting por janela | `pigger:ratelimit:198.89.99.42:login` |
| `pigger:token:refresh:<tokenHash>` | String | 7d | Validação de blacklist e rotação de refresh token | `pigger:token:refresh:a1b2c3d4...` |

---

## 3. Modelo de Dados de Sessão (JSON com Timestamp Numérico)

### Estrutura do Payload:
```json
{
  "userId": 1,
  "username": "lucas",
  "sessionId": "7c3de013-fd6e-4aea-bdc0-ca38b74de90a",
  "ip": "198.89.99.42",
  "fastLogin": true,
  "expiresAt": 1794574000000,
  "loginTime": 1793969200000
}
```

### Exemplo Canônico de Escrita (com TTL):
```typescript
import { redis } from '../database/redis.js';

export async function storeSession(
  sessionId: string,
  userId: number,
  username: string,
  clientIp: string,
  fastLogin: boolean
): Promise<void> {
  const now = Date.now();
  const durationHours = fastLogin ? 24 * 7 : 24;
  const ttlSeconds = durationHours * 3600;
  const expiresAt = now + ttlSeconds * 1000;

  const payload = JSON.stringify({
    userId,
    username,
    sessionId,
    ip: clientIp,
    fastLogin,
    expiresAt,
    loginTime: now,
  });

  /* Gravação atômica com expiração */
  await redis.set(`pigger:session:${sessionId}`, payload, 'EX', ttlSeconds);
}
```

### Exemplo Canônico de Leitura & Validação com Fallback:
```typescript
import { redis } from '../database/redis.js';
import { dbPool } from '../database/postgres.js';

export async function validateSession(sessionId: string): Promise<boolean> {
  /* 1. Tenta validar no Redis (<1ms) */
  try {
    const raw = await redis.get(`pigger:session:${sessionId}`);
    if (raw) {
      const data = JSON.parse(raw);
      if (data.expiresAt && data.expiresAt > Date.now()) {
        return true;
      }
      /* Se expirou, limpa chave no Redis */
      await redis.del(`pigger:session:${sessionId}`);
      return false;
    }
  } catch (err) {
    console.warn('⚠️ Falha ao ler do Redis. Executando fallback para PostgreSQL...');
  }

  /* 2. Fallback resiliente no PostgreSQL */
  const result = await dbPool.query(
    `SELECT id FROM users_sessions WHERE id = $1 AND status = 'active' AND expires_at > $2`,
    [sessionId, Date.now()]
  );

  return result.rows.length > 0;
}
```

### Invalidação Atômica (Logout):
```typescript
export async function revokeSession(sessionId: string): Promise<void> {
  /* Exclusão da chave invalida instantaneamente a sessão */
  await redis.del(`pigger:session:${sessionId}`);
}
```

---

## 4. Configuração Resiliente do Cliente `ioredis`

O cliente Redis do Pigger deve usar **lazy connection** e **estratégia de retentativas finitas** para evitar travamentos de requisições:

```typescript
import { Redis } from 'ioredis';
import { env } from '../config/env.js';

export const redis = new Redis(env.REDIS_URL, {
  maxRetriesPerRequest: 2,
  enableReadyCheck: true,
  lazyConnect: true,
  retryStrategy(times) {
    if (times > 3) {
      console.warn('⚠️ Redis inacessível após 3 tentativas. Operando em modo degradado sem cache.');
      return null; /* Cancela loop infinito */
    }
    return Math.min(times * 100, 1000);
  },
});
```

---

## 5. Anti-Patterns (O que NUNCA fazer)

- ❌ **NUNCA use `KEYS *`**: Bloqueia a thread principal do Redis e causa latência extrema. Use `SCAN` se precisar iterar.
- ❌ **NUNCA salve chaves sem namespace**: Chaves soltas como `session:123` geram colisão e poluição no cluster. Use sempre `pigger:session:123`.
- ❌ **NUNCA salve timestamps como string ISO**: Datas como `"2026-11-06T12:00:00Z"` consomem mais memória e exigem parsing complexo. Use sempre `Date.now()`.
- ❌ **NUNCA dê crash na aplicação se o Redis falhar**: Redis é cache e aceleração; a fonte da verdade relacional é o PostgreSQL. Trate exceções com `try/catch` e degrade com elegância.

---

## 6. Invalidação Síncrona de Cache com SCAN + PIPELINE DEL

Em rotas mutadoras (`POST`, `PATCH`, `DELETE` de lançamentos, categorias, contas ou preferências), o cache do usuário deve ser invalidado **de forma síncrona (`await`) antes de responder ao cliente**, evitando leituras defasadas logo após uma edição ou exclusão:

1. Para chaves exatas (`pigger:user:<userId>:preferences`, `:categories`, `:accounts`), execute `await redis.del(key)`.
2. Para chaves prefixadas de listagens (`pigger:user:<userId>:tx:*`), itere com cursor `SCAN` (`MATCH`, `COUNT 100`) — nunca `KEYS` — e remova em lote via `pipeline.del(...)`.
3. Proteja toda a invalidação no circuit breaker/try-catch para que uma indisponibilidade do Redis nunca aborte a transação confirmada no PostgreSQL.

