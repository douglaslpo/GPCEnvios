# Script to grant view_ai_suggestions to all roles
Role.all.each do |role|
  if role.permissions.exclude?(:view_ai_suggestions)
    puts "Adding :view_ai_suggestions to role #{role.name}"
    role.add_permission!(:view_ai_suggestions)
  else
    puts "Role #{role.name} already has :view_ai_suggestions"
  end
end
puts "All roles updated."
