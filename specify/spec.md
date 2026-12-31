# Especificação do Projeto: `pigger`

- **Projeto:** `products/pigger` (Produto B2C — Finanças Pessoais, Orçamentos e Economia Inteligente)
- **Status:** `Active`
- **Atualizado em:** `2026-12-31`
- **Spec Skill:** `novactrum-spec-workflow`

---

## 1. Problema a Resolver
Pessoas físicas precisam registrar receitas, despesas, contas, orçamentos e metas de forma rápida e confiável no iPhone, com sincronização em nuvem de baixa latência, histórico auditável de modificações e zero dependência de planilhas manuais.

## 2. Goals (Objetivos)
- Priorizar app **100% Native iOS First** (Swift / SwiftUI, iOS 17+, Swift 6 strict concurrency).
- Operar backend em nuvem (Fastify + PostgreSQL + Redis) com IDs incrementais (`BIGSERIAL`) e timestamps numéricos em Unix epoch ms (`BIGINT`).
- Separar claramente API pública (`/v1/public/*`: status, enums, catálogos de ícones/cores e telemetria de tempo cacheados no Redis) da API privada autenticada.
- Manter trilha de auditoria (`transaction_modifications`, `log_errors`) e deploy contínuo isolado na VPS.

## 3. Non-Goals (Fora de Escopo)
- Versionar segredos, credenciais de banco ou chaves de VPS (repositório público!).
- Armazenar strings ISO (`TIMESTAMPTZ`) no schema do Pigger (padrão próprio `BIGINT` epoch ms).
- Compartilhar banco ou rede Docker com o core administrativo da Novactrum.

## 4. Personas & Jornadas Principais
- **Usuário iOS:** acompanha saldo, lança transações, organiza categorias/contas, define orçamentos/metas e visualiza gráficos nativos.
- **Operador / Backend:** monitora saúde, erros em `log_errors`, cache Redis e integridade transacional.

## 5. Requisitos Funcionais & Não-Funcionais
- **RF-01 (CRUD Financeiro Auditável):** contas, categorias, transações, orçamentos e metas com transações seguras (`BEGIN`/`COMMIT`/`ROLLBACK`) e histórico em `transaction_modifications`.
- **RF-02 (Autonomia por Enums):** catálogos e enums servidos por `/v1/public/enums` com cache Redis (`pigger:public:enums`).
- **RF-03 (Cache & Circuit Breaker):** sessões em cache Redis (`< 1ms`) com invalidação segura (`SCAN + PIPELINE DEL`) e fallback não bloqueante.
- **RNF-01 (Swift 6 Strict Concurrency):** app nativo livre de data races.

## 6. Edge Cases & Modos de Falha
- **Indisponibilidade temporária do Redis:** circuit breaker evita derrubar a API e mantém operação via Postgres.
- **Falha parcial em transação financeira:** rollback atômico garante integridade de saldos.
- **Timeout no deploy SSH/SCP:** validar acesso e firewall/porta SSH do host de destino no workflow CI/CD.
- **Exclusão em cascata:** respeitar `delete_cascade_mode` configurado para não apagar dados indevidamente.

## 7. Segurança, Privacidade (LGPD) & Restrições
- Zero segredos ou tokens reais no repositório público. O Compose exige `POSTGRES_PASSWORD`, `REDIS_PASSWORD` e `JWT_SECRET` (`:?required`), sem senha default.
- Auditoria de autoria (`created_by_user_id`, `updated_by_user_id`) em registros críticos.
- Dados financeiros tratados com rigor de privacidade e integridade.

## 8. Critérios de Sucesso Mensuráveis
- [ ] Build/testes verdes no backend e compilação iOS sem erros de concorrência.
- [ ] Zero vazamento de credenciais no Git (repo público).
- [ ] `/v1/public/status` saudável e cache Redis operacional com circuit breaker testado.
