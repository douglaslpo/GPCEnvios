# Memória do Projeto - OpenProject (GPCEnvios)

## Status Atual
- **Backend Rails**: ✅ Rodando na porta 3000 (Puma com workers)
- **Frontend Angular**: ✅ Rodando na porta 4200 (com correção OpenSSL aplicada)
- **Banco de Dados**: PostgreSQL (openproject_development)
- **Ambiente**: Development
- **Health Check**: ✅ Backend respondendo corretamente (`/health_check` retorna 200)
- **Webpack Dev Server**: ✅ Hot reload funcionando (sockjs-node)
- **Proxy API**: ✅ Configurado para redirecionar `/api/*` para `http://localhost:3000`
- **Correções Aplicadas**: 
  - ✅ Adicionado `NODE_OPTIONS=--openssl-legacy-provider` nos scripts npm (compatibilidade Node.js 17+)
  - ✅ Corrigidos caminhos de logs na documentação
  - ✅ Servidor Angular iniciado e funcionando

## Arquitetura

### Stack Tecnológico
- **Backend**: Ruby 3.1.2, Rails 6.1.3, Puma
- **Frontend**: Angular 12.2.6, TypeScript 4.2.4
- **Banco**: PostgreSQL
- **Servidor Web**: Puma (modo cluster com workers)

### Estrutura de Diretórios Principais
```
/app
  /controllers    - Controllers Rails (94 arquivos)
  /models         - Models (594 arquivos)
  /services       - Services (208 arquivos)
  /views          - Views ERB (401 arquivos)
  /workers        - Background jobs (45 arquivos)
  /cells          - View components (41 arquivos)
  /contracts      - Form objects (89 arquivos)

/frontend
  /src/app        - Aplicação Angular principal
  /src/locales    - Traduções (i18n)

/modules          - Módulos/plugins do OpenProject
/config           - Configurações Rails
/db/migrate       - Migrações (206 arquivos)
/spec             - Testes RSpec
```

## Endpoints Principais

### Backend (Rails)
- **Root**: `http://localhost:3000/` → Homescreen
- **Health Check**: `GET /health_check` → Status da aplicação
- **API Docs**: `GET /api/docs` → Documentação da API
- **API v3**: `GET /api/v3/*` → API REST principal
- **Login**: `GET/POST /login` → Autenticação
- **Work Packages**: `/work_packages` → Gerenciamento de tarefas
- **Projects**: `/projects` → Gerenciamento de projetos

### Frontend (Angular)
- **Dev Server**: `http://localhost:4200/`
- **Assets**: `http://localhost:4200/assets/frontend/*`

## Como Rodar

### Backend
```bash
# Opção 1: Via Procfile.dev (Foreman)
foreman start -f Procfile.dev

# Opção 2: Manual
bundle exec rails server -p 3000

# Opção 3: Puma direto
bundle exec puma -C config/puma.rb
```

### Frontend
```bash
cd frontend
npm run serve
# ou
npm run serve:test  # para ambiente de teste
```

### Ambos (Recomendado)
```bash
foreman start -f Procfile.dev
```

## Configurações Importantes

### Database (config/database.yml)
- **Adapter**: postgresql
- **Database**: openproject_development
- **Host**: 127.0.0.1
- **Port**: 5432 (padrão PostgreSQL)

### Frontend Asset Helper
- **Proxy padrão**: `http://localhost:4200`
- **Variável de ambiente**: `OPENPROJECT_CLI_PROXY`
- **Desabilitar proxy**: `OPENPROJECT_DISABLE_DEV_ASSET_PROXY=true`

### Puma (config/puma.rb)
- **Porta**: 3000 (ou variável `PORT`)
- **Workers**: Configurado via `OpenProject::Configuration.web_workers`
- **Threads**: Mínimo e máximo configuráveis

## Comandos Úteis

