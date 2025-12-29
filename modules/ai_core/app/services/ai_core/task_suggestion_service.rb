# frozen_string_literal: true

module AiCore
  class TaskSuggestionService
    include Cacheable
    include ErrorHandling

    def initialize(project_id, work_package_id: nil)
      @project = Project.find(project_id)
      @work_package = work_package_id ? WorkPackage.find(work_package_id) : nil
      @client = OllamaClientService.new
    end

    def call(use_cache: true)
      validate_configuration!

      context = context_data

      # Try cache first
      if use_cache && AiConfig.cache_enabled?
        cached = cached_result(
          project_id: @project.id,
          analysis_type: 'task_suggestion',
          context_data: context
        )
        return cached if cached
      end

      # Generate suggestions
      prompt = Prompts::TaskSuggestionPrompt.render(context)
      response = @client.generate(prompt)

      result = parse_response(response)

      # Cache result
      if result && !result[:error] && AiConfig.cache_enabled?
        cache_result(
          project_id: @project.id,
          analysis_type: 'task_suggestion',
          result: result,
          context_data: context
        )
      end

      result
    rescue AiServiceError => e
      handle_ai_error(e, { project_id: @project.id, analysis_type: 'task_suggestion' })
    end

    private

    def context_data
      base_context = {
        project_name: @project.name,
        project_description: @project.description&.to_plain_text || "Sem descrição",
        total_tasks: @project.work_packages.count,
        open_tasks: @project.work_packages.joins(:status).where(statuses: { is_closed: false }).count,
        team_members: @project.members.count
      }

      if @work_package
        base_context.merge(
          work_package_subject: @work_package.subject,
          work_package_description: @work_package.description&.to_plain_text || "Sem descrição",
          work_package_status: @work_package.status&.name || "Desconhecido",
          work_package_priority: @work_package.priority&.name || "Normal",
          work_package_due_date: @work_package.due_date&.to_s || "Não definido"
        )
      else
        base_context.merge(
          recent_tasks: @project.work_packages
            .order(updated_at: :desc)
            .limit(10)
            .pluck(:subject, :status_id)
            .map { |s, sid| { subject: s, status: Status.find_by(id: sid)&.name } }
        )
      end
    end

    def parse_response(response)
      return { error: "No response from AI" } unless response&.dig('response')

      begin
        parsed = JSON.parse(response['response'])
        validate_suggestions(parsed)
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

    def validate_suggestions(data)
      unless data.is_a?(Hash) && data.key?('suggestions')
        raise InvalidResponseError, "Resposta da IA deve conter campo 'suggestions'"
      end

      unless data['suggestions'].is_a?(Array)
        raise InvalidResponseError, "Campo 'suggestions' deve ser um array"
      end
    end
  end
end

