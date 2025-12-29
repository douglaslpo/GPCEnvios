# frozen_string_literal: true

module AiCore
  module ErrorHandling
    extend ActiveSupport::Concern

    class AiServiceError < StandardError; end
    class OllamaConnectionError < AiServiceError; end
    class InvalidResponseError < AiServiceError; end
    class ConfigurationError < AiServiceError; end

    included do
      private

      def handle_ai_error(error, context = {})
        Rails.logger.error("AI Core Error: #{error.class} - #{error.message}")
        Rails.logger.error("Context: #{context.inspect}")
        Rails.logger.error(error.backtrace.join("\n")) if error.backtrace

        case error
        when OllamaConnectionError
          {
            error: 'connection_failed',
            message: 'Não foi possível conectar ao serviço de IA. Verifique se o Ollama está rodando.',
            details: error.message
          }
        when InvalidResponseError
          {
            error: 'invalid_response',
            message: 'Resposta inválida do serviço de IA.',
            details: error.message
          }
        when ConfigurationError
          {
            error: 'configuration_error',
            message: 'Erro de configuração do módulo de IA.',
            details: error.message
          }
        else
          {
            error: 'unknown_error',
            message: 'Erro desconhecido ao processar solicitação de IA.',
            details: error.message
          }
        end
      end

      def validate_configuration!
        raise ConfigurationError, 'AI Core está desabilitado' unless AiConfig.enabled?
        raise ConfigurationError, 'URL do Ollama não configurada' if AiConfig.ollama_url.blank?
        raise ConfigurationError, 'Modelo do Ollama não configurado' if AiConfig.ollama_model.blank?
      end
    end
  end
end

