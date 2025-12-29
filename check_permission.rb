
project = Project.find_by(identifier: 'your-scrum-project')
user = User.find(4) # Admin
puts "Project: #{project.name}"
puts "User: #{user.login}"
puts "Module enabled? #{project.module_enabled?(:ai_core)}"
puts "Permission allowed? #{user.allowed_to?(:view_ai_suggestions, project)}"
puts "Menu item condition: #{project.module_enabled?(:ai_core) && user.allowed_to?(:view_ai_suggestions, project)}"
