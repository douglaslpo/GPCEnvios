# frozen_string_literal: true

module AiCore
  class ProgressAnalysisService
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
          analysis_type: 'progress',
          context_data: context
        )
        return cached if cached
      end

      # Generate analysis
      prompt = Prompts::ProgressAnalysisPrompt.render(context)
      response = @client.generate(prompt)

      result = parse_response(response)

      # Cache result
      if result && !result[:error] && AiConfig.cache_enabled?
        cache_result(
          project_id: @project.id,
          analysis_type: 'progress',
          result: result,
          context_data: context
        )
      end

      result
    rescue AiServiceError => e
      handle_ai_error(e, { project_id: @project.id, analysis_type: 'progress' })
    end

    private

    def context_data
      work_packages = @project.work_packages
      statuses = Status.all.index_by(&:id)

      completed = work_packages.select { |wp| statuses[wp.status_id]&.is_closed }
      in_progress = work_packages.select { |wp| !statuses[wp.status_id]&.is_closed && wp.updated_at > 7.days.ago }
      overdue = work_packages.select { |wp| wp.due_date && wp.due_date < Date.today && !statuses[wp.status_id]&.is_closed }

      {
        project_name: @project.name,
        total_tasks: work_packages.count,
        completed_tasks: completed.count,
        in_progress_tasks: in_progress.count,
        overdue_tasks: overdue.count,
        completion_rate: work_packages.count > 0 ? (completed.count.to_f / work_packages.count * 100).round(2) : 0,
        average_age: work_packages.any? ? (work_packages.sum { |wp| (Date.today - wp.created_at.to_date).to_i } / work_packages.count.to_f).round(2) : 0,
        recent_activity: work_packages.where("updated_at > ?", 7.days.ago).count,
        project_start: @project.created_at.to_date.to_s,
        days_since_start: (Date.today - @project.created_at.to_date).to_i
      }
    end

    def parse_response(response)
      return { error: "No response from AI" } unless response&.dig('response')

      begin
        parsed = JSON.parse(response['response'])
        validate_progress_analysis(parsed)
        parsed
      rescue JSON::ParserError => e
        Rails.logger.error("JSON Parse Error: #{e.message}")
        {
          error: "invalid_json",
          message: "Resposta da IA não é um JSON válido",
          raw: response['response']
        }
      end
    end

    def validate_progress_analysis(data)
      required_keys = %w[progress_score status summary milestones recommendations]
      missing = required_keys - data.keys

      if missing.any?
        raise InvalidResponseError, "Resposta da IA está incompleta. Faltam: #{missing.join(', ')}"
      end

      unless data['progress_score'].is_a?(Numeric) && (0..100).cover?(data['progress_score'])
        raise InvalidResponseError, "progress_score deve ser um número entre 0 e 100"
      end
    end
  end
end

