# frozen_string_literal: true

module AiCore
  class PagesController < ::ApplicationController
    include Redmine::MenuManager::MenuController
    
    menu_item :ai_suggestions
    
    before_action :find_project_by_project_id
    before_action :authorize

    # GET /projects/:project_id/ai
    def show
      render layout: 'angular/angular', inline: ''
    end

    private

    def find_project_by_project_id
      @project = Project.find(params[:project_id])
    rescue ActiveRecord::RecordNotFound
      render_404
    end

    def authorize
      deny_access unless User.current.allowed_to?(:view_ai_suggestions, @project)
    end
  end
end

