# Setup Completo - Módulo AI Core ✅

## Status das Migrações

✅ **Migrações executadas com sucesso!**

### Tabelas Criadas

1. **ai_core_configs**
   - Armazena configurações do módulo
   - Campos: key, value, value_type, description
   - Índice único em `key`

2. **ai_core_analyses**
   - Armazena histórico de análises
   - Campos: project_id, user_id, analysis_type, result, context_data, expires_at
   - Índices otimizados para busca rápida

### Configurações Padrão

As seguintes configurações foram criadas automaticamente:

| Key | Value | Type |
|-----|-------|------|
| `enabled` | `true` | boolean |
| `ollama_url` | `http://localhost:11434` | string |
| `ollama_model` | `qwen2:7b` | string |
| `cache_enabled` | `true` | boolean |
| `cache_ttl` | `3600` | integer |

## Verificação

### 1. Tabelas no Banco
```sql
SELECT COUNT(*) FROM ai_core_configs;  -- Deve retornar 5
SELECT COUNT(*) FROM ai_core_analyses; -- Deve retornar 0 (vazio inicialmente)
```

### 2. Configurações
```ruby
# Via Rails console
AiCore::AiConfig.enabled?        # => true
AiCore::AiConfig.ollama_url      # => "http://localhost:11434"
AiCore::AiConfig.ollama_model    # => "qwen2:7b"
AiCore::AiConfig.cache_enabled?  # => true
AiCore::AiConfig.cache_ttl       # => 3600
```

### 3. Health Check do Ollama
```ruby
# Via Rails console
AiCore::OllamaClientService.new.health_check
# => true (se Ollama estiver rodando)
# => false (se Ollama não estiver rodando)
```

## Próximos Passos

### 1. Instalar e Configurar Ollama (se necessário)

```bash
# Instalar Ollama
curl -fsSL https://ollama.ai/install.sh | sh

# Baixar modelo
ollama pull qwen2:7b

# Verificar se está rodando
curl http://localhost:11434/api/tags
```

### 2. Testar Funcionalidades

#### Via API (requer autenticação)
```bash
# Análise de Riscos
curl -H "Authorization: Bearer TOKEN" \
  http://localhost:3000/ai_core/suggestions?project_id=1&type=risk

# Análise de Progresso
curl -H "Authorization: Bearer TOKEN" \
  http://localhost:3000/ai_core/suggestions?project_id=1&type=progress

# Sugestões de Tarefas
curl -H "Authorization: Bearer TOKEN" \
  http://localhost:3000/ai_core/suggestions?project_id=1&type=task_suggestion
```

#### Via Interface Web
1. Acessar um projeto
2. Ir para menu "Sugestões de IA" (se módulo estiver habilitado no projeto)
3. Ou acessar diretamente: `/projects/:id/ai`

### 3. Configurar Módulo no Projeto

O módulo precisa estar habilitado no projeto:

1. Ir em **Configurações do Projeto** → **Módulos**
2. Marcar **"IA Core"**
3. Salvar

### 4. Permissões

Usuários precisam da permissão `view_ai_suggestions` no projeto para acessar.

## Troubleshooting

### Erro: "AI Core está desabilitado"
```ruby
AiCore::AiConfig.set('enabled', 'true', value_type: 'boolean')
```

### Erro: "Falha ao conectar com Ollama"
1. Verificar se Ollama está rodando: `curl http://localhost:11434/api/tags`
2. Verificar URL configurada: `AiCore::AiConfig.ollama_url`
3. Verificar modelo: `AiCore::AiConfig.ollama_model`
4. Iniciar Ollama se necessário: `ollama serve`

### Erro: "Modelo não encontrado"
```bash
ollama pull qwen2:7b
```

### Cache não funciona
1. Verificar se cache está habilitado: `AiCore::AiConfig.cache_enabled?`
2. Verificar TTL: `AiCore::AiConfig.cache_ttl`
3. Limpar cache manualmente:
```ruby
AiCore::AiAnalysis.where('expires_at < ?', Time.current).delete_all
```

## Status Final

✅ Migrações executadas
✅ Tabelas criadas
✅ Configurações padrão inseridas
✅ Módulo pronto para uso
⚠️ Ollama precisa estar rodando para funcionalidades de IA

## Comandos Úteis

```ruby
# Ver todas as configurações
AiCore::AiConfig.all.each { |c| puts "#{c.key}: #{c.value}" }

# Atualizar configuração
AiCore::AiConfig.set('ollama_url', 'http://novo-url:11434', value_type: 'string')

# Ver análises em cache
AiCore::AiAnalysis.count
AiCore::AiAnalysis.recent.limit(10)

# Limpar cache expirado
AiCore::AiAnalysis.where('expires_at < ?', Time.current).delete_all
```




