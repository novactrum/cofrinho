# 🐷 Pigger - Gestão Financeira Pessoal & Economia Inteligente

[![Deploy Pigger to VPS](https://github.com/novactrum/pigger/actions/workflows/deploy.yml/badge.svg)](https://github.com/novactrum/pigger/actions/workflows/deploy.yml)

> O seu copiloto financeiro no iOS: controle seus gastos, estabeleça orçamentos, visualize gráficos analíticos e alcance suas metas de economia com total privacidade.

---

## ✨ Principais Funcionalidades

- **Controle de Gastos e Receitas**: Registro instantâneo (< 3 toques) de despesas e entradas, com seleção de categorias, formas de pagamento (PIX, Cartão, Dinheiro) e notas.
- **Tetos de Gastos & Orçamentos (Budgets)**: Defina quanto você pode gastar no mês geral e por categoria (Alimentação, Moradia, Transporte, Lazer, etc.), recebendo alertas visuais quando o limite se aproxima.
- **Gráficos Analíticos com Swift Charts**:
  - Gráfico Donut de distribuição de despesas por categoria.
  - Gráficos de barras e área com a evolução do fluxo de caixa e histórico mês a mês.
  - Indicadores de saúde financeira e taxa de economia.
- **Metas & Objetivos (Savings Goals)**: Crie metas virtuais para objetivos específicos (ex: Reserva de Emergência, Viagem de Férias, Carro Novo) e acompanhe o progresso de acumulação.
- **Privacidade Absoluta & Offline-First**: Todos os seus dados ficam salvos localmente no seu dispositivo via **SwiftData**, sem necessidade de criar conta e sem envio para servidores de terceiros.
- **Proteção Biométrica**: Bloqueio opcional com **Face ID / Touch ID** para que apenas você acerte seus dados financeiros.
- **Backend Cloud Opcional (Fastify & Redis/Postgres)**: API RESTful moderna com autenticação JWT, invalidação de sessões em Redis (< 1ms) e histórico seguro.

---

## 🛠️ Stack Tecnológica

### Frontend (iOS Native)
- **Linguagem**: Swift 6 (Strict Concurrency ativo).
- **Interface**: SwiftUI moderno (iOS 17+).
- **Persistência**: SwiftData offline-first.
- **Gráficos**: Apple Swift Charts (`SectorMark`, `BarMark`, `AreaMark`, `RuleMark`).
- **Segurança**: LocalAuthentication (`LAContext`).
- **Gerenciador de Projeto**: XcodeGen (`project.yml`).

### Backend & Cloud
- **Runtime & Framework**: Node.js 22 LTS, Fastify 5, Zod 3 (RFC 9457 Problem Details).
- **Cache & Sessões**: Redis 7 Alpine.
- **Banco Relacional**: PostgreSQL 16 Alpine.
- **Containerização**: Docker & Docker Compose.
- **CI/CD**: GitHub Actions com deploy contínuo para VPS (Host Ryzen).

---

## 🐳 Infraestrutura Docker & VPS

O projeto está configurado com stack Docker dedicada e isolada (`/opt/novactrum/products/pigger` na VPS `vps-novactrum`), garantindo isolamento total de portas e redes em relação ao `vcguide`, `mail` e `shoppingmaps`:

| Serviço | Porta no Host (VPS) | Porta Interna | Motivo / Isolamento |
| :--- | :---: | :---: | :--- |
| **Pigger API** | `127.0.0.1:3500` | `3000` | Exposta exclusivamente via Nginx + HTTPS em `https://pigger-api.novactrum.com.br` (`infra/nginx/api.conf.template`). |
| **Pigger Postgres** | `127.0.0.1:5435` | `5432` | Banco isolado (`pigger_network`), acessível apenas via loopback local. |
| **Pigger Redis** | `127.0.0.1:6382` | `6379` | Cache/sessões isolados com senha obrigatória (`pigger_network`). |

---

## 🚀 Como Executar o Projeto

### iOS App
1. Certifique-se de ter o Xcode 15+ ou 16+ instalado e o `xcodegen`:
   ```bash
   brew install xcodegen
   ```
2. Navegue até a pasta `ios`:
   ```bash
   cd pigger/ios
   ```
3. Gere o projeto do Xcode:
   ```bash
   xcodegen generate
   ```
4. Abra o projeto no Xcode:
   ```bash
   open Pigger.xcodeproj
   ```
5. Execute no Simulador ou no seu iPhone (`Cmd + R`).

### Backend Local
1. Suba o ambiente via Docker Compose:
   ```bash
   docker compose up -d
   ```
2. Ou instale e inicie localmente:
   ```bash
   cd backend
   npm install
   npm run dev
   ```
3. Acesse a documentação Swagger em desenvolvimento local: `http://localhost:3500/docs` (em produção, `ENABLE_SWAGGER=false` por padrão; API publicada via HTTPS em `https://pigger-api.novactrum.com.br`).
