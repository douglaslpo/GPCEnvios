# frozen_string_literal: true

module AiCore
  module Prompts
    class TaskSuggestionPrompt < BasePrompt
      def self.template
        <<~PROMPT
          You are Gwen, an expert Project Manager AI assistant.
          Analyze the project context and suggest relevant tasks that should be created.

          Project: %{project_name}
          Description: %{project_description}
          Total Tasks: %{total_tasks}
          Open Tasks: %{open_tasks}
          Team Members: %{team_members}

          %{work_package_context}

          Output Format: JSON
          {
            "suggestions": [
              {
                "subject": "Task title",
                "description": "Detailed description",
                "priority": "low|normal|high",
                "estimated_hours": 0,
                "reason": "Why this task is suggested"
              }
            ],
            "summary": "Brief summary of suggestions"
          }

          Provide only the JSON output.
        PROMPT
      end

      def self.render(context)
        work_package_context = if context[:work_package_subject]
          <<~WP_CONTEXT
            Current Work Package Context:
            - Subject: #{context[:work_package_subject]}
            - Description: #{context[:work_package_description]}
            - Status: #{context[:work_package_status]}
            - Priority: #{context[:work_package_priority]}
            - Due Date: #{context[:work_package_due_date]}
          WP_CONTEXT
        else
          recent_tasks = context[:recent_tasks]&.map { |t| "- #{t[:subject]} (#{t[:status]})" }&.join("\n") || "Nenhuma"
          <<~WP_CONTEXT
            Recent Tasks:
            #{recent_tasks}
          WP_CONTEXT
        end

        super(context.merge(work_package_context: work_package_context))
      end
    end
  end
end

