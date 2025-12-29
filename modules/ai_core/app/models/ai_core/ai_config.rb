# frozen_string_literal: true

module AiCore
  class AiConfig < ApplicationRecord
    self.table_name = 'ai_core_configs'

    validates :key, presence: true, uniqueness: true
    validates :value_type, presence: true, inclusion: { in: %w[string integer boolean json] }

    # Get configuration value with type casting
    def typed_value
      case value_type
      when 'integer'
        value.to_i
      when 'boolean'
        value == 'true' || value == true
      when 'json'
        JSON.parse(value)
      else
        value
      end
    end

    # Class methods for easy access
    class << self
      def get(key, default = nil)
        config = find_by(key: key)
        config ? config.typed_value : default
      end

      def set(key, value, value_type: 'string')
        config = find_or_initialize_by(key: key)
        config.value = value_type == 'json' ? value.to_json : value.to_s
        config.value_type = value_type
        config.save!
      end

      def enabled?
        get('enabled', 'true') == true || get('enabled', 'true') == 'true'
      end

      def ollama_url
        get('ollama_url', 'http://localhost:11434')
      end

      def ollama_model
        get('ollama_model', 'qwen2:7b')
      end

      def cache_enabled?
        get('cache_enabled', 'true') == true || get('cache_enabled', 'true') == 'true'
      end

      def cache_ttl
        get('cache_ttl', 3600).to_i # 1 hour default
      end
    end
  end
end

