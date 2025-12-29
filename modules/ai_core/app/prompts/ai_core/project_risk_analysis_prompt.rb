# frozen_string_literal: true

module AiCore
  module Prompts
    class ProjectRiskAnalysisPrompt < BasePrompt
      def self.template
        <<~PROMPT
          You are Gwen, an expert Project Manager AI assistant.
          Analyze the following project data to identify potential risks.

          Project Name: %{project_name}
          Description: %{project_description}
          Status: %{project_status}
          
          Current Metrics:
          - Overdue Tasks: %{overdue_count}
          - Total Tasks: %{total_count}
          - Team Members: %{member_count}
          - High Priority Tasks: %{high_priority_count}
          - Completed Tasks: %{completed_count}
          - Recent Activity (7 days): %{recent_activity} tasks updated

          Output Format: JSON
          {
            "risk_score": 0-100,
            "risk_level": "low|medium|high",
            "summary": "Brief executive summary of the risk status",
            "key_risks": ["risk 1", "risk 2"],
            "recommendations": ["rec 1", "rec 2"],
            "mitigation_strategies": ["strategy 1", "strategy 2"]
          }
          
          Provide only the JSON output.
        PROMPT
      end
    end
  end
end

