# frozen_string_literal: true

module AiCore
  class OllamaClientService
    include ErrorHandling
    require 'httpx'

    def initialize(model: nil, base_url: nil)
      @model = model || AiConfig.ollama_model
      @base_url = base_url || AiConfig.ollama_url
      @timeout = 30 # seconds
    end

    def generate(prompt, context: {}, options: {})
      validate_configuration!

      request_options = {
        model: @model,
        prompt: prompt,
        stream: false,
        context: context
      }.merge(options)

      response = HTTPX.timeout(@timeout).post(
        "#{@base_url}/api/generate",
        json: request_options
      )

      handle_response(response)
    rescue HTTPX::TimeoutError, HTTPX::ConnectionError => e
      raise OllamaConnectionError, "Falha ao conectar com Ollama: #{e.message}"
    rescue StandardError => e
      raise AiServiceError, "Erro ao gerar resposta: #{e.message}"
    end

    def health_check
      HTTPX.timeout(5).get("#{@base_url}/api/tags")
      true
    rescue StandardError
      false
    end

    private

    def handle_response(response)
      case response.status
      when 200
        parsed = JSON.parse(response.body.to_s)
        validate_ai_response(parsed)
        parsed
      when 404
        raise OllamaConnectionError, "Modelo '#{@model}' não encontrado no Ollama"
      when 500..599
        raise OllamaConnectionError, "Erro no servidor Ollama: #{response.status}"
      else
        raise OllamaConnectionError, "Erro HTTP #{response.status}: #{response.body}"
      end
    end

    def validate_ai_response(response)
      unless response.is_a?(Hash) && response.key?('response')
        raise InvalidResponseError, 'Resposta do Ollama não contém campo "response"'
      end
    end
  end
end

