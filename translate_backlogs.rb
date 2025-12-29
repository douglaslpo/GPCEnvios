
project = Project.find_by(identifier: 'your-scrum-project')

if project
  # Rename Versions (Sprints/Backlogs)
  version_map = {
    'Bug Backlog' => 'Backlog de Defeitos',
    'Product Backlog' => 'Backlog do Produto'
  }

  project.versions.each do |v|
    if version_map[v.name]
      v.name = version_map[v.name]
      if v.save
        puts "Renamed '#{version_map.key(v.name)}' to '#{v.name}'"
      else
        puts "Failed to rename #{v.name}: #{v.errors.full_messages}"
      end
    end
  end
  puts "Project versions translation update complete."

  # Ensure Backlogs settings are loaded (if not already)
  # This part is just to confirm settings exist, usually configured via UI.
  # We won't touch the module settings via code unless necessary, 
  # but we can print them for verification.
  settings = Setting.find_by(name: 'plugin_openproject_backlogs')
  if settings
    puts "Current Backlogs Settings: #{settings.value}"
  end

else
  puts "Project 'your-scrum-project' not found."
end
