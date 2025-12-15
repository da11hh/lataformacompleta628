# ExecutiveAI Pro - Guia Completo Replit

## IMPORTAÇÃO RÁPIDA (Leia Primeiro!)

### Para economizar créditos após importar do GitHub:

```bash
# OPÇÃO 1: Setup Rápido (RECOMENDADO - um único comando!)
bash scripts/setup-rapido.sh

# OPÇÃO 2: Setup Manual (se preferir mais controle)
bash scripts/restaurar-apos-importar.sh

# Configure secrets na aba Secrets do Replit:
#    - JWT_SECRET (gere com: openssl rand -base64 32) - auto-gerado se não existir
#    - TOKEN_ID e CHAVE_TOKEN (opcional, para BigDataCorp)
#    - SUPABASE_MASTER_URL e SUPABASE_MASTER_SERVICE_ROLE_KEY (opcional)

# Inicie o servidor
npm run dev
```

**Login padrão:** admin@example.com (senha gerada nos logs)

---

## Visão Geral

ExecutiveAI Pro é uma plataforma multi-tenant SaaS para gestão de leads, formulários, CPF compliance, e integração com WhatsApp Business. Inclui dashboard executivo, label designer estilo Canva, e sistema de formulários com URLs públicas.

## Arquitetura

| Componente | Tecnologia |
|------------|------------|
| Frontend | React 18 + Vite + TypeScript |
| Backend | Express.js + TypeScript |
| Database | PostgreSQL (Replit/Neon) + Drizzle ORM |
| UI | TailwindCSS + shadcn/ui + Radix UI |
| State | TanStack Query + Zustand |

## Estrutura de Diretórios

```
├── server/               # Backend Express
│   ├── index.ts          # Entry point (porta 5000)
│   ├── routes/           # Rotas da API
│   ├── lib/              # Serviços (BigDataCorp, Supabase, etc)
│   ├── middleware/       # Auth, cache, rate limit
│   └── formularios/      # Sistema de formulários
├── src/                  # Frontend React
│   ├── App.tsx           # Componente principal
│   ├── components/       # Componentes reutilizáveis
│   ├── features/         # Features por domínio
│   └── lib/              # Utilitários
├── shared/               # Código compartilhado
│   └── db-schema.ts      # Schema Drizzle ORM (46+ tabelas)
├── scripts/              # Scripts de utilidade
│   ├── setup-rapido.sh            # Setup em um comando (RECOMENDADO)
│   ├── limpar-antes-exportar.sh   # Antes de exportar
│   └── restaurar-apos-importar.sh # Após importar
├── vite.config.ts        # Vite (host: 0.0.0.0, port: 5000, allowedHosts: all)
├── drizzle.config.ts     # Drizzle ORM config
├── start.sh              # Script de inicialização
└── package.json          # Dependências NPM
```

## Configuração do Ambiente

### Workflow Configurado
```yaml
Nome: Start application
Comando: bash start.sh
Porta: 5000
Tipo: webview
```

### Vite (Já Configurado)
- `host: "0.0.0.0"` - Permite acesso externo
- `port: 5000` - Porta padrão Replit
- `allowedHosts: ['all']` - Aceita proxy do Replit
- HMR configurado para REPLIT_DEV_DOMAIN

## Secrets e Variáveis de Ambiente

### Obrigatórios
| Secret | Descrição | Como Obter |
|--------|-----------|------------|
| `JWT_SECRET` | Tokens de autenticação | `openssl rand -base64 32` |
| `DATABASE_URL` | Banco PostgreSQL | Criado automaticamente pelo Replit |

### Opcionais (Funcionalidades Avançadas)
| Secret | Descrição | Serviço |
|--------|-----------|---------|
| `TOKEN_ID` | ID token API | BigDataCorp |
| `CHAVE_TOKEN` | Chave de acesso | BigDataCorp |
| `SUPABASE_MASTER_URL` | URL do projeto | Supabase Master |
| `SUPABASE_MASTER_SERVICE_ROLE_KEY` | Service role key | Supabase Master |
| `REACT_APP_SUPABASE_URL` | URL Supabase cliente | Supabase |
| `REACT_APP_SUPABASE_ANON_KEY` | Chave anon | Supabase |
| `REDIS_URL` | Cache Redis | Upstash |
| `EVOLUTION_API_URL` | URL Evolution | WhatsApp |
| `EVOLUTION_API_KEY` | API key | WhatsApp |
| `SENTRY_DSN` | Monitoramento | Sentry |

## Comandos NPM

