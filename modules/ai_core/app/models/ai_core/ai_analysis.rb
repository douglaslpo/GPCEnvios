# frozen_string_literal: true

module AiCore
  class AiAnalysis < ApplicationRecord
    self.table_name = 'ai_core_analyses'

    belongs_to :project, class_name: 'Project'
    belongs_to :user, class_name: 'User', optional: true

    validates :analysis_type, presence: true, inclusion: { in: %w[risk task_suggestion progress resource_optimization] }
    validates :project_id, presence: true

    serialize :result, JSON
    serialize :context_data, JSON

    scope :recent, -> { order(created_at: :desc) }
    scope :by_type, ->(type) { where(analysis_type: type) }
    scope :by_project, ->(project_id) { where(project_id: project_id) }

    # Check if analysis is still valid (not expired)
    def valid?
      return true unless expires_at
      expires_at > Time.current
    end

    # Mark as expired
    def expire!
      update(expires_at: Time.current)
    end

    # Get cached result if available and valid
    def self.cached(project_id:, analysis_type:, context_hash: nil)
      analysis = by_project(project_id)
                  .by_type(analysis_type)
                  .where('expires_at > ? OR expires_at IS NULL', Time.current)
                  .order(created_at: :desc)
                  .first

      return nil unless analysis

      # If context_hash provided, verify it matches
      if context_hash && analysis.context_hash != context_hash
        return nil
      end

      analysis if analysis.valid?
    end

    # Create new analysis with caching
    def self.create_with_cache(project_id:, analysis_type:, result:, context_data: {}, ttl: nil)
      require 'digest'
      ttl ||= AiConfig.cache_ttl
      expires_at = ttl > 0 ? Time.current + ttl.seconds : nil
      context_hash = Digest::MD5.hexdigest(context_data.to_json)

      create!(
        project_id: project_id,
        analysis_type: analysis_type,
        result: result,
        context_data: context_data,
        context_hash: context_hash,
        expires_at: expires_at,
        user_id: User.current&.id
      )
    end
  end
end

