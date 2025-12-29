# frozen_string_literal: true

module AiCore
  class SuggestionsController < ::ApplicationController
    before_action :find_project_by_project_id
    before_action :authorize

    # GET /ai_core/suggestions?project_id=1&type=risk
    # GET /ai_core/suggestions?project_id=1&type=task_suggestion&work_package_id=5
    # GET /ai_core/suggestions?project_id=1&type=progress
    def index
      analysis_type = params[:type] || 'risk'
      use_cache = params[:cache] != 'false'

      result = case analysis_type
               when 'risk'
                 RiskAnalysisService.new(@project.id).call(use_cache: use_cache)
               when 'task_suggestion'
                 TaskSuggestionService.new(@project.id, work_package_id: params[:work_package_id])
                                      .call(use_cache: use_cache)
               when 'progress'
                 ProgressAnalysisService.new(@project.id).call(use_cache: use_cache)
               else
                 { error: 'invalid_type', message: "Tipo de análise inválido: #{analysis_type}" }
               end

      if result[:error]
        status = case result[:error]
                 when 'connection_failed', 'configuration_error'
                   :service_unavailable
                 when 'invalid_response', 'invalid_json'
                   :unprocessable_entity
                 else
                   :internal_server_error
                 end
        render json: result, status: status
      else
        render json: result
      end
    end

    private

    def authorize
      deny_access unless User.current.allowed_in_project?(:view_ai_suggestions, @project)
    end
  end
end

