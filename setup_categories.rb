
project = Project.find_by(identifier: 'your-scrum-project')

if project
  # Rename existing default category if it matches the pattern
  default_cat = project.categories.find_by(name: 'Category 1 (to be changed in Project settings)')
  if default_cat
    default_cat.name = 'Desenvolvimento'
    if default_cat.save
      puts "Renamed default category to 'Desenvolvimento'"
    else
      puts "Failed to rename default category: #{default_cat.errors.full_messages}"
    end
  end

  # Create new categories
  new_categories = [
    'Infraestrutura & DevOps',
    'Design & UX/UI',
    'Requisitos & Análise',
    'Documentação',
    'Suporte & Manutenção',
    'Prototipação',
    'Testes & QA',
    'Segurança da Informação'
  ]

  new_categories.each do |cat_name|
    unless project.categories.exists?(name: cat_name)
      cat = project.categories.new(name: cat_name)
      if cat.save
        puts "Created category: #{cat_name}"
      else
        puts "Failed to create category #{cat_name}: #{cat.errors.full_messages}"
      end
    else
      puts "Category '#{cat_name}' already exists."
    end
  end
else
  puts "Project 'your-scrum-project' not found."
end
