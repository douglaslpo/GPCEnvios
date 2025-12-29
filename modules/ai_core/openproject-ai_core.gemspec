# frozen_string_literal: true

$:.push File.expand_path("lib", __dir__)

Gem::Specification.new do |s|
  s.name        = "openproject-ai_core"
  s.version     = "1.0.0"
  s.authors     = ["OpenProject AI Team"]
  s.email       = ["ai@openproject.org"]
  s.summary     = "AI Core module"
  s.description = "AI integration"
  s.license     = "GPL-3.0"

  s.files = Dir["{app,config,db,lib}/**/*", "README.md"]

  s.add_dependency "rails", ">= 6.1"
  s.add_dependency "httpx"
end
