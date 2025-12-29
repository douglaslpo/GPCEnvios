# frozen_string_literal: true

module AiCore
  module Prompts
    class BasePrompt
      def self.template
        raise NotImplementedError, "#{self.class} must implement .template"
      end

      def self.render(context)
        template % context.symbolize_keys
      rescue KeyError => e
        Rails.logger.error("Missing context key in prompt: #{e.message}")
        raise ArgumentError, "Missing required context key: #{e.message}"
      end
    end
  end
end

