# frozen_string_literal: true

# Initialize default AI Core configurations
Rails.application.config.after_initialize do
  if ActiveRecord::Base.connection.table_exists?('ai_core_configs')
    # Set default configurations if they don't exist
    AiCore::AiConfig.set('enabled', 'true', value_type: 'boolean') unless AiCore::AiConfig.find_by(key: 'enabled')
    AiCore::AiConfig.set('ollama_url', 'http://localhost:11434', value_type: 'string') unless AiCore::AiConfig.find_by(key: 'ollama_url')
    AiCore::AiConfig.set('ollama_model', 'qwen2:7b', value_type: 'string') unless AiCore::AiConfig.find_by(key: 'ollama_model')
    AiCore::AiConfig.set('cache_enabled', 'true', value_type: 'boolean') unless AiCore::AiConfig.find_by(key: 'cache_enabled')
    AiCore::AiConfig.set('cache_ttl', 3600, value_type: 'integer') unless AiCore::AiConfig.find_by(key: 'cache_ttl')
  end
rescue ActiveRecord::StatementInvalid => e
  Rails.logger.warn("AI Core: Could not initialize default configs (migrations may not have run): #{e.message}")
end