### Rails
```bash
# Console
bundle exec rails console

# Migrações
bundle exec rails db:migrate
bundle exec rails db:seed

# Testes
bundle exec rspec
bundle exec rake spec

# Rotas
bundle exec rails routes | grep work_packages
```

### Frontend
```bash
cd frontend

# Build produção
npm run build

# Testes
npm test
npm run test:watch

# Lint
npm run lint
npm run lint:fix
```

## Módulos/Plugins Principais
- `ai_core` - Core de IA
- `backlogs` - Backlogs/Scrum
- `boards` - Quadros Kanban
- `budgets` - Orçamentos
- `costs` - Custos
- `github_integration` - Integração GitHub
- `work_packages` - Pacotes de trabalho (tarefas)

## Padrões e Convenções

### Backend
- **Controllers**: RESTful, namespaced por módulo
- **Services**: Lógica de negócio isolada
- **Contracts**: Validação de formulários (Dry-Validation)
- **Workers**: Background jobs (DelayedJob)

### Frontend
- **Routing**: UI-Router (Angular)
- **State Management**: Akita + ReactiveStates
- **Components**: Angular Components + Cells (Rails)
- **API**: HAL JSON (Hypertext Application Language)

## Troubleshooting

### Backend não inicia
- Verificar PostgreSQL rodando: `sudo systemctl status postgresql`
- Verificar database existe: `rails db:create`
- Verificar migrations: `rails db:migrate`
- Verificar logs: `tail -f log/development.log` (no diretório raiz do projeto)

### Frontend não carrega
- Verificar node_modules: `cd frontend && npm install`
- Verificar porta 4200 livre: `lsof -i :4200`
- **Erro OpenSSL (Node.js 17+)**: Scripts já incluem `NODE_OPTIONS=--openssl-legacy-provider`
- Se ainda falhar, verificar versão Node: `node --version` (recomendado: Node 16-18)
- **ERR_CONNECTION_REFUSED (sockjs-node)**: Servidor Angular não está rodando. Iniciar com `cd frontend && npm run serve`
- **504 Gateway Timeout (API)**: Verificar se backend está rodando na porta 3000 e se proxy está configurado
- **404 Avatar**: Normal se usuário não tem avatar configurado (fallback para Gravatar)

### Assets não carregam
- Verificar proxy configurado corretamente
- Verificar `FrontendAssetHelper.assets_proxied?` retorna true em dev
- Build produção: `cd frontend && npm run build`

## Status do Banco de Dados

### Conexão
- **Status**: ✅ Conectado e funcionando
- **PostgreSQL**: Aceitando conexões na porta 5432
- **Database**: `openproject_development`
- **Schema Version**: 20211105142202

### Estatísticas
- **Total de Tabelas**: 118 tabelas
- **Usuários**: 8 usuários cadastrados
- **Projetos**: 6 projetos ativos
- **Work Packages**: 33 pacotes de trabalho
- **Settings**: 127 configurações

### Tabelas Principais
- `users` - Usuários do sistema
- `projects` - Projetos
- `work_packages` - Pacotes de trabalho (tarefas)
- `settings` - Configurações do sistema
- `attachments` - Anexos
- `journals` - Histórico de alterações

### Verificação de Saúde
```bash
# Health Check Básico
curl http://localhost:3000/health_check

# Health Check Completo
curl http://localhost:3000/health_checks/all

# Verificar PostgreSQL
pg_isready -h 127.0.0.1 -p 5432

# Conectar ao banco
PGPASSWORD=root psql -h 127.0.0.1 -U postgres -d openproject_development
```

## Avisos do Health Check
- ⚠️ **Delayed Jobs**: 12 jobs aguardando execução (normal em dev)
- ⚠️ **Mail Server**: SMTP não configurado (localhost:25) - normal em dev

## Módulo AI Core

### Status
- ✅ Módulo completamente reestruturado e melhorado
- ✅ Sistema de configuração implementado
- ✅ Cache de resultados implementado
- ✅ 3 tipos de análises disponíveis (risco, progresso, sugestões)
- ✅ Frontend com interface de abas
- ✅ Tratamento de erros robusto
- ✅ Documentação completa