```bash
npm run dev          # Servidor desenvolvimento (Express + Vite)
npm run build        # Build de produção
npm run start        # Servidor produção (após build)
npm run db:push      # Sincroniza schema com banco
npm run lint         # Verifica erros de código
```

## Banco de Dados

### Tabelas Principais (46+ criadas automaticamente)
- `users`, `tenants`, `sessions` - Autenticação
- `leads`, `lead_activities`, `lead_labels` - Pipeline
- `forms`, `form_submissions`, `form_tenant_mapping` - Formulários
- `whatsapp_labels` - Etiquetas (9 criadas automaticamente)
- `supabase_config` - Credenciais por tenant
- `products`, `inventory`, `orders` - Produtos

### Labels Padrão (Criadas Automaticamente)
| Label | Cor | Uso |
|-------|-----|-----|
| Contato inicial | Cinza | Novo contato |
| Formulário incompleto | Amarelo | Form iniciado |
| Aprovado formulário | Verde | Form aprovado |
| Reprovado formulário | Vermelho | Form reprovado |
| CPF aprovado | Rosa | CPF validado |
| CPF reprovado | Ciano | CPF com problemas |
| Marcação de reunião pendente | Laranja | Aguardando |
| Marcação de reunião completo | Azul | Agendado |
| Consultor | Roxo | Lead qualificado |

## Rotas Principais

### Páginas
| Rota | Descrição |
|------|-----------|
| `/` | Login |
| `/formulario` | Dashboard formulários |
| `/formulario/:company/form/:slug` | Formulário público |
| `/clientes` | Lista de leads |
| `/kanban` | Pipeline Kanban |
| `/consultar-cpf` | Consulta CPF |
| `/configuracoes` | Configurações |

### API
| Método | Rota | Descrição |
|--------|------|-----------|
| POST | `/api/auth/login` | Login |
| GET | `/api/auth/check-session` | Verificar sessão |
| GET | `/api/forms` | Listar formulários |
| POST | `/api/compliance/check` | Consultar CPF |

## Automações (Background Jobs)

| Job | Intervalo | Função |
|-----|-----------|--------|
| FormPoller | 2 min | Sincroniza submissions do Supabase |
| CPFPoller | 3 min | Atualiza status CPF nos leads |
| FormMappingSync | 5 min | Sincroniza mapeamento de formulários |

## Troubleshooting

| Problema | Solução |
|----------|---------|
| App não inicia | `npm run dev` ou reinicie workflow |
| Erro de banco | `npm run db:push` |
| Dependências faltando | `npm install` |
| Porta ocupada | Reinicie o Repl |
| Login não funciona | Verifique logs para senha gerada |
| Cannot find module | `rm -rf node_modules && npm install` |
| JWT_SECRET not set | Configure na aba Secrets |

## Exportação para GitHub

### Antes de Exportar (Economiza 95% dos créditos!)
```bash
bash scripts/limpar-antes-exportar.sh
git add .
git commit -m "Otimizado para export"
git push origin main
```

### Após Importar
```bash
bash scripts/restaurar-apos-importar.sh
# Configure secrets na aba Secrets
npm run dev
```

## Documentação Adicional

| Arquivo | Conteúdo |
|---------|----------|
| `FORMULARIOS_SYSTEM.md` | Sistema de formulários completo |
| `DOCUMENTATION.md` | Documentação técnica |
| `SECRETS_REQUIRED.md` | Detalhes de cada secret |
| `PRESERVACAO_COMPLETA_ESTADO.md` | Checklist de exportação |
| `GUIA_EXPORT_OTIMIZADO.md` | Passo a passo exportação |

## Sistema de Formulários (Notas Críticas)

- **Dados salvos em `form.questions`**, NÃO em `form.elements`
- Formato legado: cada pergunta = 1 página
- Formato moderno: `pageBreak` elements controlam paginação
- **4 arquivos devem ter lógica idêntica de cores:**
  - `FormPreview.tsx`, `FormularioPublico.tsx`, `PublicForm.tsx`, `TrackedPublicForm.tsx`
- Use `deriveDesignColors` de `src/features/formularios-platform/utils/deriveDesignColors.ts`

## Deployment

Configurado para autoscale:
- **Build:** `npm run build`
- **Run:** `npm run start`

---

**Última atualização:** December 2024

## Recent Setup Notes

- Application successfully imported from GitHub and running on Replit
- PostgreSQL database provisioned and migrations applied
- Express + Vite integrated server running on port 5000
- Multi-tenant authentication system active (open access mode without Supabase)
- Background job queues initialized for form sync, CPF polling, and automation
