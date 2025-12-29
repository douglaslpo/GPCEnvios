# frozen_string_literal: true

class CreateAiCoreConfigs < ActiveRecord::Migration[6.1]
  def change
    create_table :ai_core_configs do |t|
      t.string :key, null: false, index: { unique: true }
      t.text :value
      t.string :value_type, null: false, default: 'string'
      t.text :description

      t.timestamps
    end
  end
end

