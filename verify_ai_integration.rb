# Mock Rails environment
module Rails
  class Engine
    def self.engine_name(name = nil); end
    def self.isolate_namespace(mod); end
  end
  
  def self.logger
    Logger.new(STDOUT)
  end
end

module OpenProject
  module Plugins
    module ActsAsOpEngine
      def self.included(base); end
    end
  end
end

# Mock ActiveRecord models
class Project
  attr_accessor :id, :name, :description, :status, :members, :work_packages

  def initialize(id:, name:, description:, status:)
    @id = id
    @name = name
    @description = description
    @status = status
    @members = []
    @work_packages = []
  end

  def self.find(id)
    new(id: id, name: "Test Project", description: "A project for testing AI", status: "Active")
  end
  
  def work_packages
    Class.new do
      def self.where(*args); self; end
      def self.count; 5; end
    end
  end
  
  def members
    Class.new do
      def self.count; 3; end
    end
  end
  
  # Mock status association
  def status
    OpenStruct.new(name: @status)
  end
end

require 'ostruct'
require 'json'
require 'logger'
require 'date'

# Try to require httpx, if fails, mock it
begin
  require 'httpx'
rescue LoadError
  puts "HTTPX not installed, mocking it."
  module HTTPX
    def self.post(*args); end
  end
end

# Load Module Code - We need to be careful about what we require
# We will require the service files directly, skipping the engine file if possible
# or mocking what the engine file needs.

# Mocking the engine file requirements
module AiCore
  class Engine < ::Rails::Engine
    def self.register(*args, &block); end
    def self.project_module(*args); end
    def self.permission(*args); end
  end
end

require_relative 'modules/ai_core/app/prompts/ai_core/base_prompt'
require_relative 'modules/ai_core/app/prompts/ai_core/project_risk_analysis_prompt'
require_relative 'modules/ai_core/app/services/ai_core/ollama_client_service'
require_relative 'modules/ai_core/app/services/ai_core/risk_analysis_service'

puts "--- Starting AI Integration Test ---"

# 1. Test Prompt Rendering
puts "\n[1] Testing Prompt Rendering..."
context = {
  project_name: "Alpha",
  project_description: "Building a new rocket",
  project_status: "Delayed",
  overdue_count: 2,
  total_count: 10,
  member_count: 5
}
prompt = AiCore::Prompts::ProjectRiskAnalysisPrompt.render(context)
puts "Prompt generated successfully."
puts "Preview: #{prompt.lines.first.strip}..."

# 2. Test Service Logic (Mocked Ollama)
puts "\n[2] Testing Service Logic (Mocked Ollama)..."

# Mock the OllamaClientService to avoid real network calls
module AiCore
  class OllamaClientService
    def generate(prompt, context: {})
      puts "  > Mocking call to Ollama..."
      {
        'response' => {
          "risk_level" => "HIGH",
          "key_risks" => ["Timeline delay", "Resource shortage"],
          "recommendations" => ["Hire more engineers"]
        }.to_json
      }
    end
  end
end

service = AiCore::RiskAnalysisService.new(1)
result = service.call

puts "Service Result:"
puts JSON.pretty_generate(result)

if result['risk_level'] == 'HIGH'
  puts "\n[SUCCESS] AI Integration Logic Verified!"
else
  puts "\n[FAILURE] Unexpected result."
end
