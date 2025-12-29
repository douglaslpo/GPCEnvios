# frozen_string_literal: true

module AiCore
  class RiskAnalysisService
    include Cacheable
    include ErrorHandling

    def initialize(project_id)
      @project = Project.find(project_id)
      @client = OllamaClientService.new
    end

    def call(use_cache: true)
      validate_configuration!

      context = context_data

      # Try cache first
      if use_cache && AiConfig.cache_enabled?
        cached = cached_result(
          project_id: @project.id,
          analysis_type: 'risk',
          context_data: context
        )
        return cached if cached
      end

      # Generate new analysis
      prompt = Prompts::ProjectRiskAnalysisPrompt.render(context)
      response = @client.generate(prompt)

      result = parse_response(response)

      # Cache result
      if result && !result[:error] && AiConfig.cache_enabled?
        cache_result(
          project_id: @project.id,
          analysis_type: 'risk',
          result: result,
          context_data: context
        )
      end

      result
    rescue AiServiceError => e
      handle_ai_error(e, { project_id: @project.id, analysis_type: 'risk' })
    end

    private

    def context_data
      work_packages = @project.work_packages
      overdue = work_packages.where("due_date < ?", Date.today)
      high_priority = work_packages.joins(:priority).where(issue_priorities: { position: [1, 2] })

      {
        project_name: @project.name,
        project_description: @project.description&.to_plain_text || "Sem descrição",
        project_status: @project.status&.name || "Desconhecido",
        overdue_count: overdue.count,
        total_count: work_packages.count,
        member_count: @project.members.count,
        high_priority_count: high_priority.count,
        completed_count: work_packages.joins(:status).where(statuses: { is_closed: true }).count,
        recent_activity: work_packages.where("updated_at > ?", 7.days.ago).count
      }
    end

    def parse_response(response)
      return { error: "No response from AI" } unless response&.dig('response')

      begin
        parsed = JSON.parse(response['response'])
        validate_risk_analysis(parsed)
        parsed
      rescue JSON::ParserError => e
        Rails.logger.error("JSON Parse Error: #{e.message}")
        Rails.logger.error("Raw response: #{response['response']}")
        {
          error: "invalid_json",
          message: "Resposta da IA não é um JSON válido",
          raw: response['response']
        }
      end
    end

    def validate_risk_analysis(data)
      required_keys = %w[risk_score risk_level summary key_risks recommendations]
      missing = required_keys - data.keys

      if missing.any?
        raise InvalidResponseError, "Resposta da IA está incompleta. Faltam: #{missing.join(', ')}"
      end

      unless data['risk_score'].is_a?(Numeric) && (0..100).cover?(data['risk_score'])
        raise InvalidResponseError, "risk_score deve ser um número entre 0 e 100"
      end

      unless %w[low medium high].include?(data['risk_level'])
        raise InvalidResponseError, "risk_level deve ser 'low', 'medium' ou 'high'"
      end
    end
  end
end