### Funcionalidades
1. **Análise de Riscos**: Identifica riscos do projeto
2. **Análise de Progresso**: Analisa progresso e marcos
3. **Sugestões de Tarefas**: Gera sugestões inteligentes

### Endpoints
- `GET /ai_core/suggestions?project_id=1&type=risk`
- `GET /ai_core/suggestions?project_id=1&type=progress`
- `GET /ai_core/suggestions?project_id=1&type=task_suggestion`
- `GET /ai_core/config` (admin)
- `PUT /ai_core/config` (admin)

### Configuração
```ruby
# Via Rails console
AiCore::AiConfig.set('enabled', 'true', value_type: 'boolean')
AiCore::AiConfig.set('ollama_url', 'http://localhost:11434', value_type: 'string')
AiCore::AiConfig.set('ollama_model', 'qwen2:7b', value_type: 'string')
```

### Migrações
- ✅ **Executadas com sucesso**: Tabelas `ai_core_configs` e `ai_core_analyses` criadas
- ✅ **Configurações padrão**: 5 configurações inseridas automaticamente
  - `enabled`: true
  - `ollama_url`: http://localhost:11434
  - `ollama_model`: qwen2:7b
  - `cache_enabled`: true
  - `cache_ttl`: 3600
- ✅ **Status**: Módulo pronto para uso (requer Ollama rodando para funcionalidades de IA)

### Verificação Rápida
```ruby
# Rails console
AiCore::AiConfig.count  # => 5 ✅
AiCore::AiConfig.enabled?  # => true ✅
AiCore::OllamaClientService.new.health_check  # => true/false
```

### Status das Migrações
- ✅ **Migrações executadas**: 2 migrações aplicadas com sucesso
- ✅ **Tabelas criadas**: `ai_core_configs` e `ai_core_analyses`
- ✅ **Configurações**: 5 configurações padrão inseridas
- ✅ **Ollama**: Rodando e modelo `qwen2:7b` disponível
- ✅ **Rotas**: Configuradas e funcionais

### Configuração de Projetos e Permissões
- ✅ **Módulo habilitado em todos os projetos**: 6 de 6 projetos ativos
- ✅ **Permissão adicionada a todos os roles**: Todos os roles (customizados e builtin) têm `view_ai_suggestions`

**Comando para reconfigurar**:
```bash
rake ai_core:setup_all  # Habilita módulo e permissões
rake ai_core:status     # Mostra status atual
```

### Menu Sidebar
- ✅ **Menu adicionado**: "AI Suggestions" aparece no sidebar do projeto
- ✅ **Controller criado**: `PagesController` serve a página Angular
- ✅ **Rotas configuradas**: Rails e Angular
- ✅ **Traduções**: Inglês e Português
- ✅ **Posicionamento**: Menu aparece antes de "Settings"

**Localização**: Sidebar do projeto → "AI Suggestions" (ícone de lâmpada)

### Páginas Disponíveis
A página principal contém 3 abas:
1. **Análise de Riscos** - Identifica riscos do projeto
2. **Análise de Progresso** - Analisa progresso e marcos
3. **Sugestões de Tarefas** - Gera sugestões inteligentes

### Próximos Passos
1. ✅ Módulo habilitado em todos os projetos
2. ✅ Permissões configuradas para todos os roles
3. ✅ Menu adicionado ao sidebar
4. Testar funcionalidades acessando um projeto e clicando em "AI Suggestions"

## Próximas Ações
- [x] Verificar se frontend iniciou completamente
- [x] Testar acesso à aplicação completa
- [x] Verificar backend e banco de dados
- [x] Melhorar módulo AI Core
- [ ] Executar migrações do AI Core
- [ ] Testar funcionalidades do AI Core

---
**Última atualização**: 2025-12-26
**Versão**: OpenProject (fork customizado - GPCEnvios)

