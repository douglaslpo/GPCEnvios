# Menu Sidebar - AI Core

## Configuração Implementada

### 1. Menu no Sidebar do Projeto

O menu "AI Suggestions" foi adicionado ao sidebar do projeto com as seguintes características:

- **Posição**: Antes do menu "Settings" (usando `before: :settings`)
- **Ícone**: `icon-lightbulb` (lâmpada)
- **Caption**: "AI Suggestions" (traduzível)
- **Condição**: Aparece apenas se:
  - O módulo `ai_core` estiver habilitado no projeto
  - O usuário tiver permissão `view_ai_suggestions`

### 2. Controller

**Arquivo**: `modules/ai_core/app/controllers/ai_core/pages_controller.rb`

- Serve a página Angular com layout correto
- Verifica permissões antes de exibir
- Encontra o projeto pelo `project_id`

### 3. Rotas

**Rails** (`modules/ai_core/config/routes.rb`):
```ruby
get '/ai(/*state)', to: 'ai_core/pages#show', as: :ai_core
```

**Angular** (`frontend/src/app/features/ai-core/ai-core.routes.ts`):
- Rota relativa ao parent `optional_project`
- Carrega o componente `AiCorePageComponent`

### 4. Traduções

**Inglês** (`config/locales/en.yml`):
- `label_ai_suggestions`: "AI Suggestions"
- `label_ai_core`: "AI Core"
- `label_risk_analysis`: "Risk Analysis"
- `label_progress_analysis`: "Progress Analysis"
- `label_task_suggestions`: "Task Suggestions"

**Português** (`config/locales/pt-BR.yml`):
- `label_ai_suggestions`: "Sugestões de IA"
- `label_ai_core`: "IA Core"
- `label_risk_analysis`: "Análise de Riscos"
- `label_progress_analysis`: "Análise de Progresso"
- `label_task_suggestions`: "Sugestões de Tarefas"

## Como Funciona

1. **Usuário acessa projeto** → Sidebar mostra menu "AI Suggestions" (se módulo habilitado e usuário tem permissão)
2. **Usuário clica no menu** → Navega para `/projects/:project_id/ai`
3. **Rails recebe requisição** → `PagesController#show` renderiza layout Angular
4. **Angular carrega** → UI-Router detecta rota `/ai` e carrega `AiCorePageComponent`
5. **Componente exibe** → Página com abas (Riscos, Progresso, Sugestões)

## Páginas Disponíveis

A página principal (`AiCorePageComponent`) contém 3 abas:

1. **Análise de Riscos** (`risk`)
   - Componente: `op-risk-analysis`
   - Endpoint: `/ai_core/suggestions?type=risk`

2. **Análise de Progresso** (`progress`)
   - Componente: `op-progress-analysis`
   - Endpoint: `/ai_core/suggestions?type=progress`

3. **Sugestões de Tarefas** (`tasks`)
   - Componente: `op-task-suggestions`
   - Endpoint: `/ai_core/suggestions?type=task_suggestion`

## Verificação

Para verificar se está funcionando:

1. Acesse um projeto que tenha o módulo AI Core habilitado
2. Verifique se o menu "AI Suggestions" aparece no sidebar
3. Clique no menu e verifique se a página carrega corretamente
4. Teste cada aba para verificar se os dados são carregados

## Troubleshooting

### Menu não aparece
- Verifique se o módulo está habilitado: `rake ai_core:status`
- Verifique se o usuário tem permissão: `view_ai_suggestions`
- Verifique se o projeto está ativo

### Página não carrega
- Verifique as rotas: `rake routes | grep ai`
- Verifique o console do navegador para erros
- Verifique se o frontend está compilado

### Erro 404
- Verifique se o controller existe: `modules/ai_core/app/controllers/ai_core/pages_controller.rb`
- Verifique se as rotas estão corretas em `config/routes.rb`




