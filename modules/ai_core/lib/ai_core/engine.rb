module AiCore
  class Engine < ::Rails::Engine
    engine_name :openproject_ai_core

    include OpenProject::Plugins::ActsAsOpEngine

    register 'openproject-ai_core',
             author_url: 'https://github.com/openproject/openproject',
             requires_openproject: '>= 12.0.0' do

      project_module :ai_core do
        permission :view_ai_suggestions,
                   { 'ai_core/suggestions': %i[index] },
                   permissible_on: :project

        menu :project_menu,
             :ai_suggestions,
             { controller: '/ai_core/pages', action: 'show' },
             caption: :label_ai_suggestions,
             icon: 'icon-lightbulb',
             before: :settings,
             if: ->(project) { project.module_enabled?(:ai_core) && User.current.allowed_to?(:view_ai_suggestions, project) }
      end
    end
  end
end
