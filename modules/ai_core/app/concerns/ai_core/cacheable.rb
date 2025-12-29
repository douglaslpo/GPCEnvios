# frozen_string_literal: true

module AiCore
  module Cacheable
    extend ActiveSupport::Concern

    included do
      # Cache key generation
      def cache_key(project_id:, analysis_type:, context_data: {})
        require 'digest'
        context_hash = Digest::MD5.hexdigest(context_data.to_json)
        "ai_core:#{analysis_type}:#{project_id}:#{context_hash}"
      end

      # Get from cache
      def cached_result(project_id:, analysis_type:, context_data: {})
        require 'digest'
        return nil unless AiConfig.cache_enabled?

        analysis = AiAnalysis.cached(
          project_id: project_id,
          analysis_type: analysis_type,
          context_hash: Digest::MD5.hexdigest(context_data.to_json)
        )

        analysis&.result
      end

      # Store in cache
      def cache_result(project_id:, analysis_type:, result:, context_data: {}, ttl: nil)
        return unless AiConfig.cache_enabled?

        AiAnalysis.create_with_cache(
          project_id: project_id,
          analysis_type: analysis_type,
          result: result,
          context_data: context_data,
          ttl: ttl
        )
      end
    end
  end
end

