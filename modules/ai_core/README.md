# Módulo AI Core - OpenProject

Módulo de inteligência artificial integrado ao OpenProject, utilizando Ollama para análises e sugestões inteligentes.

## 🚀 Funcionalidades

### 1. Análise de Riscos
Identifica riscos potenciais do projeto baseado em métricas e contexto.

**Endpoint**: `GET /ai_core/suggestions?project_id=1&type=risk`

### 2. Análise de Progresso
Analisa o progresso do projeto, identificando marcos, gargalos e recomendações.

**Endpoint**: `GET /ai_core/suggestions?project_id=1&type=progress`

### 3. Sugestões de Tarefas
Gera sugestões inteligentes de tarefas baseadas no contexto do projeto ou work package.

**Endpoint**: `GET /ai_core/suggestions?project_id=1&type=task_suggestion&work_package_id=5`

## 📋 Requisitos

- OpenProject >= 12.0.0
- Ollama instalado e rodando (padrão: http://localhost:11434)
- Modelo Ollama configurado (padrão: qwen2:7b)

## 🔧 Instalação

1. **Executar migrações**:
```bash
bundle exec rails db:migrate
```

2. **Configurar Ollama**:
```bash
# Instalar Ollama (se necessário)
curl -fsSL https://ollama.ai/install.sh | sh

# Baixar modelo
ollama pull qwen2:7b
```

3. **Configurar módulo** (via Rails console ou API):
```ruby
AiCore::AiConfig.set('enabled', 'true', value_type: 'boolean')
AiCore::AiConfig.set('ollama_url', 'http://localhost:11434', value_type: 'string')
AiCore::AiConfig.set('ollama_model', 'qwen2:7b', value_type: 'string')
```

## ⚙️ Configuração

### Via API (Admin)
```
GET /ai_core/config - Ver configuração
PUT /ai_core/config - Atualizar configuração
```

### Via Rails Console
```ruby
# Habilitar/desabilitar
AiCore::AiConfig.set('enabled', 'true', value_type: 'boolean')

# Configurar Ollama
AiCore::AiConfig.set('ollama_url', 'http://localhost:11434', value_type: 'string')
AiCore::AiConfig.set('ollama_model', 'qwen2:7b', value_type: 'string')

# Configurar cache
AiCore::AiConfig.set('cache_enabled', 'true', value_type: 'boolean')
AiCore::AiConfig.set('cache_ttl', 3600, value_type: 'integer') # 1 hora
```

## 📊 Cache

O módulo utiliza cache para otimizar performance:
- Análises são cacheadas por padrão (1 hora)
- Cache pode ser desabilitado via parâmetro `cache=false`
- Cache é invalidado automaticamente quando expira

## 🔌 API

### Endpoints

#### Análise de Riscos
```
GET /ai_core/suggestions?project_id=1&type=risk&cache=true
```

#### Análise de Progresso
```
GET /ai_core/suggestions?project_id=1&type=progress&cache=true
```

#### Sugestões de Tarefas
```
GET /ai_core/suggestions?project_id=1&type=task_suggestion&work_package_id=5&cache=true
```

#### Configuração
```
GET /ai_core/config
PUT /ai_core/config
```

## 🏗️ Arquitetura

```
ai_core/
├── app/
│   ├── controllers/     # Controllers REST
│   ├── services/        # Serviços de IA
│   ├── models/          # Models (Config, Analysis)
│   ├── prompts/         # Templates de prompts
│   └── concerns/       # Concerns reutilizáveis
├── db/migrate/          # Migrações
└── config/               # Configurações
```

## 🧪 Desenvolvimento

### Executar testes
```bash
bundle exec rspec spec/modules/ai_core
```

### Verificar saúde do Ollama
```ruby
AiCore::OllamaClientService.new.health_check
```

## 📝 Logs

Logs são registrados em:
- `Rails.logger` para erros e informações
- Tabela `ai_core_analyses` para histórico

## 🔒 Permissões

- `view_ai_suggestions` - Ver sugestões de IA (nível projeto)
- Admin - Configurar módulo

## 🐛 Troubleshooting

### Ollama não conecta
1. Verificar se Ollama está rodando: `curl http://localhost:11434/api/tags`
2. Verificar configuração: `AiCore::AiConfig.ollama_url`
3. Verificar modelo: `AiCore::AiConfig.ollama_model`

### Cache não funciona
1. Verificar se cache está habilitado: `AiCore::AiConfig.cache_enabled?`
2. Verificar migrações: `rails db:migrate:status`

### Erros de JSON
1. Verificar logs do Rails
2. Verificar resposta do Ollama
3. Verificar formato do prompt

## 📚 Documentação Adicional

Ver `PLANO_MELHORIAS.md` para roadmap de melhorias futuras.

