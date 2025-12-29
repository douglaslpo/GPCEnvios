# frozen_string_literal: true

module AiCore
  class ConfigController < ::ApplicationController
    before_action :require_admin

    # GET /ai_core/config
    def show
      config = {
        enabled: AiConfig.enabled?,
        ollama_url: AiConfig.ollama_url,
        ollama_model: AiConfig.ollama_model,
        cache_enabled: AiConfig.cache_enabled?,
        cache_ttl: AiConfig.cache_ttl,
        health_check: OllamaClientService.new.health_check
      }

      render json: config
    end

    # PUT /ai_core/config
    def update
      params.permit(:enabled, :ollama_url, :ollama_model, :cache_enabled, :cache_ttl).each do |key, value|
        value_type = case key
                     when :enabled, :cache_enabled
                       'boolean'
                     when :cache_ttl
                       'integer'
                     else
                       'string'
                     end

        AiConfig.set(key.to_s, value, value_type: value_type)
      end

      render json: { status: 'success', message: 'Configuração atualizada com sucesso' }
    end

    private

    def require_admin
      deny_access unless User.current.admin?
    end
  end
end

