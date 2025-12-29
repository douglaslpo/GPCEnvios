# Changelog - AI Core Module

## [2.0.0] - 2025-12-26

### Adicionado
- Sistema de configuração flexível (AiConfig model)
- Sistema de cache com histórico de análises (AiAnalysis model)
- Tratamento de erros robusto (ErrorHandling concern)
- Módulo de cache reutilizável (Cacheable concern)
- Novo serviço: TaskSuggestionService (sugestões de tarefas)
- Novo serviço: ProgressAnalysisService (análise de progresso)
- Controller de configuração (ConfigController)
- Novos prompts: TaskSuggestionPrompt, ProgressAnalysisPrompt
- Componentes frontend: ProgressAnalysisComponent, TaskSuggestionsComponent
- Interface de abas no frontend
- Health check do Ollama
- Documentação completa (README.md)
- Migrações para tabelas de configuração e análises

### Melhorado
- OllamaClientService: melhor tratamento de erros, timeout, validação
- RiskAnalysisService: cache, validação de resposta, mais métricas
- ProjectRiskAnalysisPrompt: mais contexto e métricas
- BasePrompt: melhor tratamento de erros
- SuggestionsController: suporte a múltiplos tipos de análise
- AiService (frontend): novos métodos para todas as funcionalidades
- AiCorePageComponent: interface com abas e status do serviço

### Corrigido
- Tratamento de erros de conexão
- Validação de respostas JSON
- Parsing de respostas da IA

## [1.0.0] - Versão Inicial

### Funcionalidades
- Análise básica de riscos de projeto
- Integração com Ollama
- Componente frontend básico

