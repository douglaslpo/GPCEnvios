# frozen_string_literal: true

class CreateAiCoreAnalyses < ActiveRecord::Migration[6.1]
  def change
    create_table :ai_core_analyses do |t|
      t.references :project, null: false, foreign_key: true, index: true
      t.references :user, null: true, foreign_key: true, index: true
      t.string :analysis_type, null: false, index: true
      t.text :context_hash
      t.json :result
      t.json :context_data
      t.datetime :expires_at, index: true

      t.timestamps
    end

    add_index :ai_core_analyses, [:project_id, :analysis_type, :context_hash], name: 'index_ai_analyses_lookup'
  end
end

